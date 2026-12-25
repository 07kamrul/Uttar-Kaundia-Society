import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/registration/data/registration_config_repository.dart';
import 'package:kaundia_app/features/registration/data/registration_draft_service.dart';
import 'package:kaundia_app/features/registration/domain/reg_flags.dart';
import 'package:kaundia_app/features/registration/domain/registration_form.dart';
import 'package:kaundia_app/features/registration/domain/registration_payload_mapper.dart';
import 'package:kaundia_app/features/registration/domain/registration_validators.dart';
import 'package:kaundia_app/features/registration/presentation/bloc/registration_bloc.dart';
import 'package:kaundia_app/features/registration/presentation/widgets/declaration_step.dart';
import 'package:kaundia_app/features/registration/presentation/widgets/payment_step.dart';
import 'package:kaundia_app/features/registration/presentation/widgets/property_step.dart';
import 'package:kaundia_app/features/registration/presentation/widgets/registration_l10n.dart';
import 'package:kaundia_app/features/registration/presentation/widgets/registration_stepper.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import '../../support/society_accounts.dart';
import 'registration_bloc_test.dart';

final _bn = AppLocalizationsBn();
const _png = 'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

class _MockConfigRepo extends Mock implements RegistrationConfigRepository {}

void main() {
  late _MockConfigRepo config;
  late MockRegistrationRepository registrations;

  setUpAll(() => registerFallbackValue(const RegistrationForm()));
  setUp(() {
    config = _MockConfigRepo();
    registrations = MockRegistrationRepository();
  });

  RegistrationBloc build(RegistrationState state) {
    final prefs = MockAppPreferences();
    when(() => prefs.setRegistrationDraft(any())).thenAnswer((_) async {});
    final bloc = RegistrationBloc(
      registrationRepository: registrations,
      feeRepository: MockFeeRepository(),
      geoRepository: MockGeoRepository(),
      configListRepository: MockConfigListRepository(),
      registrationConfigRepository: config,
      draftService: RegistrationDraftService(preferences: prefs),
    );
    addTearDown(bloc.close);
    // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
    bloc.emit(state);
    return bloc;
  }

  RegistrationState paying(PaymentMethod method, {int? accountId}) => submitReadyState().copyWith(
        currentStep: 4,
        form: submitReadyState().form.copyWith(paymentMethod: method, paymentAccountId: () => accountId),
        paymentAccounts: [bankAccount, bkashAccount, secondBkashAccount],
      );

  Future<RegistrationState> after(RegistrationBloc bloc, RegistrationEvent event) async {
    bloc.add(event);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return bloc.state;
  }

  test('a complete payment step lets the applicant continue', () async {
    final s = await after(build(paying(PaymentMethod.bkash, accountId: 11)), const StepNextRequested());
    expect(s.stepErrors, isEmpty);
    expect(s.currentStep, 5);
  });

  test('cash needs no account', () async {
    expect((await after(build(paying(PaymentMethod.cash)), const StepNextRequested())).currentStep, 5);
  });

  test('a bank or mobile-banking payment must name the account', () async {
    final s = await after(build(paying(PaymentMethod.bkash)), const StepNextRequested());
    expect(s.currentStep, 4);
    expect(s.stepErrors.single.kind, RegErrorKind.paymentAccountRequired);
  });

  test('submitting with only the payment incomplete leads back to the payment step', () async {
    final state = paying(PaymentMethod.bkash).copyWith(currentStep: 6);
    expect((await after(build(state), const SubmitRequested())).currentStep, 4);
  });

  test('without the account list no bank or mobile-banking application is sent', () async {
    for (final failed in [true, false]) {
      final state = paying(PaymentMethod.bkash, accountId: 11)
          .copyWith(currentStep: 6, paymentAccounts: const [], configFailed: failed);
      final s = await after(build(state), const SubmitRequested());
      expect(s.currentStep, 4, reason: 'failed=$failed');
      expect(s.stepErrors.single.kind, RegErrorKind.paymentAccountRequired);
    }
  });

  test('a restored method or account that is no longer offered must be chosen again', () async {
    for (final state in [
      paying(PaymentMethod.nagad),
      paying(PaymentMethod.other),
      paying(PaymentMethod.mfs),
      paying(PaymentMethod.bkash, accountId: 99),
      paying(PaymentMethod.bkash, accountId: 21),
    ]) {
      final s = await after(build(state), const StepNextRequested());
      expect(s.currentStep, 4, reason: '${state.form.paymentMethod} ${state.form.paymentAccountId}');
    }
  });

  test('tapping the selected method again picks an account when none is chosen', () async {
    final bloc = build(paying(PaymentMethod.bkash));
    expect((await after(bloc, const PaymentMethodSelected(PaymentMethod.bkash))).form.paymentAccountId, 11);
    await after(bloc, const PaymentAccountSelected(12));
    expect((await after(bloc, const PaymentMethodSelected(PaymentMethod.bkash))).form.paymentAccountId, 12);
  });

  test('the draft keeps the chosen account', () {
    final drafts = RegistrationDraftService(preferences: MockAppPreferences());
    final form = validForm().copyWith(paymentMethod: PaymentMethod.bkash, paymentAccountId: () => 12);
    expect(drafts.decodeForm(drafts.encodeForm(form)).paymentAccountId, 12);
  });

  test('an account switched off meanwhile leads back to a fresh account list', () async {
    when(() => config.load()).thenAnswer((_) async => RegistrationConfig(paymentAccounts: [secondBkashAccount]));
    for (final code in ['PAYMENT_ACCOUNT_INACTIVE', 'PAYMENT_ACCOUNT_NOT_FOUND', 'PAYMENT_ACCOUNT_TYPE_MISMATCH']) {
      final bloc = build(paying(PaymentMethod.bkash, accountId: 11).copyWith(currentStep: 6));
      when(() => registrations.submit(any(),
              admissionFee: any(named: 'admissionFee'), subscription: any(named: 'subscription')))
          .thenThrow(ApiException(type: ApiExceptionType.validation, statusCode: 422, errorCode: code));
      final s = await after(bloc, const SubmitRequested());
      expect(s.currentStep, 4, reason: code);
      expect(submitItemMessage(_bn, s.submitErrors.single), _bn.paymentAccountsErrorsInactive);
      expect(s.paymentAccounts, [secondBkashAccount]);
    }
  });

  test('choosing a method chooses its first account, cash clears it', () async {
    final bloc = build(paying(PaymentMethod.cash));
    expect((await after(bloc, const PaymentMethodSelected(PaymentMethod.bkash))).form.paymentAccountId, 11);
    expect((await after(bloc, const PaymentAccountSelected(12))).form.paymentAccountId, 12);
    expect((await after(bloc, const PaymentMethodSelected(PaymentMethod.cash))).form.paymentAccountId, isNull);
  });

  test('accounts that failed to load can be loaded again', () async {
    when(() => config.load()).thenAnswer((_) async => RegistrationConfig(paymentAccounts: [bkashAccount]));
    final bloc = build(submitReadyState().copyWith(configFailed: true));
    final s = await after(bloc, const RegistrationConfigRetryRequested());
    expect(s.configFailed, isFalse);
    expect(s.paymentAccounts, [bkashAccount]);
  });

  test('the server is sent the canonical method key in both layouts', () {
    final form = validForm().copyWith(paymentMethod: PaymentMethod.bank, paymentAccountId: () => 21);
    for (final flags in [RegFlags.off, const RegFlags(simplifiedUi: true)]) {
      final payload = buildRegistrationPayload(form, admissionFee: '500', subscription: '100', flags: flags);
      expect(payload['payment_method'], 'bank');
      expect(payload['payment_account_id'], 21);
    }
  });

  Future<RegistrationBloc> pump(WidgetTester tester, RegistrationState state, Widget step) async {
    final bloc = build(state);
    await pumpBn(tester, BlocProvider.value(value: bloc, child: SingleChildScrollView(child: step)));
    return bloc;
  }

  testWidgets('the standard layout shows only accounts from the server', (tester) async {
    await pump(tester, paying(PaymentMethod.bkash, accountId: 11), const PaymentStep());
    expect(find.text('01711111111'), findsOneWidget);
    expect(find.byKey(const Key('payMethod_nagad')), findsNothing);
  });

  testWidgets('no built-in account is shown when the society has none', (tester) async {
    final state = paying(PaymentMethod.cash).copyWith(paymentAccounts: const []);
    await pump(tester, state, const PaymentStep());
    expect(find.text(_bn.registrationSimplifiedPaymentNoAccountsNote), findsOneWidget);
    expect(find.byKey(const Key('payMethod_bank')), findsNothing);
  });

  testWidgets('a stored signature is shown and can be cleared', (tester) async {
    final state = submitReadyState().copyWith(form: validForm().copyWith(memberSignature: _png));
    final bloc = await pump(tester, state, const DeclarationStep());
    expect(find.byKey(const Key('storedSignature')), findsOneWidget);
    await tester.tap(find.text(_bn.registrationSignatureClearButton));
    await tester.pumpAndSettle();
    expect(bloc.state.form.memberSignature, isEmpty);
    expect(find.byKey(const Key('storedSignature')), findsNothing);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('drawing over a stored signature asks to save the new one', (tester) async {
    final state = submitReadyState().copyWith(form: validForm().copyWith(memberSignature: _png));
    await pump(tester, state, const DeclarationStep());
    await tester.drag(find.byKey(const Key('signaturePad')), const Offset(60, 10));
    await tester.pumpAndSettle();
    expect(find.text(_bn.registrationSignatureSaveButton), findsOneWidget);
    expect(find.byKey(const Key('storedSignature')), findsNothing);
  });

  testWidgets('a stored document of a retired type stays visible and removable', (tester) async {
    final form = validForm();
    final property = form.properties.first
        .copyWith(applicableDocs: const [ApplicableDoc(type: 'পুরনো দলিল', fileName: 'old.pdf', storedPath: 'u/old.pdf')]);
    await pump(tester, submitReadyState().copyWith(form: form.copyWith(properties: [property])), const PropertyStep());
    expect(find.textContaining('পুরনো দলিল'), findsWidgets);
    expect(find.textContaining('old.pdf'), findsOneWidget);
  });

  testWidgets('a step to correct is marked by an icon and announced', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBn(tester, RegistrationStepper(currentStep: 1, stepsToFix: const {2}, onStepTapped: (_) {}));
    expect(find.descendant(of: find.byKey(const Key('stepNeedsFix_2')), matching: find.byIcon(Icons.priority_high)),
        findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(_bn.applicationStatusNeedsCorrection)), findsOneWidget);
    semantics.dispose();
  });
}
