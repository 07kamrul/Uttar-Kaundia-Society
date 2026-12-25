part of 'fund_transparency_bloc.dart';

sealed class FundTransparencyEvent extends Equatable {
  const FundTransparencyEvent();

  @override
  List<Object?> get props => const [];
}

/// Initial load of the dashboard for a period.
final class FundStarted extends FundTransparencyEvent {
  const FundStarted(this.period, {this.dateFrom, this.dateTo});

  final FinancePeriod period;
  final String? dateFrom;
  final String? dateTo;

  @override
  List<Object?> get props => [period, dateFrom, dateTo];
}

final class FundPeriodChanged extends FundTransparencyEvent {
  const FundPeriodChanged(this.period, {this.dateFrom, this.dateTo});

  final FinancePeriod period;
  final String? dateFrom;
  final String? dateTo;

  @override
  List<Object?> get props => [period, dateFrom, dateTo];
}

/// Loads the shown period again (pull to refresh, retry).
final class FundReloaded extends FundTransparencyEvent {
  const FundReloaded();
}

/// Replaces the ledger filters. Dates are special: null keeps the current
/// bound, an empty string removes it.
final class FundLedgerFiltersChanged extends FundTransparencyEvent {
  const FundLedgerFiltersChanged({
    this.type,
    this.search,
    this.categoryId = '',
    this.minAmount = '',
    this.maxAmount = '',
    this.reference = '',
    this.approvedByName = '',
    this.dateFrom,
    this.dateTo,
    this.wait = Duration.zero,
  });

  final FinanceType? type;
  final String? search;
  final String categoryId;
  final String minAmount;
  final String maxAmount;
  final String reference;
  final String approvedByName;
  final String? dateFrom;
  final String? dateTo;

  /// Pause before loading, so typing does not send a request per letter.
  final Duration wait;

  @override
  List<Object?> get props => [
        type, search, categoryId, minAmount, maxAmount, reference,
        approvedByName, dateFrom, dateTo, wait,
      ];
}

/// Removes every filter and goes back to the dates of the period.
final class FundLedgerFiltersCleared extends FundTransparencyEvent {
  const FundLedgerFiltersCleared();
}

final class FundLedgerPageSizeChanged extends FundTransparencyEvent {
  const FundLedgerPageSizeChanged(this.pageSize);

  final int pageSize;

  @override
  List<Object?> get props => [pageSize];
}

final class FundLedgerPageChanged extends FundTransparencyEvent {
  const FundLedgerPageChanged(this.delta);

  final int delta;

  @override
  List<Object?> get props => [delta];
}

final class FundReportDownloaded extends FundTransparencyEvent {
  const FundReportDownloaded();
}

final class FundPdfSavedPathCleared extends FundTransparencyEvent {
  const FundPdfSavedPathCleared();
}
