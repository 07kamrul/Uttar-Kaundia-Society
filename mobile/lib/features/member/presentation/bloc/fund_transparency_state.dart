part of 'fund_transparency_bloc.dart';

enum FundStatus { loading, loaded, failure }

class FundTransparencyState extends Equatable {
  const FundTransparencyState({
    this.status = FundStatus.loading,
    this.summary,
    this.error = false,
    this.period = FinancePeriod.month,
    this.ledgerDateFrom,
    this.ledgerDateTo,
    this.typeFilter,
    this.search,
    this.categoryId = '',
    this.minAmount = '',
    this.maxAmount = '',
    this.reference = '',
    this.approvedByName = '',
    this.customFrom,
    this.customTo,
    this.ledger,
    this.ledgerLoading = false,
    this.ledgerError = false,
    this.page = 1,
    this.pageSize = 25,
    this.pdfDownloading = false,
    this.pdfError = false,
    this.pdfSavedPath,
  });

  final FundStatus status;
  final FinanceSummary? summary;
  final bool error;
  final FinancePeriod period;
  final String? ledgerDateFrom;
  final String? ledgerDateTo;
  final FinanceType? typeFilter;
  final String? search;
  final String categoryId;

  /// Amount bounds as typed (Bangla digits allowed).
  final String minAmount;
  final String maxAmount;
  final String reference;
  final String approvedByName;

  /// The range behind [FinancePeriod.custom]; the ledger dates may differ.
  final String? customFrom;
  final String? customTo;
  final FinanceLedgerPage? ledger;
  final bool ledgerLoading;
  final bool ledgerError;
  final int page;
  final int pageSize;
  final bool pdfDownloading;
  final bool pdfError;
  final String? pdfSavedPath;

  int get totalPages {
    final total = ledger?.total ?? 0;
    return total == 0 ? 1 : (total + pageSize - 1) ~/ pageSize;
  }

  bool get isEmptyState =>
      status == FundStatus.loaded &&
      summary != null &&
      summary!.transactionCount == 0 &&
      period == FinancePeriod.all &&
      !hasFilters;

  num? get minAmountValue => _amount(minAmount);
  num? get maxAmountValue => _amount(maxAmount);

  static num? _amount(String text) {
    final value = num.tryParse(toAsciiDigits(text).replaceAll(',', '').trim());
    return value == null || value <= 0 ? null : value;
  }

  /// True when the dates were changed away from those of the period.
  bool get hasDateFilter =>
      (ledgerDateFrom ?? '') != (summary?.periodDateFrom ?? '') ||
      (ledgerDateTo ?? '') != (summary?.periodDateTo ?? '');

  bool get hasFilters =>
      typeFilter != null ||
      hasDateFilter ||
      minAmountValue != null ||
      maxAmountValue != null ||
      [search ?? '', categoryId, reference, approvedByName].any((t) => t.trim().isNotEmpty);

  FinanceLedgerFilters get ledgerFilters => FinanceLedgerFilters(
        type: typeFilter,
        dateFrom: ledgerDateFrom,
        dateTo: ledgerDateTo,
        search: (search ?? '').trim().isEmpty ? null : search!.trim(),
        categoryId: categoryId,
        minAmount: minAmountValue,
        maxAmount: maxAmountValue,
        reference: reference.trim(),
        approvedByName: approvedByName.trim(),
        limit: pageSize,
        offset: (page - 1) * pageSize,
      );

  FundTransparencyState copyWith({
    FundStatus? status,
    FinanceSummary? summary,
    bool clearError = false,
    bool? error,
    FinancePeriod? period,
    String? ledgerDateFrom,
    String? ledgerDateTo,
    FinanceType? typeFilter,
    bool clearTypeFilter = false,
    String? search,
    bool clearSearch = false,
    String? categoryId,
    String? minAmount,
    String? maxAmount,
    String? reference,
    String? approvedByName,
    String? customFrom,
    String? customTo,
    FinanceLedgerPage? ledger,
    bool? ledgerLoading,
    bool clearLedgerError = false,
    bool? ledgerError,
    int? page,
    int? pageSize,
    bool? pdfDownloading,
    bool clearPdfError = false,
    bool? pdfError,
    String? pdfSavedPath,
    bool clearPdfSavedPath = false,
  }) {
    return FundTransparencyState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      error: clearError ? false : (error ?? this.error),
      period: period ?? this.period,
      ledgerDateFrom: ledgerDateFrom ?? this.ledgerDateFrom,
      ledgerDateTo: ledgerDateTo ?? this.ledgerDateTo,
      typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
      search: clearSearch ? null : (search ?? this.search),
      categoryId: categoryId ?? this.categoryId,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      reference: reference ?? this.reference,
      approvedByName: approvedByName ?? this.approvedByName,
      customFrom: customFrom ?? this.customFrom,
      customTo: customTo ?? this.customTo,
      ledger: ledger ?? this.ledger,
      ledgerLoading: ledgerLoading ?? this.ledgerLoading,
      ledgerError: clearLedgerError ? false : (ledgerError ?? this.ledgerError),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      pdfDownloading: pdfDownloading ?? this.pdfDownloading,
      pdfError: clearPdfError ? false : (pdfError ?? this.pdfError),
      pdfSavedPath:
          clearPdfSavedPath ? null : (pdfSavedPath ?? this.pdfSavedPath),
    );
  }

  @override
  List<Object?> get props => [
        status,
        summary,
        error,
        period,
        ledgerDateFrom,
        ledgerDateTo,
        typeFilter,
        search,
        categoryId,
        minAmount,
        maxAmount,
        reference,
        approvedByName,
        customFrom,
        customTo,
        ledger,
        ledgerLoading,
        ledgerError,
        page,
        pageSize,
        pdfDownloading,
        pdfError,
        pdfSavedPath,
      ];
}
