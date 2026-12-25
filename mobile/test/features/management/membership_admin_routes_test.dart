import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/navigation/nav_items.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/router/guards.dart';
import 'package:kaundia_app/features/management/pages/membership_applications_view.dart';
import 'package:kaundia_app/features/management/pages/today_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_router.dart';

class _MockApi extends Mock implements ApiClient {}

const _review = 'membership_application.manage';
const _governance = ['member_waiver.manage', 'member_suspension.manage', 'membership_appeal.manage'];

void main() {
  final bn = AppLocalizationsBn();

  List<String> flat(Set<String> perms, {bool console = false}) => AppNav.visibleFor(
          landingTier: LandingTier.management, can: perms.contains, adminConsole: console)
      .map((i) => i.route)
      .toList();
  List<List<String>> groups(bool Function(String) can, {bool console = false}) => [
        for (final g in AppNav.adminGroups(landingTier: LandingTier.management, can: can, adminConsole: console))
          [for (final i in g.items) i.route],
      ];

  group('guards are the Angular permissionGuard lists', () {
    test('membership review and governance', () {
      expect(requiredPermissionFor('/membership-review'), [_review]);
      expect(requiredPermissionFor('/membership-governance'), _governance);
    });
  });

  group('menu', () {
    test('each page is listed only with its own permission', () {
      expect(flat({_review}), contains('/membership-review'));
      for (final p in _governance) {
        expect(flat({p}), contains('/membership-governance'), reason: p);
        expect(flat({p}), isNot(contains('/membership-review')), reason: p);
      }
      expect(flat({'member.manage'}), isNot(contains('/membership-governance')));
    });

    test('grouped menu keeps the Angular order', () {
      expect(groups((_) => true).first,
          ['/submissions', '/membership-review', '/members', '/property-requests', '/membership-governance']);
      expect(groups((_) => true, console: true).first,
          ['/applications', '/members', '/property-requests', '/membership-governance', '/phone-fixes']);
    });

    test('with admin_console on the review page is folded into Applications, listed once', () {
      for (final perms in [
        {_review},
        {'membership.review'},
        {'membership.review', _review},
      ]) {
        final routes = flat(perms, console: true);
        expect(routes.where((r) => r == '/applications'), hasLength(1), reason: '$perms');
        expect(routes, isNot(contains('/membership-review')), reason: '$perms');
        expect(routes, isNot(contains('/submissions')), reason: '$perms');
      }
    });

    test('labels are the web ones', () {
      NavItem item(String route) => AppNav.items.firstWhere((i) => i.route == route);
      expect(item('/membership-review').labelKey(bn), bn.navMembershipReview);
      expect(item('/membership-governance').labelKey(bn), bn.navMembershipGovernance);
    });
  });

  group('in the real router', () {
    late _MockApi api;
    setUp(() {
      api = _MockApi();
      when(() => api.getUri(any())).thenAnswer((_) async => const []);
      when(() => api.getUri(any(), query: any(named: 'query'))).thenAnswer((_) async => const []);
    });
    String path(GoRouter r) => r.routeInformationProvider.value.uri.toString();

    testWidgets('/membership-review opens the queue, also when the console merges the menu', (tester) async {
      for (final console in [false, true]) {
        final router = await pumpAppRouter(tester, '/membership-review',
            api: api, permissions: {_review}, flags: {'admin_console': console});
        expect(path(router), '/membership-review');
        expect(find.byType(MembershipApplicationsView), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('/membership-review without the permission shows "forbidden"', (tester) async {
      await pumpAppRouter(tester, '/membership-review', api: api, permissions: {'membership.review'});
      expect(find.byType(MembershipApplicationsView), findsNothing);
      verifyNever(() => api.getUri('/admin/membership-applications', query: any(named: 'query')));
    });

    testWidgets('/membership-governance shows the tabs of the session only', (tester) async {
      final router = await pumpAppRouter(tester, '/membership-governance',
          api: api, permissions: {'member_waiver.manage', 'membership_appeal.manage'});
      expect(path(router), '/membership-governance');
      expect(find.byKey(const Key('governanceTab_waivers')), findsOneWidget);
      expect(find.byKey(const Key('governanceTab_appeals')), findsOneWidget);
      expect(find.byKey(const Key('governanceTab_actions')), findsNothing);
      verify(() => api.getUri('/admin/fee-waivers')).called(1);
      verifyNever(() => api.getUri('/admin/membership-actions'));
    });

    testWidgets('/membership-governance is closed to other admins', (tester) async {
      await pumpAppRouter(tester, '/membership-governance', api: api, permissions: {'member.view_all'});
      expect(find.byKey(const Key('governanceTab_arrears')), findsNothing);
      verifyNever(() => api.getUri('/admin/members-arrears'));
    });

    testWidgets('the Applications tab is kept in the address', (tester) async {
      final router = await pumpAppRouter(tester, '/applications?tab=membership',
          api: api, permissions: {_review, 'membership.review'});
      expect(find.byType(MembershipApplicationsView), findsOneWidget);

      await tester.tap(find.byKey(const Key('applicationsTab_registrations')));
      await tester.pumpAndSettle();
      expect(path(router), '/applications?tab=registrations');
      expect(find.byType(MembershipApplicationsView), findsNothing);

      router.go('/applications?tab=membership');
      await tester.pumpAndSettle();
      expect(find.byType(MembershipApplicationsView), findsOneWidget);
    });

    testWidgets('the "membership applications" card of Today opens that tab', (tester) async {
      when(() => api.getUri('/admin/today')).thenAnswer((_) async => {
            'applications': {'registrations_pending': 0, 'membership_applications_open': 2, 'total': 2},
          });
      final router = await pumpAppRouter(tester, '/dashboard',
          api: api, permissions: {_review, 'membership.review'}, flags: {'admin_console': true});
      expect(find.byType(TodayPage), findsOneWidget);
      await tester.tap(find.byKey(const Key('today_membershipApplications')));
      await tester.pumpAndSettle();
      expect(path(router), '/applications?tab=membership');
    });
  });
}
