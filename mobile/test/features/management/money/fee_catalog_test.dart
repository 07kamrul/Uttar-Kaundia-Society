import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/data/fee_types_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/domain/fee_type_draft.dart';
import 'package:kaundia_app/features/management/domain/fee_type_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/fee_calculator_cubit.dart';
import 'package:kaundia_app/features/management/presentation/bloc/fee_catalog_cubit.dart';
import 'package:kaundia_app/features/management/presentation/bloc/fee_history_cubit.dart';
import 'package:kaundia_app/features/management/presentation/bloc/fee_rate_wizard_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'fees_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

class _MockAdmin extends Mock implements AdminRepository {}

const _offline = ApiException(type: ApiExceptionType.network);
const _draft = FeeTypeDraft(
  key: 'gate_fee',
  labelBn: 'গেট ফি',
  labelEn: 'Gate fee',
  calculation: FeeCalculation.headAdditional,
  unit: FeeUnit.taka,
  isRecurring: true,
  isPayOnce: false,
  group: FeeGroup.installment,
);

void main() {
  setUpAll(() {
    registerFallbackValue(_draft);
    registerFallbackValue(const FeeRateInput(parts: {}));
    registerFallbackValue(gateFee);
    registerFallbackValue(const FeeCalculationInput());
  });

  group('rules', () {
    test('a key comes from the English name and must be one the server takes', () {
      expect(slugFeeKey('  Gate & Road Fee 2026! '), 'gate_road_fee_2026');
      expect(slugFeeKey('a' * 80), hasLength(64));
      for (final (key, ok) in [('gate_fee', true), ('a', false), ('2_fee', false), ('Gate', false), ('', false)]) {
        expect(isValidFeeKey(key), ok, reason: key);
      }
    });

    test('a rate is complete when every figure its kind needs is there', () {
      bool complete(FeeCalculation kind, Map<FeeRatePart, num> parts) => FeeRateInput(parts: parts).isCompleteFor(kind);
      expect(complete(FeeCalculation.fixed, {}), isFalse);
      expect(complete(FeeCalculation.fixed, {FeeRatePart.amount: 0}), isTrue);
      const tier = {FeeRatePart.baseAmount: 100, FeeRatePart.additionalRate: 20};
      expect(complete(FeeCalculation.tiered, tier), isFalse);
      expect(complete(FeeCalculation.tiered, {...tier, FeeRatePart.baseThreshold: 0}), isFalse);
      expect(complete(FeeCalculation.tiered, {...tier, FeeRatePart.baseThreshold: 5}), isTrue);
      expect(complete(FeeCalculation.headAdditional, {FeeRatePart.head: 1}), isFalse);
      expect(complete(FeeCalculation.variable, {}), isFalse);
      expect(complete(FeeCalculation.variable, {FeeRatePart.maximum: 9}), isTrue);
      expect(complete(FeeCalculation.variable, {FeeRatePart.minimum: 10, FeeRatePart.maximum: 9}), isFalse);
      expect(complete(FeeCalculation.unknown, {FeeRatePart.amount: 1}), isFalse);
    });
  });

  group('repository', () {
    late _MockApi api;
    late FeeTypesRepository repo;
    setUp(() {
      api = _MockApi();
      repo = FeeTypesRepository(apiClient: api);
      when(() => api.post(any(), any())).thenAnswer((_) async => feeTypeJson('gate_fee'));
      when(() => api.put(any(), any())).thenAnswer((_) async => feeTypeJson('gate_fee'));
    });

    test('creates with the names the server knows', () async {
      await repo.create(_draft);
      verify(() => api.post('/admin/fee-types', {
            'key': 'gate_fee',
            'label_bn': 'গেট ফি',
            'label_en': 'Gate fee',
            'calculation_type': 'head_additional',
            'unit': 'taka',
            'is_recurring': true,
            'is_pay_once': false,
            'fee_category': 'installment',
          })).called(1);
    });

    test('an edit sends only what changed, never key or kind', () async {
      final draft = FeeTypeDraft.of(gateFee).copyWith(labelBn: 'নতুন', isPayOnce: true);
      await repo.update(gateFee, draft);
      verify(() => api.put('/admin/fee-types/gate_fee', {'label_bn': 'নতুন', 'is_pay_once': true})).called(1);
    });

    test('switches a fee on and off', () async {
      await repo.setActive('gate_fee', active: false);
      verify(() => api.put('/admin/fee-types/gate_fee', {'is_active': false})).called(1);
    });

    test('a tiered rate goes up as one version', () async {
      await repo.addVersion(
          'monthly_subscription',
          const FeeRateInput(
            parts: {FeeRatePart.baseAmount: 100, FeeRatePart.additionalRate: 20.5, FeeRatePart.baseThreshold: 5},
            unit: FeeUnit.taka,
            startDate: '2026-11-01',
          ));
      verify(() => api.post('/admin/fee-types/monthly_subscription/versions', {
            'base_amount': 100,
            'additional_rate': 20.5,
            'base_threshold': 5,
            'unit': 'taka',
            'start_date': '2026-11-01',
          })).called(1);
    });

    test('reads versions', () async {
      when(() => api.getUri('/admin/fee-types/gate_fee/versions')).thenAnswer((_) async => [
            {
              'start_date': '2026-01-01',
              'end_date': null,
              'status': 1,
              'values': {'gate_fee': 150.0}
            }
          ]);
      final rate = (await repo.versions(gateFee)).single;
      expect(rate.parts, {FeeRatePart.amount: 150.0});
    });

    test('asks the server to calculate', () async {
      when(() => api.post(any(), any())).thenAnswer((_) async => {'calculation_type': 'tiered', 'total': 120.5});
      expect(await repo.calculate('m', const FeeCalculationInput(landSize: 5.5)), 120.5);
      verify(() => api.post('/admin/fee-types/m/calculate', {'land_size': 5.5})).called(1);
      await repo.calculate('p', const FeeCalculationInput(additionalHeads: 2));
      verify(() => api.post('/admin/fee-types/p/calculate', {'additional_heads': 2})).called(1);
    });
  });

  group('cubits', () {
    late MockFeeTypesRepo repo;
    setUp(() {
      repo = MockFeeTypesRepo();
      when(repo.list).thenAnswer((_) async => allFeeTypes);
    });

    test('counts active, inactive and fees without a rate', () async {
      final cubit = FeeCatalogCubit(repo);
      await cubit.load();
      final data = cubit.state.data!;
      expect([data.active.length, data.inactiveCount, data.missingRateCount], [4, 1, 1]);
      cubit.search('gate');
      expect(cubit.state.data!.visible(FeeGroup.other), [gateFee]);
      expect(cubit.state.data!.visible(FeeGroup.installment), isEmpty);
    });

    test('a new rate is sent once and the list read again, keeping the search', () async {
      final running = Completer<void>();
      when(() => repo.addVersion(any(), any())).thenAnswer((_) => running.future);
      final cubit = FeeCatalogCubit(repo);
      await cubit.load();
      cubit.search('gate');
      const rate = FeeRateInput(parts: {FeeRatePart.amount: 1});
      final first = cubit.addVersion(gateFee, rate);
      expect(await cubit.addVersion(gateFee, rate), isFalse);
      running.complete();
      expect(await first, isTrue);
      verify(() => repo.addVersion('gate_fee', rate)).called(1);
      expect(cubit.state.data!.query, 'gate');
      expect(await cubit.addVersion(gateFee, const FeeRateInput(parts: {})), isFalse, reason: 'incomplete');
    });

    test('history: a failure can be tried again', () async {
      when(() => repo.versions(any())).thenAnswer((_) async => throw _offline);
      final cubit = FeeHistoryCubit(repo, gateFee);
      await cubit.load();
      expect(cubit.state.error, _offline);
      when(() => repo.versions(any())).thenAnswer((_) async => [gateFee.latestRate!]);
      await cubit.load();
      expect(cubit.state.error, isNull);
      expect(cubit.state.rates, hasLength(1));
    });

    test('calculator: changing the fee drops the old answer, also one still under way', () async {
      final slow = Completer<num>();
      when(() => repo.calculate(any(), any())).thenAnswer((_) => slow.future);
      final cubit = FeeCalculatorCubit(repo);
      final running = cubit.calculate('m', const FeeCalculationInput(landSize: 5));
      cubit.clear();
      slow.complete(100);
      await running;
      expect(cubit.state.total, isNull);
      expect(cubit.state.isBusy, isFalse);
      when(() => repo.calculate(any(), any())).thenAnswer((_) async => 120.5);
      await cubit.calculate('m', const FeeCalculationInput(landSize: 5));
      expect(cubit.state.total, 120.5);
    });
  });

  group('wizard', () {
    final today = DateTime(2026, 10, 14);
    late _MockAdmin admin;
    FeeSetting row(num value, String start) =>
        FeeSetting(id: start, key: 'gate_fee', value: value, startDate: start, status: 1, unit: 'taka');

    setUp(() {
      admin = _MockAdmin();
      when(() => admin.createFeeSettingVersion(
          key: any(named: 'key'),
          value: any(named: 'value'),
          unit: any(named: 'unit'),
          startDate: any(named: 'startDate'),
          feeCategory: any(named: 'feeCategory'))).thenAnswer((_) async => row(1, '2026-10-14'));
    });

    FeeRateWizardCubit make() => FeeRateWizardCubit(repository: admin, now: () => today);

    test('the first rate of a fee can be set, with the unit and group of the fee', () async {
      when(() => admin.getFeeSettingHistory(any())).thenAnswer((_) async => []);
      final cubit = make();
      await cubit.selectKey('gate_fee', fee: gateFee);
      cubit.setAmount('১,৫০০.৫০');
      expect(cubit.state.canNext, isTrue);
      cubit
        ..next()
        ..next();
      await cubit.confirm();
      verify(() => admin.createFeeSettingVersion(
          key: 'gate_fee', value: 1500.5, unit: 'taka', startDate: '2026-10-14', feeCategory: 'other')).called(1);
      expect(cubit.state.done, isTrue);
    });

    test('the same amount as now is refused, and so are more than two decimals', () async {
      when(() => admin.getFeeSettingHistory(any())).thenAnswer((_) async => [row(150, '2026-01-01')]);
      final cubit = make();
      await cubit.selectKey('gate_fee', fee: gateFee);
      cubit.setAmount('150.00');
      expect(cubit.state.isSameAsCurrent, isTrue);
      expect(cubit.state.canNext, isFalse);
      cubit.setAmount('150.123');
      expect(cubit.state.canNext, isFalse);
    });

    test('a scheduled rate is named', () async {
      when(() => admin.getFeeSettingHistory(any()))
          .thenAnswer((_) async => [row(200, '2026-12-01'), row(150, '2026-01-01')]);
      final cubit = make();
      await cubit.selectKey('gate_fee', fee: gateFee);
      expect(cubit.state.scheduled?.value, 200);
    });

    test('without the history nothing can be saved', () async {
      when(() => admin.getFeeSettingHistory(any())).thenAnswer((_) async => throw _offline);
      final cubit = make();
      await cubit.selectKey('gate_fee', fee: gateFee);
      cubit.setAmount('10');
      expect(cubit.state.historyFailed, isTrue);
      expect(cubit.state.canNext, isFalse);
    });

    test('the history of a fee chosen earlier is ignored', () async {
      final slow = Completer<List<FeeSetting>>();
      when(() => admin.getFeeSettingHistory('gate_fee')).thenAnswer((_) => slow.future);
      when(() => admin.getFeeSettingHistory('other')).thenAnswer((_) async => [row(7, '2026-01-01')]);
      final cubit = make();
      final first = cubit.selectKey('gate_fee', fee: gateFee);
      await cubit.selectKey('other');
      slow.complete([row(999, '2026-01-01')]);
      await first;
      expect(cubit.state.current!.value, 7);
    });
  });
}
