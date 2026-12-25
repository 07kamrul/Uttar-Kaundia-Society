import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/domain/finance_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/bloc_actions.dart';
import 'package:kaundia_app/features/management/presentation/bloc/finance_bloc.dart';
import 'package:mocktail/mocktail.dart';

import 'finance_fixtures.dart';

const _offline = ApiException(type: ApiExceptionType.network);
const _input = FinanceTransactionInput(
    txnDate: '2026-10-01', type: FinanceType.expense, categoryId: 5, amount: 10, description: 'd');

FinanceLedgerPage _page(List<int> ids) => FinanceLedgerPage(
    items: [for (final id in ids) txn(id)],
    total: ids.length,
    totals: const FinanceTotals(income: 0, expense: 0, net: 0));

void main() {
  late MockAdminRepo admin;
  late MockFinanceRepo finance;

  setUpAll(() => registerFallbackValue(_input));

  When<Future<FinanceLedgerPage>> whenListed() => when(() => finance.adminTransactions(
        status: any(named: 'status'),
        type: any(named: 'type'),
        categoryId: any(named: 'categoryId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        search: any(named: 'search'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ));

  setUp(() {
    admin = MockAdminRepo();
    finance = MockFinanceRepo();
    whenListed().thenAnswer((_) async => _page([1]));
    when(finance.overview).thenAnswer((_) async => overviewFixture);
    when(finance.categories).thenAnswer((_) async => financeCategories);
    when(finance.incomeSources).thenAnswer((_) async => []);
    when(finance.topDues).thenAnswer((_) async => []);
  });

  FinanceBloc build({bool canSeeDues = false}) {
    final bloc = FinanceBloc(adminRepository: admin, financeRepository: finance, canSeeDues: canSeeDues);
    addTearDown(bloc.close);
    return bloc;
  }

  test('second approval is sent and the ledger read again', () async {
    when(() => finance.secondaryApproveTransaction(1)).thenAnswer((_) async => txn(1));
    final bloc = build();
    expect(await dispatchForBool(bloc, (c) => FinanceSecondApproved(txn: txn(1, awaitingSecond), completer: c)), isTrue);
    verify(() => finance.secondaryApproveTransaction(1)).called(1);
    verify(finance.overview).called(1);
  });

  test('a second action while one runs is not sent', () async {
    final running = Completer<FinanceTransaction>();
    when(() => finance.approveTransaction(any())).thenAnswer((_) => running.future);
    final bloc = build();
    final first = dispatchForBool(bloc, (c) => FinanceApproved(txn: txn(1), completer: c));
    await pumpEventQueue();
    expect(await dispatchForBool(bloc, (c) => FinanceApproved(txn: txn(1), completer: c)), isFalse);
    running.complete(txn(1));
    expect(await first, isTrue);
    verify(() => finance.approveTransaction(1)).called(1);
  });

  test('when only the receipt failed, saving again finishes the same transaction', () async {
    when(() => finance.createTransaction(any())).thenAnswer((_) async => txn(9));
    when(() => finance.updateTransaction(any(), any())).thenAnswer((_) async => txn(9));
    when(() => finance.uploadAttachment(any(), any())).thenAnswer((_) async => throw _offline);
    final bloc = build();
    Future<bool> save([int? id]) => dispatchForBool(bloc,
        (c) => FinanceTransactionSaved(input: _input, editingId: id, attachmentPath: '/tmp/a.pdf', completer: c));
    expect(await save(), isFalse);
    expect(bloc.state.unfinishedId, 9);

    when(() => finance.uploadAttachment(any(), any())).thenAnswer((_) async => txn(9));
    expect(await save(bloc.state.unfinishedId), isTrue);
    expect(bloc.state.unfinishedId, isNull);
    verify(() => finance.createTransaction(any())).called(1);
    verify(() => finance.updateTransaction(9, any())).called(1);
  });

  test('the answer to an older filter is dropped', () async {
    final slow = Completer<FinanceLedgerPage>();
    whenListed().thenAnswer((_) => slow.future);
    final bloc = build()..add(const FinanceRefreshRequested());
    await pumpEventQueue();
    whenListed().thenAnswer((_) async => _page([2]));
    bloc.add(const FinanceFiltersChanged(statusFilter: FinanceStatus.draft, categoryFilter: 5));
    await pumpEventQueue();
    slow.complete(_page([1]));
    await pumpEventQueue();
    expect(bloc.state.ledger!.items.single.id, 2);
    expect(bloc.state.categoryFilter, 5);
    verify(() => finance.adminTransactions(
        status: FinanceStatus.draft,
        categoryId: 5,
        dateFrom: '',
        dateTo: '',
        search: '',
        limit: FinanceState.pageSize,
        offset: 0)).called(1);
  });

  test('a failed overview is told apart from one still loading', () async {
    when(finance.overview).thenAnswer((_) async => throw _offline);
    final bloc = build();
    expect(bloc.state.overviewFailed, isFalse);
    bloc.add(const FinanceOverviewLoadRequested());
    await pumpEventQueue();
    expect(bloc.state.overviewFailed, isTrue);
    when(finance.overview).thenAnswer((_) async => overviewFixture);
    bloc.add(const FinanceOverviewLoadRequested());
    await pumpEventQueue();
    expect(bloc.state.overviewFailed, isFalse);
  });

  test('dues are only asked for with the permission, and stay hidden on failure', () async {
    build().add(const FinanceInitRequested());
    await pumpEventQueue();
    verifyNever(finance.topDues);

    when(finance.topDues).thenAnswer((_) async => throw _offline);
    final bloc = build(canSeeDues: true)..add(const FinanceInitRequested());
    await pumpEventQueue();
    verify(finance.topDues).called(1);
    expect(bloc.state.topDues, isNull);
  });

  test('a new category follows the form, not the ledger filter', () async {
    when(() => admin.createConfigListItem(
        category: any(named: 'category'),
        value: any(named: 'value'),
        label: any(named: 'label'))).thenAnswer((_) async => const ConfigListItem(
        id: '12', category: 'c', value: 'v', label: 'v', sortOrder: 1, isActive: true));
    final bloc = build();
    final done = Completer<FinanceCategory?>();
    bloc.add(FinanceCategoryAdded(label: 'v', type: FinanceType.expense, completer: done));
    expect((await done.future)!.type, FinanceType.expense);
    verify(() => admin.createConfigListItem(category: 'finance_expense_category', value: 'v', label: 'v')).called(1);
  });
}
