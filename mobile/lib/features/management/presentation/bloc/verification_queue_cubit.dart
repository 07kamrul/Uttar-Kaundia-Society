import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/verifications_repository.dart';
import '../../domain/bulk_entities.dart';
import '../../domain/cost_share_verification_entities.dart';
import '../../domain/verification_row.dart';

part 'verification_queue_state.dart';

const _conflict = 409;

/// Answer to a decision that was not sent because another one is running.
const _notSent = ApiException(type: ApiExceptionType.unknown);

/// The payment verification page (Angular payment-verifications): one list
/// for installments, cost shares and other fees, decided one by one or in bulk.
class VerificationQueueCubit extends Cubit<VerificationQueueState> {
  VerificationQueueCubit({required VerificationsRepository repository})
      : _repository = repository,
        super(const VerificationQueueState());

  final VerificationsRepository _repository;

  /// Number of the newest list request; older answers are dropped.
  int _request = 0;

  Future<void> start() => Future.wait([load(), loadCounts()]);

  /// Pull to refresh and retry.
  Future<void> reload() => Future.wait([load(), loadCounts()]);

  Future<void> load() async {
    final request = ++_request;
    _emit(state.copyWith(loading: true, loadError: () => null));
    try {
      final rows = await _repository.list(state.kind, state.status);
      if (request == _request) _emit(state.copyWith(rows: rows, loading: false));
    } catch (e) {
      if (request == _request) _emit(state.copyWith(loading: false, loadError: () => e));
    }
  }

  /// Only decorates the tabs, so a failure is no error.
  Future<void> loadCounts() async {
    try {
      final counts = await _repository.counts();
      _emit(state.copyWith(counts: () => counts));
    } catch (_) {
      _emit(state.copyWith(counts: () => null));
    }
  }

  Future<void> setKind(VerificationKind kind) => _open(kind, state.status);

  Future<void> setStatus(SubmissionStatus status) => _open(state.kind, status);

  Future<void> _open(VerificationKind kind, SubmissionStatus status) async {
    if (kind == state.kind && status == state.status) return;
    _emit(state.copyWith(kind: kind, status: status, rows: const [], loading: true, loadError: () => null));
    await load();
  }

  void setSearch(String term) => _emit(state.copyWith(search: term));

  void setMethod(VerificationMethod? method) => _emit(state.copyWith(method: () => method));

  void clearFilters() => _emit(state.copyWith(search: '', method: () => null));

  void toggle(VerificationRow row) {
    if (!row.isPending) return;
    final ticked = state.selection.containsKey(row.key);
    _select(ticked ? _without([row.key]) : {...state.selection, row.key: row});
  }

  /// Ticks every visible payment, or unticks them when all are ticked.
  void toggleAll() {
    final visible = {for (final r in state._selectable) r.key: r};
    _select(state.allSelected ? _without(visible.keys) : {...state.selection, ...visible});
  }

  void clearSelection() => _select(const {});

  /// Null when done, otherwise the error to show. After a failure list and
  /// counts are read again: somebody else may have reviewed the payment.
  Future<Object?> approve(VerificationRow row) => _decide(row, () => _repository.approve(row));

  Future<Object?> reject(VerificationRow row, String reason) =>
      _decide(row, () => _repository.reject(row, reason));

  Future<Object?> _decide(VerificationRow row, Future<void> Function() send) async {
    if (state.isDeciding) return _notSent;
    _emit(state.copyWith(busyKey: () => row.key));
    try {
      await send();
      _dropRunningLoad();
      _emit(state.copyWith(busyKey: () => null, loading: false, rows: _rowsWithout({row.key}), selection: _without([row.key])));
      unawaited(loadCounts());
      return null;
    } catch (e) {
      _emit(state.copyWith(busyKey: () => null));
      unawaited(reload());
      return e;
    }
  }

  Future<void> bulkApprove() async {
    final chosen = state.selection.values.toList();
    if (chosen.isEmpty || state.isDeciding) return;
    _emit(state.copyWith(bulkBusy: true, bulkNotice: () => null));
    try {
      final result = await _repository.bulkApprove(chosen);
      final approved = {for (final a in result.approved) a.rowKey};
      _dropRunningLoad();
      _emit(state.copyWith(
        bulkBusy: false,
        loading: false,
        rows: _rowsWithout(approved),
        selection: _without(approved),
        bulkNotice: () => BulkFinished(result),
      ));
      unawaited(loadCounts());
    } catch (e) {
      _bulkRefused(e);
    }
  }

  /// A list asked for before a decision would show the decided payment again.
  void _dropRunningLoad() => _request++;

  void _bulkRefused(Object error) {
    if (error is! ApiException || error.statusCode != _conflict) {
      return _emit(state.copyWith(bulkBusy: false, bulkNotice: () => BulkFailed(error)));
    }
    _emit(state.copyWith(bulkBusy: false, selection: const {}, bulkNotice: () => const BulkListChanged()));
    unawaited(reload());
  }

  void _select(Map<String, VerificationRow> selection) =>
      _emit(state.copyWith(selection: selection, bulkNotice: () => null));

  Map<String, VerificationRow> _without(Iterable<String> keys) {
    final dropped = keys.toSet();
    return {
      for (final MapEntry(:key, :value) in state.selection.entries)
        if (!dropped.contains(key)) key: value,
    };
  }

  List<VerificationRow> _rowsWithout(Set<String> keys) => [
        for (final r in state.rows)
          if (!keys.contains(r.key)) r,
      ];

  /// The page may be left while a request runs.
  void _emit(VerificationQueueState next) {
    if (!isClosed) emit(next);
  }
}
