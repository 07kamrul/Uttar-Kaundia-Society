import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/feature_flags/feature_flags_repository.dart';
import 'package:kaundia_app/core/feature_flags/feature_flags_service.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/storage/app_preferences.dart';
import 'package:kaundia_app/features/applicant/presentation/pages/applicant_change_password_page.dart';
import 'package:kaundia_app/features/applicant/presentation/pages/application_edit_page.dart';
import 'package:kaundia_app/features/member/data/member_repository.dart';
import 'package:kaundia_app/features/member/pages/change_password_page.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../registration/registration_bloc_test.dart' show MockAppPreferences;
import 'applicant_fixtures.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockMemberRepository extends Mock implements MemberRepository {}

class _NoFlags extends Mock implements FeatureFlagsRepository {}

final _bn = AppLocalizationsBn();
const _password = 'NewPass#2026';

void main() {
  late _MockApiClient api;
  late _MockMemberRepository members;

  setUp(() async {
    await sl.reset();
    api = _MockApiClient();
    members = _MockMemberRepository();
    final flags = FeatureFlagsService(_NoFlags());
    when(() => members.changePassword(
        currentPassword: any(named: 'currentPassword'),
        newPassword: any(named: 'newPassword'))).thenAnswer((_) async {});
    sl
      ..registerSingleton<ApiClient>(api)
      ..registerSingleton<AppPreferences>(MockAppPreferences())
      ..registerSingleton<FeatureFlagsService>(flags)
      ..registerSingleton<SessionManager>(SessionManager());
  });
  tearDown(sl.reset);

  Future<void> pump(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: '/page', routes: [
      GoRoute(path: '/page', builder: (_, __) => page),
      GoRoute(path: '/application', builder: (_, __) => const Text('status-page')),
      GoRoute(path: '/dashboard', builder: (_, __) => const Text('member-dashboard')),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(
      routerConfig: router,
      locale: const Locale('bn'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    ));
    await tester.pumpAndSettle();
  }

  void signIn(String role) =>
      sl<SessionManager>().set(Session(accessToken: 't', role: role, permissions: const {}));

  Future<void> changePassword(WidgetTester tester) async {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Temp#1234');
    await tester.enterText(fields.at(1), _password);
    await tester.enterText(fields.at(2), _password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    final submit = find.text(_bn.memberChangePasswordSaveButton);
    if (submit.evaluate().isNotEmpty) await tester.tap(submit.last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  testWidgets('an applicant returns to the application after changing the password', (tester) async {
    signIn('applicant');
    await pump(tester, ApplicantChangePasswordPage(repository: members));
    await changePassword(tester);
    expect(find.text('status-page'), findsOneWidget);
  });

  testWidgets('a member goes to the dashboard after changing the password', (tester) async {
    signIn('member');
    await pump(tester, ChangePasswordPage(repository: members, passwordPolicyV2: false));
    await changePassword(tester);
    expect(find.text('member-dashboard'), findsOneWidget);
  });

  testWidgets('an applicant can leave the password page without changing it', (tester) async {
    signIn('applicant');
    await pump(tester, ApplicantChangePasswordPage(repository: members));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('status-page'), findsOneWidget);
  });

  testWidgets('the edit page opens the stored application at the flagged step', (tester) async {
    when(() => api.getUri(any())).thenThrow(const ApiException(type: ApiExceptionType.network));
    when(() => api.getUri('/applicant/application')).thenAnswer((_) async => applicantJson());
    await pump(tester, const ApplicationEditPage());
    expect(find.text(_bn.applicationEditFixThese), findsOneWidget);
    expect(find.byKey(const Key('stepNeedsFix_2')), findsOneWidget);
  });
}
