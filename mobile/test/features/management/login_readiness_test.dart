import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/helpline/helpline_repository.dart';
import 'package:kaundia_app/core/navigation/nav_items.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/router/guards.dart';
import 'package:kaundia_app/features/management/data/console_repository.dart';
import 'package:kaundia_app/features/management/pages/login_readiness_page.dart';
import 'package:kaundia_app/features/management/presentation/widgets/helpline_card.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

const _path = '/admin/login-readiness';

Map<String, dynamic> _report({bool clear = false}) => {
      'login_by_phone_enabled': false,
      'members_with_login': 42,
      'duplicate_mobile_groups': clear
          ? <Object>[]
          : [
              {
                'mobile': '+8801712345678',
                'blocking': true,
                'members': [
                  {'id': 1, 'member_id': 'M-1', 'full_name': 'রহিম', 'status': 'approved', 'has_login': true},
                  {'id': 2, 'member_id': null, 'full_name': 'করিম', 'status': 'pending', 'has_login': false},
                ],
              }
            ],
      'duplicate_group_count': clear ? 0 : 1,
      'blocking_group_count': clear ? 0 : 1,
      'unparseable_mobiles': clear
          ? <Object>[]
          : [
              {'id': 9, 'member_id': 'M-9', 'raw': '12ab'}
            ],
      'open_phone_fixes': clear ? 0 : 3,
      'duplicate_email_groups': clear
          ? <Object>[]
          : [
              {
                'email': 'a@example.com',
                'blocking': false,
                'members': [
                  {'id': 3, 'member_id': 'M-3', 'full_name': 'সালমা', 'status': 'approved', 'has_login': true},
                ],
              }
            ],
    };

void main() {
  final bn = AppLocalizationsBn();
  late _MockApi api;
  setUp(() => api = _MockApi());

  Future<void> openPage(WidgetTester tester) =>
      pumpBn(tester, LoginReadinessPage(repository: LoginReadinessRepository(apiClient: api)));

  group('login readiness page', () {
    testWidgets('shows what still blocks phone login', (tester) async {
      when(() => api.getUri(_path)).thenAnswer((_) async => _report());
      await openPage(tester);
      expect(find.text(bn.loginReadinessOff), findsOneWidget);
      expect(find.text('৪২'), findsOneWidget);
      expect(find.text('+8801712345678'), findsOneWidget);
      expect(find.textContaining('রহিম'), findsOneWidget);
      expect(find.textContaining('করিম'), findsOneWidget);
      expect(find.textContaining(' · ${bn.loginReadinessHasLogin}'), findsNWidgets(2));
      expect(find.text(bn.loginReadinessBlocking), findsOneWidget);
      expect(find.textContaining('12ab'), findsOneWidget);
      expect(find.text('a@example.com'), findsOneWidget);
      expect(find.byKey(const Key('readinessOpenFixes')), findsOneWidget);
      expect(find.textContaining('null'), findsNothing);
      expect(find.text(bn.loginReadinessClear), findsNothing);
    });

    testWidgets('says all clear when nothing is in the way', (tester) async {
      when(() => api.getUri(_path))
          .thenAnswer((_) async => {..._report(clear: true), 'login_by_phone_enabled': true});
      await openPage(tester);
      expect(find.text(bn.loginReadinessClear), findsOneWidget);
      expect(find.text(bn.loginReadinessOn), findsOneWidget);
      expect(find.byKey(const Key('readinessOpenFixes')), findsNothing);
    });

    testWidgets('a failed load can be retried', (tester) async {
      var calls = 0;
      when(() => api.getUri(_path)).thenAnswer((_) async {
        if (calls++ == 0) throw const ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'boom');
        return _report(clear: true);
      });
      await openPage(tester);
      expect(find.text(bn.loginReadinessLoadError), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(find.text(bn.loginReadinessClear), findsOneWidget);
    });
  });

  group('admin menu', () {
    List<NavGroup> groups(Set<String> permissions) => AppNav.adminGroups(
        landingTier: LandingTier.superAdmin, can: permissions.contains, adminConsole: true);

    test('login readiness needs manage_system_config', () {
      expect(requiredPermissionFor('/advanced/login-readiness'), ['manage_system_config']);
      expect(groups({'manage_system_config'}).last.items.map((i) => i.route),
          containsAllInOrder(['/config-lists', '/advanced/cache', '/advanced/login-readiness']));
    });

    test('roadmap management sits in settings', () {
      expect(groups({'manage_roadmap', 'manage_fee_settings'}).map((g) => g.items.map((i) => i.route)),
          contains(containsAllInOrder(['/fee-settings', '/roadmap-management'])));
    });

    test('every advanced entry explains itself', () {
      final advanced = groups({'manage_system_config', 'manage_roles', 'view_audit_log'}).last;
      expect(advanced.items.map((i) => i.route).take(3), ['/roles', '/config-lists', '/audit-log']);
      for (final item in advanced.items) {
        expect(item.descriptionKey?.call(bn), isNotEmpty, reason: item.route);
      }
    });
  });

  group('helpline card', () {
    const saved = {'phone': '+8801711111111', 'whatsapp': null, 'hours_text': 'সকাল ৯টা', 'enabled': true};
    final phone = find.byKey(const Key('helplinePhone'));
    final save = find.byKey(const Key('helplineSave'));
    late HelplineRepository repo;
    setUp(() => repo = HelplineRepository(apiClient: api));

    testWidgets('saves the numbers and members see the new ones', (tester) async {
      when(() => api.getUri('/public/helpline')).thenAnswer((_) async => saved);
      when(() => api.put('/admin/helpline', any()))
          .thenAnswer((_) async => {...saved, 'phone': '+8801722222222'});
      await repo.load();
      await pumpBn(tester, SingleChildScrollView(child: HelplineCard(repository: repo)));
      expect(find.text('+8801711111111'), findsOneWidget);
      await tester.enterText(phone, ' 01722222222 ');
      await tester.tap(save);
      await tester.pumpAndSettle();
      verify(() => api.put('/admin/helpline',
          {'phone': '01722222222', 'whatsapp': '', 'hours_text': 'সকাল ৯টা'})).called(1);
      expect(find.text(bn.adminHelplineSaved), findsOneWidget);
      expect(find.text('+8801722222222'), findsOneWidget);
      expect((await repo.load()).phone, '+8801722222222');
    });

    testWidgets('a failed load hides the form, so blanks cannot overwrite', (tester) async {
      when(() => api.getUri('/public/helpline'))
          .thenThrow(const ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'boom'));
      await pumpBn(tester, SingleChildScrollView(child: HelplineCard(repository: repo)));
      expect(find.text(bn.adminHelplineLoadError), findsOneWidget);
      expect(save, findsNothing);
      when(() => api.getUri('/public/helpline')).thenAnswer((_) async => saved);
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(save, findsOneWidget);
    });

    testWidgets('a refused save keeps what was typed', (tester) async {
      when(() => api.getUri('/public/helpline')).thenAnswer((_) async => saved);
      when(() => api.put('/admin/helpline', any()))
          .thenThrow(const ApiException(type: ApiExceptionType.validation, statusCode: 422, message: 'raw english'));
      await pumpBn(tester, SingleChildScrollView(child: HelplineCard(repository: repo)));
      await tester.enterText(phone, 'abc');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('abc'), findsOneWidget);
      expect(find.textContaining('raw english'), findsNothing);
      expect(find.byKey(const Key('helplineError')), findsOneWidget);
      expect(find.text(bn.adminHelplineSaved), findsNothing);
    });
  });
}
