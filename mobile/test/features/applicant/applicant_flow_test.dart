import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/feature_flags/feature_flags_repository.dart';
import 'package:kaundia_app/core/feature_flags/feature_flags_service.dart';
import 'package:kaundia_app/core/helpline/helpline_repository.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/router/app_router.dart';
import 'package:kaundia_app/core/storage/app_preferences.dart';
import 'package:kaundia_app/features/applicant/presentation/pages/application_status_page.dart';
import 'package:kaundia_app/features/applicant/presentation/pages/applicant_change_password_page.dart';
import 'package:kaundia_app/features/registration/presentation/bloc/registration_bloc.dart';
import 'package:kaundia_app/features/registration/presentation/pages/registration_page.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../registration/registration_bloc_test.dart' show MockAppPreferences;
import 'applicant_fixtures.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _NoFlags extends Mock implements FeatureFlagsRepository {}

final _bn = AppLocalizationsBn();

/// The applicant pages inside the app's own router: what a page shows after
/// coming back depends on how the routes are nested.
void main() {
  late _MockApiClient api;
  late GoRouter router;
  late Map<String, dynamic> stored;

  setUp(() async {
    await sl.reset();
    stored = applicantJson();
    api = _MockApiClient();
    when(() => api.getUri(any())).thenThrow(const ApiException(type: ApiExceptionType.network));
    when(() => api.getUri('/applicant/application')).thenAnswer((_) async => stored);
    sl
      ..registerSingleton<ApiClient>(api)
      ..registerSingleton<AppPreferences>(MockAppPreferences())
      ..registerSingleton<HelplineRepository>(HelplineRepository(apiClient: api))
      ..registerSingleton<FeatureFlagsService>(FeatureFlagsService(_NoFlags()))
      ..registerSingleton<SessionManager>(SessionManager());
  });
  tearDown(sl.reset);

  Future<void> open(WidgetTester tester, {bool mustChangePassword = false}) async {
    tester.view.physicalSize = const Size(1200, 5200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    sl<SessionManager>().set(Session(
      accessToken: 't',
      role: 'applicant',
      permissions: const {},
      mustChangePassword: mustChangePassword,
    ));
    router = buildRouter()..go('/application');
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(
      routerConfig: router,
      locale: const Locale('bn'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openEdit(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('startCorrection')));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationWizardView), findsOneWidget);
  }

  testWidgets('after resubmitting, the status page shows the new state', (tester) async {
    await open(tester);
    await openEdit(tester);
    stored = applicantJson(canEdit: false, status: 'pending', resubmissionCount: 1);

    final context = tester.element(find.byType(RegistrationWizardView));
    final bloc = context.read<RegistrationBloc>();
    bloc.emit(bloc.state.copyWith(submitStatus: SubmitStatus.success, successId: '41'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationStatusPage), findsOneWidget);
    expect(find.byKey(const Key('startCorrection')), findsNothing);
  });

  testWidgets('system back in the wizard returns to the status page', (tester) async {
    await open(tester);
    await openEdit(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationStatusPage), findsOneWidget);
    expect(find.byType(RegistrationWizardView), findsNothing);
  });

  testWidgets('a forced password change offers no way back', (tester) async {
    await open(tester, mustChangePassword: true);
    expect(find.byType(ApplicantChangePasswordPage), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    expect(find.byType(BackButton), findsNothing);
    expect(find.text(_bn.memberChangePasswordSaveButton), findsWidgets);
  });
}
