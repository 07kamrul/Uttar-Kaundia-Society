import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../governance/domain/membership_entities.dart' show ArrearItem;
import '../../../registers/domain/fund_controls_entities.dart' show IncomeSource;
import '../../data/admin_repository.dart';
import '../../domain/finance_entities.dart';

part 'finance_event.dart';
part 'finance_state.dart';

class FinanceBloc extends Bloc<FinanceEvent, FinanceState> {
  FinanceBloc({
    required AdminRepository adminRepository,
    required FinanceRepository financeRepository,
    bool canSeeDues = false,
  })  : _canSeeDues = canSeeDues,
        _admin = adminRepository,
        _finance = financeRepository,
        super(const FinanceState()) {
    on<FinanceInitRequested>(_onInit);
    on<FinanceCategoriesLoadRequested>((e, emit) => _loadCategories(emit));
    on<FinanceOverviewLoadRequested>((e, emit) => _loadOverview(emit));
    on<FinanceRefreshRequested>((e, emit) => _refresh(emit));
    on<FinanceFiltersChanged>(_onFiltersChanged);
    on<FinanceDateRangeChanged>(_onDateRangeChanged);
    on<FinanceFiltersReset>(_onFiltersReset);
    on<FinancePageChanged>(_onPageChanged);
    on<FinanceRowToggled>(_onRowToggled);
    on<FinanceTransactionSaved>((e, emit) async {
      final result = await _saveTransaction(
        emit,
        input: e.input,
        editingId: e.editingId,
        attachmentPath: e.attachmentPath,
      );
      e.completer?.complete(result);
    });
    on<FinanceDraftSubmitted>((e, emit) =>
        _action(() => _finance.submitTransaction(e.txn.id), emit, e.completer));
    on<FinanceApproved>((e, emit) =>
        _action(() => _finance.approveTransaction(e.txn.id), emit, e.completer));
    on<FinanceSecondApproved>((e, emit) => _action(
        () => _finance.secondaryApproveTransaction(e.txn.id), emit, e.completer));
    on<FinanceRejected>((e, emit) => _action(
        () => _finance.rejectTransaction(e.txn.id, e.reason), emit, e.completer));
    on<FinanceReversed>((e, emit) => _action(
        () => _finance.reverseTransaction(e.txn.id, e.reason), emit, e.completer));
    on<FinanceDeleted>((e, emit) => _action(
        () => _finance.deleteTransaction(e.txn.id, e.reason), emit, e.completer));
    on<FinanceUnlinkedPaymentsRequested>(_onUnlinkedPaymentsRequested);
    on<FinanceCategoryAdded>((e, emit) async {
      final result = await _addCategory(e.label, e.type, emit);
      e.completer?.complete(result);
    });
    on<FinanceReportNoticePublished>((e, emit) async {
      final result = await _publishReportNotice(emit, period: e.period);
      e.completer?.complete(result);
    });
  }

  final AdminRepository _admin;
  final FinanceRepository _finance;
  final bool _canSeeDues;
  int _ledgerRequest = 0;
  int _unlinkedRequest = 0;

  /// Loads categories, ledger and overview concurrently.
  Future<void> _onInit(
    FinanceInitRequested event,
    Emitter<FinanceState> emit,
  ) async {
    await Future.wait([
      _loadCategories(emit),
      _refresh(emit),
      _loadOverview(emit),
      _loadIncomeSources(emit),
      if (_canSeeDues) _loadTopDues(emit),
    ]);
  }

  /// Without them the form simply offers no income source.
  Future<void> _loadIncomeSources(Emitter<FinanceState> emit) async {
    try {
      final sources = await _finance.incomeSources();
      emit(state.copyWith(incomeSources: sources));
    } catch (_) {
      return;
    }
  }

  /// An extra on this page: when it fails the card stays hidden, as on the web.
  Future<void> _loadTopDues(Emitter<FinanceState> emit) async {
    try {
      final dues = await _finance.topDues();
      emit(state.copyWith(topDues: dues));
    } catch (_) {
      return;
    }
  }

  Future<void> _loadCategories(Emitter<FinanceState> emit) async {
    try {
      final categories = await _finance.categories();
      emit(state.copyWith(categories: categories));
    } catch (_) {
      emit(state.copyWith(categories: const []));
    }
  }

  Future<void> _loadOverview(Emitter<FinanceState> emit) async {
    try {
      final overview = await _finance.overview();
      emit(state.copyWith(overview: () => overview, overviewFailed: false));
    } catch (_) {
      emit(state.copyWith(overview: () => null, overviewFailed: true));
    }
  }

  Future<void> _refresh(Emitter<FinanceState> emit) async {
    final request = ++_ledgerRequest;
    emit(state.copyWith(loading: true, error: () => null));
    try {
      final ledger = await _finance.adminTransactions(
        status: state.statusFilter,
        type: state.typeFilter,
        categoryId: state.categoryFilter,
        dateFrom: state.dateFrom,
        dateTo: state.dateTo,
        search: state.search,
        limit: FinanceState.pageSize,
        offset: (state.page - 1) * FinanceState.pageSize,
      );
      if (request != _ledgerRequest) return;
      // The last row of the last page is gone: show the page before it.
      final lastPage = (ledger.total / FinanceState.pageSize).ceil();
      if (ledger.items.isEmpty && lastPage > 0 && state.page > lastPage) {
        emit(state.copyWith(page: lastPage));
        return await _refresh(emit);
      }
      emit(state.copyWith(ledger: () => ledger, loading: false));
    } catch (e) {
      if (request != _ledgerRequest) return;
      emit(state.copyWith(loading: false, error: () => e));
    }
  }

