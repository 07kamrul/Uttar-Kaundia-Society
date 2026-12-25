import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/navigation/nav_items.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/router/guards.dart';
import 'package:kaundia_app/features/management/pages/amendments_admin_page.dart';
import 'package:kaundia_app/features/management/pages/complaints_admin_page.dart';
import 'package:kaundia_app/features/management/pages/elections_admin_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/pump_router.dart';

class _MockApi extends Mock implements ApiClient {}

/// Route -> (Angular permissionGuard list, list endpoint, page).
const _pages = <String, (List<String>, String, Type)>{
  '/complaints-admin': (['complaint.manage', 'complaint.investigate'], '/admin/complaints', ComplaintsAdminPage),
  '/elections-admin': (['election.manage'], '/elections', ElectionsAdminPage),
  '/amendments-admin': (['amendment.manage'], '/admin/amendments/proposals', AmendmentsAdminPage),
};

void main() {
  final bn = AppLocalizationsBn();
  final labels = {
    '/complaints-admin': bn.navComplaintsAdmin,
    '/elections-admin': bn.navElectionsAdmin,
    '/amendments-admin': bn.navAmendmentsAdmin,
  };

  List<String> flat(Set<String> perms) =>
      [for (final i in AppNav.visibleFor(landingTier: LandingTier.management, can: perms.contains)) i.route];
  List<String> groupRoutes(String label, {bool console = false}) => [
        for (final g
            in AppNav.adminGroups(landingTier: LandingTier.superAdmin, can: (_) => true, adminConsole: console))
          if (g.labelKey(bn) == label)
            for (final i in g.items) i.route,
      ];

  test('guards and menu entries use the Angular permissions', () {
    _pages.forEach((route, page) {
      final (permissions, _, _) = page;
      expect(requiredPermissionFor(route), permissions);
      for (final p in permissions) {
        expect(flat({p}), contains(route), reason: '$route via $p');
      }
      expect(flat({'manage_notices', 'member.manage'}), isNot(contains(route)), reason: route);
      expect(AppNav.items.firstWhere((i) => i.route == route).labelKey(bn), labels[route]);
    });
  });

  test('complaints and elections come right after notices and events', () {
    for (final console in [false, true]) {
      final org = groupRoutes(bn.adminGroupOrganisation, console: console);
      final before = console ? '/notices-events' : '/events-management';
      final at = org.indexOf(before) + 1;
      expect(org.sublist(at, at + 2), ['/complaints-admin', '/elections-admin']);
    }
  });

  test('amendments are in the advanced group, after the audit log', () {
    for (final console in [false, true]) {
      final advanced = groupRoutes(bn.adminGroupAdvanced, console: console);
      expect(advanced[advanced.indexOf('/audit-log') + 1], '/amendments-admin');
    }
  });

  group('in the real router', () {
    late _MockApi api;
    setUp(() {
      api = _MockApi();
      when(() => api.getUri(any())).thenAnswer((_) async => const []);
      when(() => api.getUri(any(), query: any(named: 'query'))).thenAnswer((_) async => const []);
    });
    String path(GoRouter r) => r.routeInformationProvider.value.uri.toString();

    for (final MapEntry(key: route, value: (permissions, endpoint, page)) in _pages.entries) {
      testWidgets('$route opens with its permission and is closed without', (tester) async {
        final router = await pumpAppRouter(tester, route, api: api, permissions: {permissions.first});
        expect(path(router), route);
        expect(find.byType(page), findsOneWidget);
        verify(() => api.getUri(endpoint)).called(1);
      });

      testWidgets('$route is closed to other admins', (tester) async {
        await pumpAppRouter(tester, route, api: api, permissions: {'member.view_all'});
        expect(find.byType(page), findsNothing);
        verifyNever(() => api.getUri(endpoint));
      });
    }
  });
}
