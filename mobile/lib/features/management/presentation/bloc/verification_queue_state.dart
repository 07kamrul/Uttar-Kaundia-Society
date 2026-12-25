part of 'verification_queue_cubit.dart';

/// What came of the last bulk approve; the next change clears it.
sealed class BulkNotice extends Equatable {
  const BulkNotice();

  @override
  List<Object?> get props => const [];
}

/// The server answered per payment; some may have failed.
final class BulkFinished extends BulkNotice {
  const BulkFinished(this.result);

  final BulkApproveResult result;

  @override
  List<Object?> get props => [result];
}

/// Refused as a whole because the payments had changed; nothing was approved.
final class BulkListChanged extends BulkNotice {
  const BulkListChanged();
}

/// The request itself failed; the ticks are kept.
final class BulkFailed extends BulkNotice {
  const BulkFailed(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}

class VerificationQueueState extends Equatable {
  const VerificationQueueState({
    this.kind = VerificationKind.installment,
    this.status = SubmissionStatus.pending,
    this.rows = const [],
    this.loading = true,
    this.loadError,
    this.counts,
    this.search = '',
    this.method,
    this.selection = const {},
    this.busyKey,
    this.bulkBusy = false,
    this.bulkNotice,
  });

  final VerificationKind kind;
  final SubmissionStatus status;

  /// The queue of [kind] and [status] as the server sent it.
  final List<VerificationRow> rows;
  final bool loading;
  final Object? loadError;

  /// Pending payments per kind; null while unknown.
  final PendingVerificationCounts? counts;

  /// Filters over the loaded rows (the list endpoints have no search).
  final String search;
  final VerificationMethod? method;

  /// Ticked payments by [VerificationRow.key]; kept across kinds and filters.
  final Map<String, VerificationRow> selection;

  /// The payment whose approval or rejection is on its way.
  final String? busyKey;
  final bool bulkBusy;
  final BulkNotice? bulkNotice;

  List<VerificationRow> get visibleRows => [
        for (final r in rows)
          if (r.matches(search) && (method == null || r.isPaidBy(method!))) r,
      ];

  bool get hasFilters => search.trim().isNotEmpty || method != null;

  bool get isDeciding => busyKey != null || bulkBusy;

  Iterable<VerificationRow> get _selectable => visibleRows.where((r) => r.isPending);

  bool get allSelected => _selectable.isNotEmpty && _selectable.every((r) => selection.containsKey(r.key));

  String get selectedTotal => exactTotal(selection.values.map((r) => r.amount));

  VerificationQueueState copyWith({
    VerificationKind? kind,
    SubmissionStatus? status,
    List<VerificationRow>? rows,
    bool? loading,
    Object? Function()? loadError,
    PendingVerificationCounts? Function()? counts,
    String? search,
    VerificationMethod? Function()? method,
    Map<String, VerificationRow>? selection,
    String? Function()? busyKey,
    bool? bulkBusy,
    BulkNotice? Function()? bulkNotice,
  }) =>
      VerificationQueueState(
        kind: kind ?? this.kind,
        status: status ?? this.status,
        rows: rows ?? this.rows,
        loading: loading ?? this.loading,
        loadError: loadError == null ? this.loadError : loadError(),
        counts: counts == null ? this.counts : counts(),
        search: search ?? this.search,
        method: method == null ? this.method : method(),
        selection: selection ?? this.selection,
        busyKey: busyKey == null ? this.busyKey : busyKey(),
        bulkBusy: bulkBusy ?? this.bulkBusy,
        bulkNotice: bulkNotice == null ? this.bulkNotice : bulkNotice(),
      );

  @override
  List<Object?> get props => [
        kind,
        status,
        rows,
        loading,
        loadError,
        counts,
        search,
        method,
        selection,
        busyKey,
        bulkBusy,
        bulkNotice,
      ];
}
