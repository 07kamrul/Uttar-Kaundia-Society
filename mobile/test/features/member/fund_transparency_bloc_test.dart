import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/finance_repository.dart';
import 'package:kaundia_app/features/member/domain/finance_entities.dart';
import 'package:kaundia_app/features/member/domain/payment_entities.dart';
import 'package:kaundia_app/features/member/presentation/bloc/fund_transparency_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements FinanceRepository {}

const _totals = FinanceTotals(income: 100, expense: 40, net: 60);

FinanceSummary _summary({String? from, String? to, int count = 5}) =>
    FinanceSummary(
      totals: _totals,
      balance: 60,
      previous: null,
      incomeByCategory: const [],
      expenseByCategory: const [],
      previousIncomeByCategory: const [],
      previousExpenseByCategory: const [],
      series: const [],
      granularityIsYear: false,
      transactionCount: count,
      lastUpdated: null,
      periodDateFrom: from,
      periodDateTo: to,
    );

FinanceLedgerPage _ledger({int total = 60}) =>
    FinanceLedgerPage(items: const [], total: total, totals: _totals);

const _network = ApiException(type: ApiExceptionType.network);

void main() {
  late _MockRepo repo;
  late Directory tmp;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(FinancePeriod.month);
    registerFallbackValue(const FinanceLedgerFilters());
    tmp = Directory.systemTemp.createTempSync('fund_bloc_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tmp.path,
    );
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'), null);
    tmp.deleteSync(recursive: true);
  });

  setUp(() {
    repo = _MockRepo();
  });

  void stubSummary({FinanceSummary? summary}) {
    when(() => repo.getSummary(any(),
            dateFrom: any(named: 'dateFrom'), dateTo: any(named: 'dateTo')))
        .thenAnswer((_) async => summary ?? _summary());
  }

  void stubLedger() {
    when(() => repo.getTransactions(any())).thenAnswer((_) async => _ledger());
  }

  test('initial state', () {
    final bloc = FundTransparencyBloc(repository: repo);
    expect(bloc.state.status, FundStatus.loading);
    expect(bloc.state.period, FinancePeriod.month);
    expect(bloc.state.page, 1);
    expect(bloc.state.totalPages, 1);
    expect(bloc.state.isEmptyState, isFalse);
    bloc.close();
  });

  group('start / period', () {
    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'loads summary then chains the ledger with period bounds',
      build: () {
        stubSummary(summary: _summary(from: '2026-01-01', to: '2026-01-31'));
        stubLedger();
        return FundTransparencyBloc(repository: repo);
      },
      act: (b) => b.add(const FundStarted(FinancePeriod.year)),
      expect: () => [
        predicate<FundTransparencyState>((s) =>
            s.status == FundStatus.loading && s.period == FinancePeriod.year),
        predicate<FundTransparencyState>((s) =>
            s.status == FundStatus.loaded &&
            s.ledgerDateFrom == '2026-01-01' &&
            s.ledgerDateTo == '2026-01-31' &&
            s.page == 1),
        predicate<FundTransparencyState>((s) => s.ledgerLoading),
        predicate<FundTransparencyState>((s) =>
            !s.ledgerLoading && s.ledger?.total == 60 && s.totalPages == 3),
      ],
      verify: (_) {
        // Non-custom periods never forward the custom date range.
        verify(() => repo.getSummary(FinancePeriod.year,
            dateFrom: null, dateTo: null)).called(1);
      },
    );

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'custom period forwards its dates to the summary',
      build: () {
        stubSummary();
        stubLedger();
        return FundTransparencyBloc(repository: repo);
      },
      act: (b) => b.add(const FundPeriodChanged(FinancePeriod.custom,
          dateFrom: '2026-01-01', dateTo: '2026-02-01')),
      verify: (_) => verify(() => repo.getSummary(FinancePeriod.custom,
          dateFrom: '2026-01-01', dateTo: '2026-02-01')).called(1),
    );

    for (final c in const [
      (null, null),
      ('2026-01-01', ''),
      ('2026-03-01', '2026-01-01'),
    ]) {
      blocTest<FundTransparencyBloc, FundTransparencyState>(
        'ignores an invalid custom range ${c.$1}..${c.$2}',
        build: () => FundTransparencyBloc(repository: repo),
        act: (b) => b.add(FundPeriodChanged(FinancePeriod.custom,
            dateFrom: c.$1, dateTo: c.$2)),
        expect: () => <FundTransparencyState>[],
        verify: (_) => verifyNever(() => repo.getSummary(any(),
            dateFrom: any(named: 'dateFrom'), dateTo: any(named: 'dateTo'))),
      );
    }

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'emits failure when the summary fails',
      build: () {
        when(() => repo.getSummary(any(),
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'))).thenThrow(_network);
        return FundTransparencyBloc(repository: repo);
      },
      act: (b) => b.add(const FundStarted(FinancePeriod.month)),
      expect: () => [
        predicate<FundTransparencyState>((s) => s.status == FundStatus.loading),
        predicate<FundTransparencyState>(
            (s) => s.status == FundStatus.failure && s.error),
      ],
    );

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'keeps the summary but flags ledgerError when the ledger fails',
      build: () {
        stubSummary();
        when(() => repo.getTransactions(any())).thenThrow(_network);
        return FundTransparencyBloc(repository: repo);
      },
      act: (b) => b.add(const FundStarted(FinancePeriod.month)),
      expect: () => [
        predicate<FundTransparencyState>((s) => s.status == FundStatus.loading),
        predicate<FundTransparencyState>((s) => s.status == FundStatus.loaded),
        predicate<FundTransparencyState>((s) => s.ledgerLoading),
        predicate<FundTransparencyState>((s) =>
            !s.ledgerLoading && s.ledgerError && s.status == FundStatus.loaded),
      ],
    );
  });

  group('ledger filters and paging', () {
    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'applies type + search filters, resets page and reloads the ledger',
      build: () {
        stubLedger();
        return FundTransparencyBloc(repository: repo);
      },
      seed: () => const FundTransparencyState(page: 3),
      act: (b) => b.add(const FundLedgerFiltersChanged(
          type: FinanceType.income, search: ' rent ')),
      expect: () => [
        predicate<FundTransparencyState>((s) =>
            s.typeFilter == FinanceType.income &&
            s.search == ' rent ' &&
            s.page == 1),
        predicate<FundTransparencyState>((s) => s.ledgerLoading),
        predicate<FundTransparencyState>((s) => !s.ledgerLoading),
      ],
      verify: (_) {
        final f = verify(() => repo.getTransactions(captureAny()))
            .captured
            .single as FinanceLedgerFilters;
        expect(f.type, FinanceType.income);
        expect(f.search, 'rent');
        expect(f.offset, 0);
      },
    );

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'clearing filters (null) removes type and search',
      build: () {
        stubLedger();
        return FundTransparencyBloc(repository: repo);
      },
      seed: () => const FundTransparencyState(
          typeFilter: FinanceType.expense, search: 'x'),
      act: (b) => b.add(const FundLedgerFiltersChanged()),
      expect: () => [
        predicate<FundTransparencyState>(
            (s) => s.typeFilter == null && s.search == null),
        predicate<FundTransparencyState>((s) => s.ledgerLoading),
        predicate<FundTransparencyState>((s) => !s.ledgerLoading),
      ],
    );

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'moves to the next page and loads with the matching offset',
      build: () {
        stubLedger();
        return FundTransparencyBloc(repository: repo);
      },
      seed: () => FundTransparencyState(ledger: _ledger(total: 60)),
      act: (b) => b.add(const FundLedgerPageChanged(1)),
      expect: () => [
        predicate<FundTransparencyState>((s) => s.page == 2),
        predicate<FundTransparencyState>((s) => s.ledgerLoading),
        predicate<FundTransparencyState>((s) => !s.ledgerLoading),
      ],
      verify: (_) {
        final f = verify(() => repo.getTransactions(captureAny()))
            .captured
            .single as FinanceLedgerFilters;
        expect(f.offset, 25);
        expect(f.limit, 25);
      },
    );

    for (final delta in [-1, 1]) {
      blocTest<FundTransparencyBloc, FundTransparencyState>(
        'ignores out-of-range page delta $delta',
        build: () => FundTransparencyBloc(repository: repo),
        act: (b) => b.add(FundLedgerPageChanged(delta)),
        expect: () => <FundTransparencyState>[],
      );
    }

    test('stale ledger responses never overwrite newer ones', () async {
      final slow = Completer<FinanceLedgerPage>();
      var calls = 0;
      when(() => repo.getTransactions(any())).thenAnswer((_) {
        calls++;
        return calls == 1 ? slow.future : Future.value(_ledger(total: 1));
      });
      final bloc = FundTransparencyBloc(repository: repo);
      bloc.add(const FundLedgerFiltersChanged(search: 'a'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const FundLedgerFiltersChanged(search: 'b'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      slow.complete(_ledger(total: 999));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.ledger?.total, 1);
      await bloc.close();
    });
  });

  group('report download', () {
    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'saves the report and exposes the path',
      build: () {
        when(() => repo.downloadReport(
              period: any(named: 'period'),
              filters: any(named: 'filters'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
            )).thenAnswer((_) async => [1, 2]);
        return FundTransparencyBloc(repository: repo);
      },
      act: (b) => b.add(const FundReportDownloaded()),
      wait: const Duration(milliseconds: 300),
      expect: () => [
        predicate<FundTransparencyState>((s) => s.pdfDownloading),
        predicate<FundTransparencyState>((s) =>
            !s.pdfDownloading &&
            s.pdfSavedPath!.endsWith('fund-transparency-report.pdf')),
      ],
    );

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'forwards custom period dates to the report',
      build: () {
        when(() => repo.downloadReport(
              period: any(named: 'period'),
              filters: any(named: 'filters'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
            )).thenAnswer((_) async => [1]);
        return FundTransparencyBloc(repository: repo);
      },
      seed: () => const FundTransparencyState(
        period: FinancePeriod.custom,
        ledgerDateFrom: '2026-01-01',
        ledgerDateTo: '2026-01-31',
      ),
      act: (b) => b.add(const FundReportDownloaded()),
      wait: const Duration(milliseconds: 300),
      verify: (_) => verify(() => repo.downloadReport(
            period: FinancePeriod.custom,
            filters: any(named: 'filters'),
            dateFrom: '2026-01-01',
            dateTo: '2026-01-31',
          )).called(1),
    );

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'sets pdfError and releases the guard on failure',
      build: () {
        when(() => repo.downloadReport(
              period: any(named: 'period'),
              filters: any(named: 'filters'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
            )).thenThrow(_network);
        return FundTransparencyBloc(repository: repo);
      },
      act: (b) => b.add(const FundReportDownloaded()),
      expect: () => [
        predicate<FundTransparencyState>((s) => s.pdfDownloading),
        predicate<FundTransparencyState>(
            (s) => !s.pdfDownloading && s.pdfError),
      ],
    );

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'ignores a request while downloading',
      build: () => FundTransparencyBloc(repository: repo),
      seed: () => const FundTransparencyState(pdfDownloading: true),
      act: (b) => b.add(const FundReportDownloaded()),
      expect: () => <FundTransparencyState>[],
    );

    blocTest<FundTransparencyBloc, FundTransparencyState>(
      'clears the saved path',
      build: () => FundTransparencyBloc(repository: repo),
      seed: () => const FundTransparencyState(pdfSavedPath: '/a.pdf'),
      act: (b) => b.add(const FundPdfSavedPathCleared()),
      expect: () => [
        predicate<FundTransparencyState>((s) => s.pdfSavedPath == null),
      ],
    );
  });
}
