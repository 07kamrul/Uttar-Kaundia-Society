import '../../../../core/network/api_exception.dart';
import '../../../governance/presentation/list_form_cubit.dart';

/// Data an admin decides about row by row: what was read, and the decision
/// being saved.
abstract class RowDecisionCubit<D> extends ListFormCubit<D> {
  Object? _row;
  Future<void>? _reading;

  /// The row the last decision was about; its error belongs there.
  Object? get row => _row;

  /// Nothing can be decided while something is being saved or read.
  bool get isLocked => state.busy || state.loading;

  bool isSaving(Object rowId) => state.busy && _row == rowId;

  Object? errorOf(Object rowId) => _row == rowId ? state.actionError : null;

  /// One read at a time, and none during a decision (which reads again
  /// itself): older rows can then never replace newer ones.
  @override
  Future<void> load() async {
    if (state.busy) return;
    await (_reading ??= super.load().whenComplete(() => _reading = null));
  }

  /// Saves one decision about [rowId], then reads the data again. Also when
  /// somebody else was faster: that row is out of date.
  Future<bool> decide(Object rowId, Future<void> Function() action) async {
    if (state.busy || _reading != null) return false;
    _row = rowId;
    final ok = await run(action, reload: false);
    if (!isClosed && (ok || _changedByOthers(state.actionError))) await load();
    return ok;
  }

  /// [decide] for a dialog that shows the failure itself: returns the error
  /// (null when saved) and leaves none behind on the row.
  Future<Object?> decideInDialog(Object rowId, Future<void> Function() action) async {
    if (state.busy || _reading != null) return const RowDecisionRefused();
    if (await decide(rowId, action)) return null;
    final error = state.actionError ?? const RowDecisionRefused();
    if (!isClosed) emit(state.copyWith(clearActionError: true));
    return error;
  }

  static bool _changedByOthers(Object? e) => e is ApiException && (e.statusCode == 409 || e.statusCode == 404);
}

/// Not sent, because another decision or a read was still running.
class RowDecisionRefused implements Exception {
  const RowDecisionRefused();
}
