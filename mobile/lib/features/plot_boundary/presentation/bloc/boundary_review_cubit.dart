import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/boundary_review_repository.dart';
import '../../domain/boundary_review_entities.dart';
import '../../domain/geo.dart';

enum BoundaryReviewTab { queue, disputes }

/// What just succeeded; the page says it in words.
enum BoundaryReviewDone { approved, rejected, deleted, saved, disputeClosed }

/// How much of the surroundings is loaded around a shape.
const _referencePadding = 1.0;

class BoundaryReviewState extends Equatable {
  const BoundaryReviewState({
    this.tab = BoundaryReviewTab.queue,
    this.status = BoundaryQueueStatus.pending,
    this.disputeStatus = DisputeStatus.open,
    this.search = '',
    this.boundaries = const [],
    this.disputes = const [],
    this.pendingCount = 0,
    this.loading = true,
    this.loadError,
    this.selected,
    this.reference = const [],
    this.done,
  });

  final BoundaryReviewTab tab;
  final BoundaryQueueStatus status;
  final DisputeStatus disputeStatus;
  final String search;
  final List<AdminBoundary> boundaries;
  final List<BoundaryDispute> disputes;
  final int pendingCount;
  final bool loading;
  final Object? loadError;
  final AdminBoundary? selected;

  /// RS plots around [selected].
  final List<List<LatLng>> reference;
  final BoundaryReviewDone? done;

  /// The server accepts a search text but ignores it, so rows are matched here.
  List<AdminBoundary> get visible => [
        for (final b in boundaries)
          if (b.matches(search)) b,
      ];

  BoundaryReviewState copyWith({
    BoundaryReviewTab? tab,
    BoundaryQueueStatus? status,
    DisputeStatus? disputeStatus,
    String? search,
    List<AdminBoundary>? boundaries,
    List<BoundaryDispute>? disputes,
    int? pendingCount,
    bool? loading,
    Object? loadError,
    bool clearLoadError = false,
    AdminBoundary? selected,
    bool clearSelected = false,
    List<List<LatLng>>? reference,
    BoundaryReviewDone? done,
    bool clearDone = false,
  }) =>
      BoundaryReviewState(
        tab: tab ?? this.tab,
        status: status ?? this.status,
        disputeStatus: disputeStatus ?? this.disputeStatus,
        search: search ?? this.search,
        boundaries: boundaries ?? this.boundaries,
        disputes: disputes ?? this.disputes,
        pendingCount: pendingCount ?? this.pendingCount,
        loading: loading ?? this.loading,
        loadError: clearLoadError ? null : loadError ?? this.loadError,
        selected: clearSelected ? null : selected ?? this.selected,
        reference: clearSelected ? const [] : reference ?? this.reference,
        done: clearDone ? null : done ?? this.done,
      );

  @override
  List<Object?> get props => [
        tab,
        status,
        disputeStatus,
        search,
        boundaries,
        disputes,
        pendingCount,
        loading,
        loadError,
        selected,
        reference,
        done,
      ];
}

/// Review queue and disputes of plot boundaries (Angular plot-boundaries).
class BoundaryReviewCubit extends Cubit<BoundaryReviewState> {
  BoundaryReviewCubit({required BoundaryReviewRepository repository})
      : _repository = repository,
        super(const BoundaryReviewState());

  final BoundaryReviewRepository _repository;

  /// Counts list requests so a slow answer never replaces a newer one.
  int _request = 0;

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(state.copyWith(loading: true, clearLoadError: true));
    await Future.wait([_loadRows(), _loadPendingCount()]);
  }

  Future<void> _loadRows() async {
    final request = ++_request;
    bool isStale() => isClosed || request != _request;
    try {
      if (state.tab == BoundaryReviewTab.disputes) {
        final rows = await _repository.disputes(state.disputeStatus);
        if (isStale()) return;
        emit(state.copyWith(disputes: rows, loading: false, clearLoadError: true));
        return;
      }
      final rows = await _repository.list(state.status);
      if (isStale()) return;
      final selectedId = state.selected?.id;
      emit(state.copyWith(
        boundaries: rows,
        loading: false,
        clearLoadError: true,
        // A decision moves a boundary out of the list it was opened from.
        clearSelected: selectedId != null && !rows.any((b) => b.id == selectedId),
      ));
    } catch (e) {
      if (!isStale()) emit(state.copyWith(loading: false, loadError: e));
    }
  }

  Future<void> _loadPendingCount() async {
    try {
      final count = await _repository.pendingCount();
      if (!isClosed) emit(state.copyWith(pendingCount: count));
    } catch (_) {
      // Only a badge; the list reports its own failure.
    }
  }

  Future<void> showTab(BoundaryReviewTab tab) {
    emit(state.copyWith(tab: tab, clearSelected: true, clearDone: true));
    return load();
  }

  Future<void> showStatus(BoundaryQueueStatus status) {
    emit(state.copyWith(status: status, clearDone: true));
    return load();
  }

  Future<void> showDisputes(DisputeStatus status) {
    emit(state.copyWith(disputeStatus: status, clearDone: true));
    return load();
  }

  void searchFor(String text) => emit(state.copyWith(search: text));

  Future<void> select(AdminBoundary boundary) async {
    emit(state.copyWith(selected: boundary, reference: const [], clearDone: true));
    final around = boundary.hasShape ? SocietyBbox.around(boundary.points) : null;
    if (around == null) return;
    try {
      final plots = await _repository.rsPlots(around.padded(_referencePadding));
      if (isClosed || state.selected?.id != boundary.id) return;
      emit(state.copyWith(reference: plots));
    } catch (_) {
      // Background for comparison; the review works without it.
    }
  }

  void clearSelection() => emit(state.copyWith(clearSelected: true));

  Future<Object?> approve(AdminBoundary boundary, String note) => _change(
        () => _repository.approve(boundary.pendingVersionId!, note: note.isEmpty ? null : note),
        BoundaryReviewDone.approved,
      );

  Future<Object?> reject(AdminBoundary boundary, String note) =>
      _change(() => _repository.reject(boundary.pendingVersionId!, note), BoundaryReviewDone.rejected);

  Future<Object?> delete(AdminBoundary boundary, String reason) =>
      _change(() => _repository.delete(boundary.id, reason), BoundaryReviewDone.deleted);

  /// A shape was saved on the drawing page.
  Future<void> shapeSaved(AdminBoundary boundary) {
    emit(state.copyWith(selected: boundary, done: BoundaryReviewDone.saved));
    return load(silent: true);
  }

  Future<Object?> resolveDispute(BoundaryDispute dispute, String note, {required bool dismiss}) => _change(
        () async {
          await _repository.resolveDispute(dispute.id, note, dismiss: dismiss);
          return null;
        },
        BoundaryReviewDone.disputeClosed,
      );

  /// Runs [action] and refreshes the list. Returns the failure, null when it
  /// worked. After a conflict the list is refreshed too: it was out of date.
  Future<Object?> _change(Future<AdminBoundary?> Function() action, BoundaryReviewDone done) async {
    try {
      final updated = await action();
      if (isClosed) return null;
      emit(state.copyWith(selected: updated, done: done));
      await load(silent: true);
      return null;
    } catch (e) {
      if (!isClosed && e is ApiException && e.statusCode == 409) await load(silent: true);
      return e;
    }
  }
}
