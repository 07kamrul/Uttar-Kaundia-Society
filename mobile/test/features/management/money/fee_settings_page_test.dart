import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/domain/fee_type_draft.dart';
import 'package:kaundia_app/features/management/domain/fee_type_entities.dart';
import 'package:kaundia_app/features/management/pages/fee_settings_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/narrow.dart';
import '../../../support/pump_app.dart';
import 'fees_fixtures.dart';
import 'finance_fixtures.dart' show MockAdminRepo;

const _offline = ApiException(type: ApiExceptionType.network);
const _anyDraft = FeeTypeDraft(
    key: 'k',
    labelBn: '',
    labelEn: '',
    calculation: FeeCalculation.fixed,
    unit: FeeUnit.taka,
    isRecurring: false,
    isPayOnce: false,
    group: FeeGroup.other);

void main() {
  final bn = AppLocalizationsBn();
  late MockFeeTypesRepo repo;
  late MockAdminRepo admin;

  setUpAll(() {
    registerFallbackValue(_anyDraft);
    registerFallbackValue(gateFee);
    registerFallbackValue(const FeeRateInput(parts: {}));
    registerFallbackValue(const FeeCalculationInput());
  });

  setUp(() {
    repo = MockFeeTypesRepo();
    admin = MockAdminRepo();
    when(repo.list).thenAnswer((_) async => allFeeTypes);
    when(() => repo.addVersion(any(), any())).thenAnswer((_) async {});
    when(() => repo.setActive(any(), active: any(named: 'active'))).thenAnswer((_) async {});
    when(() => repo.create(any())).thenAnswer((_) async {});
    when(() => repo.update(any(), any())).thenAnswer((_) async {});
    when(() => admin.getFeeSettingHistory(any())).thenAnswer((_) async => []);
  });

  FeeSettingsPage page({bool wizard = false, String? initialKey}) => FeeSettingsPage(
        repository: admin,
        feeTypes: repo,
        wizardEnabled: wizard,
        initialKey: initialKey,
        now: () => DateTime(2026, 10, 14),
      );

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) => tap(tester, find.byKey(Key(key)));

  Future<void> pick(WidgetTester tester, String field, String option) async {
    await tapKey(tester, field);
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pumpAndSettle();
  }

  group('list', () {
    testWidgets('groups fees with their rate, and marks one without', (tester) async {
      await pumpBn(tester, page());
      expect(find.text(bn.adminFeeSettingsGroupsInstallment), findsOneWidget);
      expect(find.textContaining('২০.৫০'), findsWidgets);
      expect(find.text(bn.adminFeeSettingsHeadSummary('৫০০', '২০০')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('feeCard_road_repair')), matching: find.text(bn.adminFeeSettingsNoVersion)),
          findsOneWidget);
    });

    testWidgets('search narrows by name or key', (tester) async {
      await pumpBn(tester, page());
      await type(tester, 'feeSearch', 'গেট');
      expect(find.byKey(const Key('feeCard_gate_fee')), findsOneWidget);
      expect(find.byKey(const Key('feeCard_picnic_fee')), findsNothing);
    });

    testWidgets('a failed load can be tried again', (tester) async {
      when(repo.list).thenAnswer((_) async => throw _offline);
      await pumpBn(tester, page());
      expect(find.text(bn.adminFeeSettingsErrorsLoadFailed), findsOneWidget);
    });

    testWidgets('history tells the running rate from a scheduled one', (tester) async {
      when(() => repo.versions(any())).thenAnswer((_) async => const [
            FeeRate(startDate: '2026-12-01', parts: {FeeRatePart.amount: 200}),
            FeeRate(startDate: '2026-01-01', endDate: '2026-11-30', parts: {FeeRatePart.amount: 150}),
            FeeRate(startDate: '2025-01-01', endDate: '2025-12-31', parts: {FeeRatePart.amount: 120}),
          ]);
      await pumpBn(tester, page());
      await tapKey(tester, 'feeHistory_gate_fee');
      Finder inRow(String start, String text) =>
          find.descendant(of: find.byKey(Key('feeRate_$start')), matching: find.text(text));
      expect(inRow('2026-12-01', bn.adminNoticesStatusScheduled), findsOneWidget);
      expect(inRow('2026-01-01', bn.adminFeeSettingsActive), findsOneWidget);
      expect(inRow('2025-01-01', bn.adminFeeSettingsInactive), findsOneWidget);
    });

    testWidgets('switching off a paid fee names the payments and asks first', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'feeActive_gate_fee');
      expect(find.text(bn.adminFeeSettingsDeactivateConfirmMessage('৩')), findsOneWidget);
      verifyNever(() => repo.setActive(any(), active: any(named: 'active')));
      await tap(tester, find.text(bn.adminFeeSettingsDeactivateConfirmButton));
      verify(() => repo.setActive('gate_fee', active: false)).called(1);
      expect(find.text(bn.adminFeeSettingsFeeDeactivated), findsOneWidget);
      await tapKey(tester, 'feeActive_road_repair');
      verify(() => repo.setActive('road_repair', active: true)).called(1);
    });
  });

  group('new rate', () {
    testWidgets('a tiered rate asks for three figures and a confirmation', (tester) async {
      await pumpBn(tester, page());
      await pick(tester, 'feeVersionKey', bn.adminFeeSettingsKeysMonthlySubscription);
      await type(tester, 'feePart_base_amount', '১০০');
      await type(tester, 'feePart_additional_rate', '20.25');
      await tapKey(tester, 'feeVersionSave');
      expect(find.text(bn.adminFeeSettingsConfirmTitle), findsNothing, reason: 'threshold missing');
      await type(tester, 'feePart_base_threshold', '5');
      await tapKey(tester, 'feeVersionSave');
      expect(find.text(bn.adminFeeSettingsConfirmTitle), findsOneWidget);
      verifyNever(() => repo.addVersion(any(), any()));
      await tap(tester, find.text(bn.adminFeeSettingsFormSubmit).last);
      final sent = verify(() => repo.addVersion('monthly_subscription', captureAny())).captured.single as FeeRateInput;
      expect(sent.parts,
          {FeeRatePart.baseAmount: 100, FeeRatePart.additionalRate: 20.25, FeeRatePart.baseThreshold: 5});
      expect(find.text(bn.adminFeeSettingsVersionSaved), findsOneWidget);
      expect(find.byKey(const Key('feePart_base_amount')), findsNothing);
    });

    testWidgets('a failure keeps what was typed', (tester) async {
      when(() => repo.addVersion(any(), any())).thenAnswer((_) async => throw _offline);
      await pumpBn(tester, page(initialKey: 'gate_fee'));
      await type(tester, 'feePart_value', '175');
      await tapKey(tester, 'feeVersionSave');
      await tap(tester, find.text(bn.adminFeeSettingsFormSubmit).last);
      expect(find.text(bn.apiErrorOffline), findsOneWidget);
      expect(find.text('175'), findsOneWidget);
    });

    testWidgets('a figure that cannot be read says so and is not sent', (tester) async {
      await pumpBn(tester, page(initialKey: 'gate_fee'));
      await type(tester, 'feePart_value', '1.234');
      expect(find.text(bn.apiErrorInvalidInput), findsOneWidget);
      await tapKey(tester, 'feeVersionSave');
      expect(find.text(bn.adminFeeSettingsConfirmTitle), findsNothing);
    });
  });

  group('calculator', () {
    testWidgets('the server works it out', (tester) async {
      when(() => repo.calculate(any(), any())).thenAnswer((_) async => 120.5);
      await pumpBn(tester, page());
      await type(tester, 'feeCalcInput', '5.5');
      await tapKey(tester, 'feeCalcButton');
      expect(find.text('৳ ১২০.৫০'), findsOneWidget);
      final sent =
          verify(() => repo.calculate('monthly_subscription', captureAny())).captured.single as FeeCalculationInput;
      expect(sent.landSize, 5.5);
      await pick(tester, 'feeCalcKey', bn.adminFeeSettingsKeysPicnicFee);
      expect(find.text('৳ ১২০.৫০'), findsNothing);
    });

    testWidgets('no rate in force is said in words', (tester) async {
      when(() => repo.calculate(any(), any())).thenAnswer((_) async => throw const ApiException(
          type: ApiExceptionType.server, statusCode: 409, message: "No active version configured for 'x'"));
      await pumpBn(tester, page());
      await type(tester, 'feeCalcInput', '5');
      await tapKey(tester, 'feeCalcButton');
      expect(find.text(bn.adminFeeSettingsCalcUnavailable), findsOneWidget);
      expect(find.textContaining('No active version'), findsNothing);
    });
  });

  group('fee type form', () {
    testWidgets('creates a fee; the key follows the English name', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'feeNew');
      await type(tester, 'feeLabelBn', 'রাস্তা');
      await type(tester, 'feeLabelEn', 'Gate fee');
      expect(find.text(bn.adminFeeSettingsNewFeeKeyTaken), findsOneWidget);
      await type(tester, 'feeLabelEn', 'Road Fee');
      expect(find.text('road_fee'), findsOneWidget);
      await pick(tester, 'feeCalcType', bn.adminFeeSettingsCalcTypesTiered);
      await tapKey(tester, 'feeTypeSave');
      final draft = verify(() => repo.create(captureAny())).captured.single as FeeTypeDraft;
      expect([draft.key, draft.labelBn, draft.calculation], ['road_fee', 'রাস্তা', FeeCalculation.tiered]);
      expect(find.byKey(const Key('feeLabelBn')), findsNothing);
      expect(find.text(bn.adminFeeSettingsFeeTypeCreated), findsOneWidget);
    });

    testWidgets('a key typed by hand stays and must be valid', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'feeNew');
      await type(tester, 'feeKey', '9x');
      await type(tester, 'feeLabelEn', 'Road');
      expect(find.text('9x'), findsOneWidget);
      expect(find.text(bn.adminFeeSettingsNewFeeKeyInvalid), findsOneWidget);
    });

    testWidgets('a duplicate found by the server keeps the form', (tester) async {
      when(() => repo.create(any())).thenAnswer((_) async =>
          throw const ApiException(type: ApiExceptionType.server, statusCode: 409, message: 'already exists'));
      await pumpBn(tester, page());
      await tapKey(tester, 'feeNew');
      await type(tester, 'feeLabelBn', 'রাস্তা');
      await type(tester, 'feeLabelEn', 'Road');
      await tapKey(tester, 'feeTypeSave');
      expect(find.text(bn.adminFeeSettingsNewFeeKeyTaken), findsOneWidget);
      expect(find.text('রাস্তা'), findsOneWidget);
    });

    testWidgets('editing locks key and kind and needs a change', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'feeEdit_gate_fee');
      expect(find.byKey(const Key('feeKey')), findsNothing);
      expect(find.byKey(const Key('feeCalcType')), findsNothing);
      await tapKey(tester, 'feeTypeSave');
      verifyNever(() => repo.update(any(), any()));
      await tapKey(tester, 'feePayOnce');
      await tapKey(tester, 'feeTypeSave');
      final draft = verify(() => repo.update(gateFee, captureAny())).captured.single as FeeTypeDraft;
      expect(draft.isPayOnce, isTrue);
      expect(find.text(bn.adminFeeSettingsFeeTypeUpdated), findsOneWidget);
    });
  });

  group('wizard', () {
    setUp(() {
      when(() => admin.createFeeSettingVersion(
              key: any(named: 'key'),
              value: any(named: 'value'),
              unit: any(named: 'unit'),
              startDate: any(named: 'startDate'),
              feeCategory: any(named: 'feeCategory')))
          .thenAnswer((_) async =>
              const FeeSetting(id: '1', key: 'gate_fee', value: 1, startDate: '2026-10-14', status: 1));
    });

    testWidgets('offers only active fixed fees and points to the rest', (tester) async {
      await pumpBn(tester, page(wizard: true));
      expect(find.byKey(const Key('feeWizardFee_gate_fee')), findsOneWidget);
      expect(find.byKey(const Key('feeWizardFee_picnic_fee')), findsNothing);
      expect(find.byKey(const Key('feeWizardFee_road_repair')), findsNothing);
      expect(find.text(bn.adminFeeSettingsWizardOtherHint), findsOneWidget);
    });

    testWidgets('sets a first rate, says when it starts and can start again', (tester) async {
      await pumpBn(tester, page(wizard: true));
      await tapKey(tester, 'feeWizardFee_gate_fee');
      expect(find.text(bn.adminFeeSettingsWizardNoCurrent), findsOneWidget);
      await type(tester, 'feeWizardAmount', '১৭৫.৫০');
      await tapKey(tester, 'feeWizardNext');
      await tapKey(tester, 'feeWizardNext');
      expect(find.text(bn.adminFeeSettingsWizardSummaryNoOld('৳ ১৭৫.৫০', '১৪ অক্টোবর ২০২৬')), findsOneWidget);
      await tapKey(tester, 'feeWizardConfirm');
      expect(find.text(bn.adminFeeSettingsWizardDone('১৪ অক্টোবর ২০২৬')), findsOneWidget);
      verify(repo.list).called(2);
      await tapKey(tester, 'feeWizardAgain');
      expect(find.byKey(const Key('feeWizardFee_gate_fee')), findsOneWidget);
      expect(find.byKey(const Key('feeWizardAmount')), findsNothing);
    });

    testWidgets('a link to one fee opens the full form with that fee chosen', (tester) async {
      await pumpBn(tester, page(wizard: true, initialKey: 'monthly_subscription'));
      expect(find.byKey(const Key('feePart_base_threshold')), findsOneWidget);
    });

    testWidgets('a failed history offers another try', (tester) async {
      when(() => admin.getFeeSettingHistory(any())).thenAnswer((_) async => throw _offline);
      await pumpBn(tester, page(wizard: true));
      await tapKey(tester, 'feeWizardFee_gate_fee');
      expect(find.text(bn.adminFeeSettingsWizardHistoryError), findsOneWidget);
      when(() => admin.getFeeSettingHistory(any())).thenAnswer((_) async => []);
      await tapKey(tester, 'feeWizardRetry');
      expect(find.byKey(const Key('feeWizardAmount')), findsOneWidget);
    });
  });

  group('small phone with large text', () {
    testWidgets('page with history fits', (tester) async {
      when(() => repo.versions(any())).thenAnswer((_) async => [monthlyFee.latestRate!]);
      await pumpNarrow(tester, page(initialKey: 'monthly_subscription'), height: 12000);
      await tapKey(tester, 'feeHistory_monthly_subscription');
      expect(tester.takeException(), isNull);
    });

    testWidgets('wizard and form fit', (tester) async {
      await pumpNarrow(tester, page(wizard: true));
      await tapKey(tester, 'feeWizardFee_gate_fee');
      await type(tester, 'feeWizardAmount', '100');
      await tapKey(tester, 'feeWizardNext');
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'feeNew');
      expect(tester.takeException(), isNull);
    });
  });
}
