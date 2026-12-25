import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/validation/bd_input.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../data/finance_repository.dart';
import '../../domain/finance_entities.dart';
import '../../domain/payment_entities.dart';

part 'fund_transparency_event.dart';
part 'fund_transparency_state.dart';

class FundTransparencyBloc
    extends Bloc<FundTransparencyEvent, FundTransparencyState> {
  FundTransparencyBloc({FinanceRepository? repository})
      : _repository =
            repository ?? FinanceRepository(apiClient: sl<ApiClient>()),
        super(const FundTransparencyState()) {
    on<FundStarted>(
        (e, emit) => _applyPeriod(emit, e.period, from: e.dateFrom, to: e.dateTo));
    on<FundPeriodChanged>(
        (e, emit) => _applyPeriod(emit, e.period, from: e.dateFrom, to: e.dateTo));
    on<FundReloaded>((_, emit) => _applyPeriod(emit, state.period,
        from: state.customFrom, to: state.customTo));
    on<FundLedgerFiltersChanged>(_onFiltersChanged);
    on<FundLedgerFiltersCleared>(_onFiltersCleared);
    on<FundLedgerPageChanged>(_onPageChanged);
    on<FundLedgerPageSizeChanged>((e, emit) async {
      emit(state.copyWith(pageSize: e.pageSize, page: 1));
      await _loadLedger(emit);
    });
    on<FundReportDownloaded>(_onReportDownloaded);
    on<FundPdfSavedPathCleared>(
      (_, emit) => emit(state.copyWith(clearPdfSavedPath: true)),
    );
  }

  final FinanceRepository _repository;

  /// Monotonic ledger request id: only the latest request may write state, so
  /// a slow stale response cannot overwrite newer filters/page results.
  int _ledgerRequestSeq = 0;
  int _summaryRequestSeq = 0;
  int _filterChangeSeq = 0;

  /// Loads the summary, then chains the ledger with the summary's date bounds
  /// (mirrors Angular loadLedgerWithPeriodDates).
  /// An incomplete or reversed custom range is ignored.
  Future<void> _applyPeriod(
    Emitter<FundTransparencyState> emit,
    FinancePeriod period, {
    String? from,
    String? to,
  }) async {
    final isCustom = period == FinancePeriod.custom;
    if (isCustom &&
        ((from ?? '').isEmpty || (to ?? '').isEmpty || from!.compareTo(to!) > 0)) {
      return;
    }
    final requestId = ++_summaryRequestSeq;
    emit(state.copyWith(
      status: FundStatus.loading,
      clearError: true,
      period: period,
      customFrom: isCustom ? from : null,
      customTo: isCustom ? to : null,
    ));
    try {
      final summary = await _repository.getSummary(
        period,
        dateFrom: isCustom ? from : null,
        dateTo: isCustom ? to : null,
      );
      if (requestId != _summaryRequestSeq) return;
      emit(state.copyWith(
        status: FundStatus.loaded,
        summary: summary,
        clearError: true,
        // '' = no bound: the all-time summary has no dates, and keeping the
        // earlier period's would hide most of the ledger.
        ledgerDateFrom: summary.periodDateFrom ?? '',
        ledgerDateTo: summary.periodDateTo ?? '',
        page: 1,
      ));
      await _loadLedger(emit);
    } catch (_) {
      if (requestId != _summaryRequestSeq) return;
      emit(state.copyWith(status: FundStatus.failure, error: true));
    }
  }

  Future<void> _onFiltersChanged(
    FundLedgerFiltersChanged e,
    Emitter<FundTransparencyState> emit,
  ) async {
    final changeId = ++_filterChangeSeq;
    emit(state.copyWith(
      typeFilter: e.type,
      clearTypeFilter: e.type == null,
      search: e.search,
      clearSearch: e.search == null,
      categoryId: e.categoryId,
      minAmount: e.minAmount,
      maxAmount: e.maxAmount,
      reference: e.reference,
      approvedByName: e.approvedByName,
      ledgerDateFrom: e.dateFrom,
      ledgerDateTo: e.dateTo,
      page: 1,
    ));
    if (e.wait > Duration.zero) {
      await Future<void>.delayed(e.wait);
      if (changeId != _filterChangeSeq) return;
    }
    await _loadLedger(emit);
  }

  Future<void> _onFiltersCleared(
    FundLedgerFiltersCleared e,
    Emitter<FundTransparencyState> emit,
  ) =>
      _onFiltersChanged(
        FundLedgerFiltersChanged(
          dateFrom: state.summary?.periodDateFrom ?? '',
          dateTo: state.summary?.periodDateTo ?? '',
        ),
        emit,
      );

  Future<void> _onPageChanged(
    FundLedgerPageChanged e,
    Emitter<FundTransparencyState> emit,
  ) async {
    final next = state.page + e.delta;
    if (next < 1 || next > state.totalPages) return;
    emit(state.copyWith(page: next));
    await _loadLedger(emit);
  }

  Future<void> _loadLedger(Emitter<FundTransparencyState> emit) async {
    final requestId = ++_ledgerRequestSeq;
    emit(state.copyWith(ledgerLoading: true, clearLedgerError: true));
    try {
      final ledger = await _repository.getTransactions(state.ledgerFilters);
      if (requestId != _ledgerRequestSeq) return;
      emit(state.copyWith(
          ledger: ledger, ledgerLoading: false, clearLedgerError: true));
    } catch (_) {
      if (requestId != _ledgerRequestSeq) return;
      emit(state.copyWith(ledgerLoading: false, ledgerError: true));
    }
  }

  Future<void> _onReportDownloaded(
    FundReportDownloaded e,
    Emitter<FundTransparencyState> emit,
  ) async {
    if (state.pdfDownloading) return;
    emit(state.copyWith(
        pdfDownloading: true, clearPdfError: true, clearPdfSavedPath: true));
    try {
      final bytes = await _repository.downloadReport(
        period: state.period,
        filters: state.ledgerFilters,
        dateFrom: state.period == FinancePeriod.custom
            ? state.summary?.periodDateFrom ?? state.ledgerDateFrom
            : null,
        dateTo: state.period == FinancePeriod.custom
            ? state.summary?.periodDateTo ?? state.ledgerDateTo
            : null,
      );
      final file = await saveDownload(bytes, 'fund-transparency-report.pdf');
      emit(state.copyWith(pdfDownloading: false, pdfSavedPath: file.path));
    } catch (_) {
      // Includes file-system failures from saveDownload: always release the
      // pdfDownloading guard so the next tap can retry.
      emit(state.copyWith(pdfDownloading: false, pdfError: true));
    }
  }
}
