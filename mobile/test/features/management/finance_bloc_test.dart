import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/domain/finance_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/finance_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockAdminRepo extends Mock implements AdminRepository {}

class _MockFinanceRepo extends Mock implements FinanceRepository {}

FinanceTransaction _txn(int id) => FinanceTransaction(
      id: id,
      txnDate: '2026-01-01',
      type: FinanceType.income,
      amount: 100,
      description: 'd',
      status: FinanceStatus.draft,
      createdAt: 'c',
    );

FinanceLedgerPage _ledger({int total = 1, int count = 1}) => FinanceLedgerPage(
      items: [for (var i = 1; i <= count; i++) _txn(i)],
      total: total,
      totals: const FinanceTotals(income: 100, expense: 0, net: 100),
    );

const _overview = FinanceOverview(
  pendingCount: 1,
  monthIncome: 100,
  monthExpense: 0,
  monthNet: 100,
  balance: 100,
  recent: [],
);

const _category = FinanceCategory(
    id: 1, type: FinanceType.income, label: 'চাঁদা', isActive: true);

const _input = FinanceTransactionInput(
  txnDate: '2026-01-01',
  type: FinanceType.income,
  categoryId: 1,
  amount: 100,
  description: 'd',
);

const _payment = UnlinkedPayment(
  sourceType: PaymentSourceType.installment,
  sourceId: 3,
  amount: 50,
  paidOn: '2026-01-02',
  detail: 'x',
);

const _failures = <String, ApiException>{
  'network': ApiException(type: ApiExceptionType.network),
  'validation': ApiException(
      type: ApiExceptionType.validation, fieldErrors: {'amount': 'bad'}),
  'business':
      ApiException(type: ApiExceptionType.business, businessMessage: 'x'),
  'server': ApiException(type: ApiExceptionType.server, statusCode: 500),
};

