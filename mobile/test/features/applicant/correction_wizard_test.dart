import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/applicant/data/applicant_repository.dart';
import 'package:kaundia_app/features/applicant/domain/applicant_application.dart';
import 'package:kaundia_app/features/applicant/domain/application_review.dart';
import 'package:kaundia_app/features/registration/data/geo_repository.dart';
import 'package:kaundia_app/features/registration/data/registration_draft_service.dart';
import 'package:kaundia_app/features/registration/data/registration_repository.dart';
import 'package:kaundia_app/features/registration/domain/reg_flags.dart';
import 'package:kaundia_app/features/registration/domain/registration_form.dart';
import 'package:kaundia_app/features/registration/presentation/bloc/registration_bloc.dart';
import 'package:kaundia_app/features/registration/presentation/pages/registration_page.dart';
import 'package:kaundia_app/l10n/app_localizations.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import '../registration/registration_bloc_test.dart';
import 'applicant_fixtures.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockApplicantRepository extends Mock implements ApplicantRepository {}

final _bn = AppLocalizationsBn();

void main() {
  late _MockApplicantRepository repo;
  late MockAppPreferences prefs;
  late MockFeeRepository feeRepo;
  late MockGeoRepository geoRepo;
  late MockConfigListRepository listRepo;

  setUpAll(() => registerFallbackValue(const RegistrationForm()));

  setUp(() {
    repo = _MockApplicantRepository();
    prefs = MockAppPreferences();
    feeRepo = MockFeeRepository();
    geoRepo = MockGeoRepository();
    listRepo = MockConfigListRepository();
    when(() => feeRepo.getAdmissionFee()).thenAnswer((_) async => 500.0);
    when(() => feeRepo.getSubscriptionQuote(any())).thenThrow(const ApiException(type: ApiExceptionType.network));
    when(() => geoRepo.load())
        .thenAnswer((_) async => GeoData(divisions: const [], districts: const [], upazilas: const []));
    when(() => listRepo.getValues(any(), any())).thenAnswer((i) async => i.positionalArguments[1] as List<String>);
  });

  Future<void> stubApplication(Map<String, dynamic> json) async {
    final api = _MockApiClient();
    when(() => api.getUri(any())).thenAnswer((_) async => json);
    final app = await ApplicantRepository(apiClient: api).getApplication();
    when(() => repo.getApplication()).thenAnswer((_) async => app);
  }

  RegistrationBloc build() {
    final bloc = RegistrationBloc(
      registrationRepository: repo,
      loadCorrection: repo.loadCorrection,
      feeRepository: feeRepo,
      geoRepository: geoRepo,
      configListRepository: listRepo,
      draftService: RegistrationDraftService(preferences: prefs),
      flags: RegFlags.off,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<RegistrationState> start(RegistrationBloc bloc) async {
    bloc.add(const RegistrationStarted());
    return bloc.stream.firstWhere((s) => s.status != RegistrationStatus.loading);
  }

  group('correction bloc', () {
    setUp(() => when(() => repo.loadCorrection())
        .thenAnswer((_) async => correctionFrom(await repo.getApplication())));

    test('opens the stored application on the first flagged step', () async {
      await stubApplication(applicantJson());
      final s = await start(build());
      expect(s.status, RegistrationStatus.ready);
      expect(s.form.fullName, 'রহিম উদ্দিন');
      expect(s.currentStep, 2);
      expect(s.correction!.steps, {2, 3});
      expect(s.correction!.round, 1);
      expect(s.draftRestored, isFalse);
    });

    test('never reads or writes the public registration draft', () async {
      await stubApplication(applicantJson());
      final bloc = build();
      await start(bloc);
      bloc
        ..add(const MemberFieldChanged(MemberField.fullName, 'নতুন'))
        ..add(const StepPrevRequested());
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect(bloc.state.form.fullName, 'নতুন');
      verifyZeroInteractions(prefs);
    });

    test('a locked application cannot be edited', () async {
      await stubApplication(applicantJson(canEdit: false, status: 'pending', resubmissionCount: 1));
      expect((await start(build())).status, RegistrationStatus.locked);
    });

    test('a failed load never shows an empty form that could overwrite the record', () async {
      when(() => repo.getApplication()).thenThrow(const ApiException(type: ApiExceptionType.network));
      final bloc = build();
      expect((await start(bloc)).status, RegistrationStatus.loadFailed);
      bloc.add(const SubmitRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verifyNever(() => repo.submit(any(),
          admissionFee: any(named: 'admissionFee'), subscription: any(named: 'subscription')));
    });

    test('choosing another payment method drops the stored account', () async {
      await stubApplication(applicantJson());
      final bloc = build();
      await start(bloc);
      bloc.add(const PaymentMethodSelected(PaymentMethod.bkash));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.form.paymentAccountId, 7);
      bloc.add(const PaymentMethodSelected(PaymentMethod.nagad));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.form.paymentAccountId, isNull);
    });
  });

  group('correction wizard', () {
    Future<void> pump(WidgetTester tester, RegistrationState state) async {
      useTallViewport(tester);
      final bloc = build();
      bloc.emit(state);
      final router = GoRouter(initialLocation: '/application/edit', routes: [
        GoRoute(
            path: '/application/edit',
            builder: (_, __) => RegistrationWizardView(bloc: bloc, isCorrection: true)),
        GoRoute(
            path: '/application',
            builder: (_, s) => Text(s.extra == true ? 'status-resubmitted' : 'status-page')),
      ]);
      await tester.pumpWidget(MaterialApp.router(
        locale: const Locale('bn'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ));
      await tester.pump();
    }

    const context = CorrectionContext(
      reason: 'দলিল অস্পষ্ট',
      fields: [CorrectionField.documents],
      round: 2,
    );
    const ready = RegistrationState(
      status: RegistrationStatus.ready,
      feeStatus: FeeStatus.loaded,
      admissionFee: 500,
      currentStep: 6,
      correction: context,
    );

    testWidgets('shows the reason, the sections to fix and the resubmit button', (tester) async {
      await pump(tester, ready);
      expect(find.text(_bn.applicationEditBannerTitle('২')), findsOneWidget);
      expect(find.textContaining('দলিল অস্পষ্ট'), findsOneWidget);
      expect(find.text(_bn.applicationFieldsDocuments), findsOneWidget);
      expect(find.text(_bn.applicationEditResubmit), findsOneWidget);
      expect(find.byKey(const Key('stepNeedsFix_2')), findsOneWidget);
      expect(find.byKey(const Key('stepNeedsFix_3')), findsNothing);
      expect(find.text(_bn.registrationHeaderLoginLink), findsNothing);
    });

    testWidgets('a failed load offers a retry and no form', (tester) async {
      await pump(tester, const RegistrationState(status: RegistrationStatus.loadFailed));
      expect(find.text(_bn.applicationEditLoadFailed), findsOneWidget);
      expect(find.text(_bn.registrationNavNext), findsNothing);
    });

    testWidgets('a locked application goes back to the status page', (tester) async {
      await pump(tester, const RegistrationState(status: RegistrationStatus.locked));
      await tester.pumpAndSettle();
      expect(find.text('status-page'), findsOneWidget);
    });

    testWidgets('success returns to the status page with the thank-you notice', (tester) async {
      when(() => repo.submit(any(),
              admissionFee: any(named: 'admissionFee'), subscription: any(named: 'subscription')))
          .thenAnswer((_) async => const SubmissionResult(id: '41'));
      await pump(tester, ready);
      final bloc = tester.widget<RegistrationWizardView>(find.byType(RegistrationWizardView)).bloc!;
      bloc.emit(ready.copyWith(submitStatus: SubmitStatus.success, successId: '41'));
      await tester.pumpAndSettle();
      expect(find.text('status-resubmitted'), findsOneWidget);
    });
  });
}
