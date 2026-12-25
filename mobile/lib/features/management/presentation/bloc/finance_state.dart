part of 'finance_bloc.dart';

// ----- Finance management -----

class FinanceState extends Equatable {
  const FinanceState({
    this.overview,
    this.overviewFailed = false,
    this.topDues,
    this.incomeSources = const [],
    this.categories = const [],
    this.ledger,
    this.loading = true,
    this.error,
    this.statusFilter,
    this.typeFilter,
    this.categoryFilter,
    this.dateFrom = '',
    this.dateTo = '',
    this.search = '',
    this.page = 1,
    this.busy = false,
    this.actionError,
    this.expandedId,
    this.unlinkedPayments = const [],
    this.unlinkedLoading = false,
    this.noticeDone = false,
    this.unfinishedId,
  });

  final FinanceOverview? overview;
  final bool overviewFailed;

  /// Null when they could not be read or are not the viewer's to see.
  final List<ArrearItem>? topDues;
  final List<IncomeSource> incomeSources;
  final List<FinanceCategory> categories;
  final FinanceLedgerPage? ledger;
  final bool loading;
  final Object? error;

  /// null = all statuses.
  final FinanceStatus? statusFilter;
  final FinanceType? typeFilter;
  final int? categoryFilter;
  final String dateFrom;
  final String dateTo;
  final String search;
  final int page;
  final bool busy;
  final Object? actionError;
  final int? expandedId;
  final List<UnlinkedPayment> unlinkedPayments;
  final bool unlinkedLoading;
  final bool noticeDone;

  /// The transaction a failed save left behind: saving again must update it,
  /// not enter the money twice.
  final int? unfinishedId;

  static const pageSize = 25;

  FinanceState copyWith({
    FinanceOverview? Function()? overview,
    bool? overviewFailed,
    List<ArrearItem>? topDues,
    List<IncomeSource>? incomeSources,
    List<FinanceCategory>? categories,
    FinanceLedgerPage? Function()? ledger,
    bool? loading,
    Object? Function()? error,
    FinanceStatus? Function()? statusFilter,
    FinanceType? Function()? typeFilter,
    int? Function()? categoryFilter,
    String? dateFrom,
    String? dateTo,
    String? search,
    int? page,
    bool? busy,
    Object? Function()? actionError,
    int? Function()? expandedId,
    List<UnlinkedPayment>? unlinkedPayments,
    bool? unlinkedLoading,
    bool? noticeDone,
    int? Function()? unfinishedId,
  }) =>
      FinanceState(
        overview: overview == null ? this.overview : overview(),
        overviewFailed: overviewFailed ?? this.overviewFailed,
        topDues: topDues ?? this.topDues,
        incomeSources: incomeSources ?? this.incomeSources,
        categories: categories ?? this.categories,
        ledger: ledger == null ? this.ledger : ledger(),
        loading: loading ?? this.loading,
        error: error == null ? this.error : error(),
        statusFilter: statusFilter == null ? this.statusFilter : statusFilter(),
        typeFilter: typeFilter == null ? this.typeFilter : typeFilter(),
        categoryFilter: categoryFilter == null ? this.categoryFilter : categoryFilter(),
        dateFrom: dateFrom ?? this.dateFrom,
        dateTo: dateTo ?? this.dateTo,
        search: search ?? this.search,
        page: page ?? this.page,
        busy: busy ?? this.busy,
        actionError: actionError == null ? this.actionError : actionError(),
        expandedId: expandedId == null ? this.expandedId : expandedId(),
        unlinkedPayments: unlinkedPayments ?? this.unlinkedPayments,
        unlinkedLoading: unlinkedLoading ?? this.unlinkedLoading,
        noticeDone: noticeDone ?? this.noticeDone,
        unfinishedId: unfinishedId == null ? this.unfinishedId : unfinishedId(),
      );

  @override
  List<Object?> get props => [
        overview,
        overviewFailed,
        topDues,
        incomeSources,
        categories,
        ledger,
        loading,
        error,
        statusFilter,
        typeFilter,
        categoryFilter,
        dateFrom,
        dateTo,
        search,
        page,
        busy,
        actionError,
        expandedId,
        unlinkedPayments,
        unlinkedLoading,
        noticeDone,
        unfinishedId,
      ];
}