  Future<void> _onFiltersChanged(
    FinanceFiltersChanged event,
    Emitter<FinanceState> emit,
  ) async {
    emit(state.copyWith(
      statusFilter: () => event.statusFilter,
      typeFilter: () => event.typeFilter,
      categoryFilter: () => event.categoryFilter,
      search: event.search ?? state.search,
      page: 1,
    ));
    await _refresh(emit);
  }

  void _onDateRangeChanged(
    FinanceDateRangeChanged event,
    Emitter<FinanceState> emit,
  ) {
    emit(state.copyWith(
        dateFrom: event.from ?? state.dateFrom,
        dateTo: event.to ?? state.dateTo,
        page: 1));
  }

  Future<void> _onFiltersReset(
    FinanceFiltersReset event,
    Emitter<FinanceState> emit,
  ) async {
    emit(state.copyWith(
      statusFilter: () => null,
      typeFilter: () => null,
      categoryFilter: () => null,
      dateFrom: '',
      dateTo: '',
      search: '',
      page: 1,
    ));
    await _refresh(emit);
  }

  int get totalPages {
    final total = state.ledger?.total ?? 0;
    return total == 0 ? 1 : (total / FinanceState.pageSize).ceil();
  }

  Future<void> _onPageChanged(
    FinancePageChanged event,
    Emitter<FinanceState> emit,
  ) async {
    final next = state.page + event.delta;
    if (next < 1 || next > totalPages) return;
    emit(state.copyWith(page: next));
    await _refresh(emit);
  }

  void _onRowToggled(FinanceRowToggled event, Emitter<FinanceState> emit) =>
      emit(state.copyWith(
          expandedId: () => state.expandedId == event.id ? null : event.id));

  /// Creates (editingId == null) or updates a transaction, then uploads an
  /// optional attachment. When only the upload failed, [FinanceState.unfinishedId]
  /// names the saved transaction.
  Future<bool> _saveTransaction(
    Emitter<FinanceState> emit, {
    required FinanceTransactionInput input,
    int? editingId,
    String? attachmentPath,
  }) async {
    if (state.busy) return false;
    emit(state.copyWith(
        busy: true, actionError: () => null, unfinishedId: () => editingId));
    var isSaved = false;
    try {
      final txn = editingId == null
          ? await _finance.createTransaction(input)
          : await _finance.updateTransaction(editingId, input);
      isSaved = true;
      emit(state.copyWith(unfinishedId: () => txn.id));
      if (attachmentPath != null) {
        await _finance.uploadAttachment(txn.id, attachmentPath);
      }
      emit(state.copyWith(busy: false, unfinishedId: () => null));
      await _reload(emit);
      return true;
    } catch (e) {
      emit(state.copyWith(busy: false, actionError: () => e));
      if (isSaved) await _reload(emit);
      return false;
    }
  }

  Future<void> _reload(Emitter<FinanceState> emit) async {
    await _refresh(emit);
    await _loadOverview(emit);
  }

  Future<void> _action(
    Future<Object?> Function() run,
    Emitter<FinanceState> emit,
    Completer<bool>? completer,
  ) async {
    if (state.busy) return completer?.complete(false);
    emit(state.copyWith(busy: true, actionError: () => null));
    try {
      await run();
      emit(state.copyWith(busy: false));
      await _reload(emit);
      completer?.complete(true);
    } catch (e) {
      emit(state.copyWith(busy: false, actionError: () => e));
      completer?.complete(false);
    }
  }

  Future<void> _onUnlinkedPaymentsRequested(
    FinanceUnlinkedPaymentsRequested event,
    Emitter<FinanceState> emit,
  ) async {
    final request = ++_unlinkedRequest;
    emit(state.copyWith(unlinkedLoading: true));
    try {
      final payments = await _finance.unlinkedPayments(
          sourceType: event.sourceType, search: event.search);
      if (request != _unlinkedRequest) return;
      emit(state.copyWith(unlinkedPayments: payments, unlinkedLoading: false));
    } catch (_) {
      if (request != _unlinkedRequest) return;
      emit(state.copyWith(unlinkedPayments: const [], unlinkedLoading: false));
    }
  }

  /// Adds a finance_*_category config item and returns the new category.
  Future<FinanceCategory?> _addCategory(
    String label,
    FinanceType? type,
    Emitter<FinanceState> emit,
  ) async {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return null;
    final listKey = (type ?? state.typeFilter) == FinanceType.expense
        ? 'finance_expense_category'
        : 'finance_income_category';
    try {
      final item = await _admin.createConfigListItem(
          category: listKey, value: trimmed, label: trimmed);
      final category = FinanceCategory(
        id: int.tryParse(item.id) ?? 0,
        type: listKey == 'finance_expense_category'
            ? FinanceType.expense
            : FinanceType.income,
        label: item.label,
        isActive: true,
      );
      emit(state.copyWith(categories: [...state.categories, category]));
      return category;
    } catch (e) {
      emit(state.copyWith(actionError: () => e));
      return null;
    }
  }

  Future<bool> _publishReportNotice(
    Emitter<FinanceState> emit, {
    FinancePeriod period = FinancePeriod.month,
  }) async {
    if (state.busy) return false;
    emit(
        state.copyWith(busy: true, actionError: () => null, noticeDone: false));
    try {
      await _finance.publishReportNotice(period);
      emit(state.copyWith(busy: false, noticeDone: true));
      return true;
    } catch (e) {
      emit(state.copyWith(busy: false, actionError: () => e));
      return false;
    }
  }
}