void main() {
  late _MockAdminRepo admin;
  late _MockFinanceRepo finance;

  setUpAll(() {
    registerFallbackValue(_input);
    registerFallbackValue(FinancePeriod.month);
  });

  void stubLedger() {
    when(() => finance.adminTransactions(
          status: any(named: 'status'),
          type: any(named: 'type'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          search: any(named: 'search'),
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        )).thenAnswer((_) async => _ledger());
  }

  setUp(() {
    admin = _MockAdminRepo();
    finance = _MockFinanceRepo();
    stubLedger();
    when(() => finance.overview()).thenAnswer((_) async => _overview);
    when(() => finance.categories()).thenAnswer((_) async => [_category]);
  });

  FinanceBloc build() =>
      FinanceBloc(adminRepository: admin, financeRepository: finance);

  Future<(bool, FinanceBloc)> run(
      FinanceEvent Function(Completer<bool> c) make) async {
    final bloc = build();
    final completer = Completer<bool>();
    bloc.add(make(completer));
    return (await completer.future, bloc);
  }

  void verifyLedger({
    FinanceStatus? status,
    FinanceType? type,
    String dateFrom = '',
    String dateTo = '',
    String search = '',
    int offset = 0,
    int times = 1,
  }) =>
      verify(() => finance.adminTransactions(
            status: status,
            type: type,
            dateFrom: dateFrom,
            dateTo: dateTo,
            search: search,
            limit: FinanceState.pageSize,
            offset: offset,
          )).called(times);

  test('initial state is loading, page 1, no filters', () {
    final bloc = build();
    expect(bloc.state.loading, isTrue);
    expect(bloc.state.page, 1);
    expect(bloc.state.ledger, isNull);
    expect(bloc.state.busy, isFalse);
    expect(bloc.totalPages, 1);
    bloc.close();
  });

  group('loading', () {
    blocTest<FinanceBloc, FinanceState>(
      'init loads categories, ledger and overview',
      build: build,
      act: (b) => b.add(const FinanceInitRequested()),
      verify: (b) {
        expect(b.state.categories, [_category]);
        expect(b.state.overview, same(_overview));
        expect(b.state.ledger?.total, 1);
        expect(b.state.loading, isFalse);
      },
    );

    blocTest<FinanceBloc, FinanceState>(
      'categories failure falls back to an empty list',
      build: () {
        when(() => finance.categories()).thenThrow(_failures['network']!);
        return build();
      },
      act: (b) => b.add(const FinanceCategoriesLoadRequested()),
      verify: (b) => expect(b.state.categories, isEmpty),
    );

    blocTest<FinanceBloc, FinanceState>(
      'overview success and failure',
      build: build,
      act: (b) async {
        b.add(const FinanceOverviewLoadRequested());
        await Future<void>.delayed(Duration.zero);
        expect(b.state.overview, same(_overview));
        when(() => finance.overview()).thenThrow(_failures['server']!);
        b.add(const FinanceOverviewLoadRequested());
      },
      verify: (b) => expect(b.state.overview, isNull),
    );

    for (final entry in _failures.entries) {
      blocTest<FinanceBloc, FinanceState>(
        'refresh failure (${entry.key}) exposes error',
        build: () {
          when(() => finance.adminTransactions(
                status: any(named: 'status'),
                type: any(named: 'type'),
                dateFrom: any(named: 'dateFrom'),
                dateTo: any(named: 'dateTo'),
                search: any(named: 'search'),
                limit: any(named: 'limit'),
                offset: any(named: 'offset'),
              )).thenThrow(entry.value);
          return build();
        },
        act: (b) => b.add(const FinanceRefreshRequested()),
        verify: (b) {
          expect(b.state.loading, isFalse);
          expect(b.state.error, same(entry.value));
        },
      );
    }
  });

  group('filters and paging', () {
    blocTest<FinanceBloc, FinanceState>(
      'filters changed applies status/type/search and reloads page 1',
      build: build,
      act: (b) => b.add(const FinanceFiltersChanged(
          statusFilter: FinanceStatus.approved,
          typeFilter: FinanceType.expense,
          search: 'abc')),
      verify: (b) {
        expect(b.state.statusFilter, FinanceStatus.approved);
        expect(b.state.typeFilter, FinanceType.expense);
        expect(b.state.search, 'abc');
        verifyLedger(
            status: FinanceStatus.approved,
            type: FinanceType.expense,
            search: 'abc');
      },
    );

    blocTest<FinanceBloc, FinanceState>(
      'filters changed without search keeps the existing search',
      build: build,
      act: (b) async {
        b.add(const FinanceFiltersChanged(search: 'abc'));
        await Future<void>.delayed(Duration.zero);
        b.add(const FinanceFiltersChanged(statusFilter: FinanceStatus.draft));
      },
      verify: (b) => expect(b.state.search, 'abc'),
    );

    blocTest<FinanceBloc, FinanceState>(
      'date range updates the state without loading',
      build: build,
      act: (b) {
        b.add(const FinanceDateRangeChanged(from: '2026-01-01'));
        b.add(const FinanceDateRangeChanged(to: '2026-02-01'));
      },
      verify: (b) {
        expect(b.state.dateFrom, '2026-01-01');
        expect(b.state.dateTo, '2026-02-01');
        expect(b.state.page, 1);
        verifyNever(() => finance.adminTransactions(
              status: any(named: 'status'),
              type: any(named: 'type'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
              search: any(named: 'search'),
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            ));
      },
    );

    blocTest<FinanceBloc, FinanceState>(
      'reset clears every filter and reloads',
      build: build,
      act: (b) async {
        b.add(const FinanceFiltersChanged(
            statusFilter: FinanceStatus.draft, search: 'x'));
        b.add(const FinanceDateRangeChanged(from: 'a', to: 'b'));
        await Future<void>.delayed(Duration.zero);
        b.add(const FinanceFiltersReset());
      },
      verify: (b) {
        expect(b.state.statusFilter, isNull);
        expect(b.state.typeFilter, isNull);
        expect(b.state.dateFrom, '');
        expect(b.state.dateTo, '');
        expect(b.state.search, '');
        expect(b.state.page, 1);
      },
    );

    blocTest<FinanceBloc, FinanceState>(
      'page change moves within bounds and sets the offset',
      build: () {
        when(() => finance.adminTransactions(
              status: any(named: 'status'),
              type: any(named: 'type'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
              search: any(named: 'search'),
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            )).thenAnswer((_) async => _ledger(total: 60));
        return build();
      },
      act: (b) async {
        b.add(const FinanceRefreshRequested());
        await Future<void>.delayed(Duration.zero);
        b.add(const FinancePageChanged(delta: 1));
        await Future<void>.delayed(Duration.zero);
        // 60 rows / 25 per page = 3 pages; 3 + 1 is out of range.
        b.add(const FinancePageChanged(delta: 1));
        await Future<void>.delayed(Duration.zero);
        b.add(const FinancePageChanged(delta: 1));
        await Future<void>.delayed(Duration.zero);
        b.add(const FinancePageChanged(delta: 1));
      },
      wait: const Duration(milliseconds: 10),
      verify: (b) {
        expect(b.totalPages, 3);
        expect(b.state.page, 3);
        verifyLedger(offset: 50);
      },
    );

    blocTest<FinanceBloc, FinanceState>(
      'page change below page 1 is ignored',
      build: build,
      act: (b) => b.add(const FinancePageChanged(delta: -1)),
      verify: (b) {
        expect(b.state.page, 1);
        verifyNever(() => finance.adminTransactions(
              status: any(named: 'status'),
              type: any(named: 'type'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
              search: any(named: 'search'),
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            ));
      },
    );

    blocTest<FinanceBloc, FinanceState>(
      'row toggle expands and collapses',
      build: build,
      act: (b) async {
        b.add(const FinanceRowToggled(id: 4));
        await Future<void>.delayed(Duration.zero);
        expect(b.state.expandedId, 4);
        b.add(const FinanceRowToggled(id: 5));
        await Future<void>.delayed(Duration.zero);
        expect(b.state.expandedId, 5);
        b.add(const FinanceRowToggled(id: 5));
      },
      verify: (b) => expect(b.state.expandedId, isNull),
    );
  });

  test('an emptied last page falls back to the last one that has rows', () async {
    void answer(int offset, FinanceLedgerPage page) => when(() => finance.adminTransactions(
          status: any(named: 'status'),
          type: any(named: 'type'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          search: any(named: 'search'),
          limit: any(named: 'limit'),
          offset: offset,
        )).thenAnswer((_) async => page);
    const size = FinanceState.pageSize;
    answer(0, _ledger(total: size + 1, count: size));
    answer(size, _ledger(total: size + 1));
    final bloc = build()..add(const FinanceRefreshRequested());
    await pumpEventQueue();
    bloc.add(const FinancePageChanged(delta: 1));
    await pumpEventQueue();
    expect(bloc.state.page, 2);

    answer(size, _ledger(total: size, count: 0));
    answer(0, _ledger(total: size, count: size));
    bloc.add(const FinanceRefreshRequested());
    await pumpEventQueue();
    expect(bloc.state.page, 1);
    expect(bloc.state.ledger!.items, hasLength(size));
    expect(bloc.state.loading, isFalse);
  });

  group('FinanceTransactionSaved', () {
    test('the list is read again when an edit was saved but its file was not', () async {
      when(() => finance.updateTransaction(any(), any())).thenAnswer((_) async => _txn(7));
      when(() => finance.uploadAttachment(any(), any())).thenThrow(_failures['network']!);
      final (ok, bloc) = await run((c) => FinanceTransactionSaved(
          input: _input, editingId: 7, attachmentPath: '/tmp/a.png', completer: c));
      expect(ok, isFalse);
      expect(bloc.state.actionError, _failures['network']);
      verifyLedger();
    });

    test('creates without attachment, refreshes and completes true', () async {
      when(() => finance.createTransaction(any()))
          .thenAnswer((_) async => _txn(9));
      final (ok, bloc) = await run(
          (c) => FinanceTransactionSaved(input: _input, completer: c));
      expect(ok, isTrue);
      verify(() => finance.createTransaction(_input)).called(1);
      verifyNever(() => finance.uploadAttachment(any(), any()));
      verifyLedger();
      verify(() => finance.overview()).called(1);
      expect(bloc.state.busy, isFalse);
      await bloc.close();
    });

    test('updates when editingId is set and uploads the attachment', () async {
      when(() => finance.updateTransaction(any(), any()))
          .thenAnswer((_) async => _txn(7));
      when(() => finance.uploadAttachment(any(), any()))
          .thenAnswer((_) async => _txn(7));
      final (ok, bloc) = await run((c) => FinanceTransactionSaved(
          input: _input,
          editingId: 7,
          attachmentPath: '/tmp/a.png',
          completer: c));
      expect(ok, isTrue);
      verify(() => finance.updateTransaction(7, _input)).called(1);
      verify(() => finance.uploadAttachment(7, '/tmp/a.png')).called(1);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets actionError and completes false',
          () async {
        when(() => finance.createTransaction(any())).thenThrow(entry.value);
        final (ok, bloc) = await run(
            (c) => FinanceTransactionSaved(input: _input, completer: c));
        expect(ok, isFalse);
        expect(bloc.state.actionError, same(entry.value));
        expect(bloc.state.busy, isFalse);
        await bloc.close();
      });
    }

    test('attachment upload failure reports failure', () async {
      when(() => finance.createTransaction(any()))
          .thenAnswer((_) async => _txn(9));
      when(() => finance.uploadAttachment(any(), any()))
          .thenThrow(_failures['network']!);
      final (ok, bloc) = await run((c) => FinanceTransactionSaved(
          input: _input, attachmentPath: '/tmp/a.png', completer: c));
      expect(ok, isFalse);
      expect(bloc.state.actionError, same(_failures['network']));
      await bloc.close();
    });

    test('works without a completer', () async {
      when(() => finance.createTransaction(any()))
          .thenAnswer((_) async => _txn(9));
      final bloc = build()..add(const FinanceTransactionSaved(input: _input));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      verify(() => finance.createTransaction(_input)).called(1);
      await bloc.close();
    });
  });

  group('workflow actions', () {
    final actions = <String,
        (
      FinanceEvent Function(Completer<bool>),
      void Function(),
      void Function()
    )>{
      'submit': (
        (c) => FinanceDraftSubmitted(txn: _txn(2), completer: c),
        () => when(() => finance.submitTransaction(2))
            .thenAnswer((_) async => _txn(2)),
        () => verify(() => finance.submitTransaction(2)).called(1),
      ),
      'approve': (
        (c) => FinanceApproved(txn: _txn(2), completer: c),
        () => when(() => finance.approveTransaction(2))
            .thenAnswer((_) async => _txn(2)),
        () => verify(() => finance.approveTransaction(2)).called(1),
      ),
      'reject': (
        (c) => FinanceRejected(txn: _txn(2), reason: 'r', completer: c),
        () => when(() => finance.rejectTransaction(2, 'r'))
            .thenAnswer((_) async => _txn(2)),
        () => verify(() => finance.rejectTransaction(2, 'r')).called(1),
      ),
      'reverse': (
        (c) => FinanceReversed(txn: _txn(2), reason: 'r', completer: c),
        () => when(() => finance.reverseTransaction(2, 'r'))
            .thenAnswer((_) async => _txn(2)),
        () => verify(() => finance.reverseTransaction(2, 'r')).called(1),
      ),
      'delete': (
        (c) => FinanceDeleted(txn: _txn(2), reason: 'r', completer: c),
        () => when(() => finance.deleteTransaction(2, 'r'))
            .thenAnswer((_) async {}),
        () => verify(() => finance.deleteTransaction(2, 'r')).called(1),
      ),
    };
    final failStubs = <String, void Function(Object)>{
      'submit': (e) =>
          when(() => finance.submitTransaction(any())).thenThrow(e),
      'approve': (e) =>
          when(() => finance.approveTransaction(any())).thenThrow(e),
      'reject': (e) =>
          when(() => finance.rejectTransaction(any(), any())).thenThrow(e),
      'reverse': (e) =>
          when(() => finance.reverseTransaction(any(), any())).thenThrow(e),
      'delete': (e) =>
          when(() => finance.deleteTransaction(any(), any())).thenThrow(e),
    };

    for (final name in actions.keys) {
      final (make, stub, check) = actions[name]!;
      test('$name succeeds, refreshes ledger and overview', () async {
        stub();
        final (ok, bloc) = await run(make);
        expect(ok, isTrue);
        check();
        verifyLedger();
        verify(() => finance.overview()).called(1);
        expect(bloc.state.busy, isFalse);
        await bloc.close();
      });

      for (final entry in _failures.entries) {
        test('$name failure (${entry.key}) sets actionError, completes false',
            () async {
          failStubs[name]!(entry.value);
          final (ok, bloc) = await run(make);
          expect(ok, isFalse);
          expect(bloc.state.actionError, same(entry.value));
          expect(bloc.state.busy, isFalse);
          await bloc.close();
        });
      }
    }

    test('action works without a completer', () async {
      when(() => finance.approveTransaction(2))
          .thenAnswer((_) async => _txn(2));
      final bloc = build()..add(FinanceApproved(txn: _txn(2)));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      verify(() => finance.approveTransaction(2)).called(1);
      await bloc.close();
    });
  });

  group('FinanceUnlinkedPaymentsRequested', () {
    blocTest<FinanceBloc, FinanceState>(
      'loads payments with the source filter',
      build: () {
        when(() => finance.unlinkedPayments(
              sourceType: any(named: 'sourceType'),
              search: any(named: 'search'),
            )).thenAnswer((_) async => [_payment]);
        return build();
      },
      act: (b) => b.add(const FinanceUnlinkedPaymentsRequested(
          sourceType: PaymentSourceType.installment, search: 's')),
      verify: (b) {
        expect(b.state.unlinkedPayments, [_payment]);
        expect(b.state.unlinkedLoading, isFalse);
        verify(() => finance.unlinkedPayments(
            sourceType: PaymentSourceType.installment, search: 's')).called(1);
      },
    );

    blocTest<FinanceBloc, FinanceState>(
      'failure yields an empty list',
      build: () {
        when(() => finance.unlinkedPayments(
              sourceType: any(named: 'sourceType'),
              search: any(named: 'search'),
            )).thenThrow(_failures['server']!);
        return build();
      },
      act: (b) => b.add(const FinanceUnlinkedPaymentsRequested()),
      verify: (b) {
        expect(b.state.unlinkedPayments, isEmpty);
        expect(b.state.unlinkedLoading, isFalse);
      },
    );
  });

  group('FinanceCategoryAdded', () {
    ConfigListItem item() => const ConfigListItem(
        id: '12',
        category: 'c',
        value: 'v',
        label: 'নতুন',
        sortOrder: 1,
        isActive: true);

    test('blank label returns null without a request', () async {
      final bloc = build();
      final completer = Completer<FinanceCategory?>();
      bloc.add(FinanceCategoryAdded(label: '  ', completer: completer));
      expect(await completer.future, isNull);
      verifyNever(() => admin.createConfigListItem(
          category: any(named: 'category'),
          value: any(named: 'value'),
          label: any(named: 'label')));
      await bloc.close();
    });

    test('income filter (default) adds to the income list', () async {
      when(() => admin.createConfigListItem(
            category: any(named: 'category'),
            value: any(named: 'value'),
            label: any(named: 'label'),
          )).thenAnswer((_) async => item());
      final bloc = build();
      final completer = Completer<FinanceCategory?>();
      bloc.add(FinanceCategoryAdded(label: ' নতুন ', completer: completer));
      final category = await completer.future;
      expect(category?.id, 12);
      expect(category?.type, FinanceType.income);
      expect(bloc.state.categories, [category]);
      verify(() => admin.createConfigListItem(
          category: 'finance_income_category',
          value: 'নতুন',
          label: 'নতুন')).called(1);
      await bloc.close();
    });

    test('expense filter adds to the expense list', () async {
      when(() => admin.createConfigListItem(
            category: any(named: 'category'),
            value: any(named: 'value'),
            label: any(named: 'label'),
          )).thenAnswer((_) async => item());
      final bloc = build()
        ..add(const FinanceFiltersChanged(typeFilter: FinanceType.expense));
      await Future<void>.delayed(Duration.zero);
      final completer = Completer<FinanceCategory?>();
      bloc.add(FinanceCategoryAdded(label: 'x', completer: completer));
      final category = await completer.future;
      expect(category?.type, FinanceType.expense);
      verify(() => admin.createConfigListItem(
          category: 'finance_expense_category',
          value: 'x',
          label: 'x')).called(1);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets actionError and returns null',
          () async {
        when(() => admin.createConfigListItem(
              category: any(named: 'category'),
              value: any(named: 'value'),
              label: any(named: 'label'),
            )).thenThrow(entry.value);
        final bloc = build();
        final completer = Completer<FinanceCategory?>();
        bloc.add(FinanceCategoryAdded(label: 'x', completer: completer));
        expect(await completer.future, isNull);
        expect(bloc.state.actionError, same(entry.value));
        await bloc.close();
      });
    }
  });

  group('FinanceReportNoticePublished', () {
    test('publishes and flags noticeDone', () async {
      when(() => finance.publishReportNotice(any())).thenAnswer((_) async {});
      final (ok, bloc) = await run((c) => FinanceReportNoticePublished(
          period: FinancePeriod.year, completer: c));
      expect(ok, isTrue);
      expect(bloc.state.noticeDone, isTrue);
      expect(bloc.state.busy, isFalse);
      verify(() => finance.publishReportNotice(FinancePeriod.year)).called(1);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets actionError and completes false',
          () async {
        when(() => finance.publishReportNotice(any())).thenThrow(entry.value);
        final (ok, bloc) =
            await run((c) => FinanceReportNoticePublished(completer: c));
        expect(ok, isFalse);
        expect(bloc.state.noticeDone, isFalse);
        expect(bloc.state.actionError, same(entry.value));
        await bloc.close();
      });
    }
  });
}
