import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/fee_payments_repository.dart';
import '../../data/fee_types_repository.dart';
import '../../domain/fee_payment_entities.dart';
import '../../domain/fee_type_entities.dart';

class FeesManagementState extends Equatable {
  const FeesManagementState({
    required this.filter,
    this.ledger,
    this.catalog = const [],
    this.loading = false,
    this.error,
  });

  /// The filter the rows belong to (or are being loaded for).
  final FeePaymentsFilter filter;

  /// Null until the answer for [filter] is there, so figures of another filter
  /// are never shown as if they were its own.
  final FeePaymentsLedger? ledger;

  /// Committee-made fee types, for their names; empty when not readable.
  final List<AdminFeeType> catalog;
  final bool loading;
  final Object? error;

  @override
  List<Object?> get props => [filter, ledger, catalog, loading, error];
}

/// The ledger of all recorded fee payments (Angular fees-management).
class FeesManagementCubit extends Cubit<FeesManagementState> {
  FeesManagementCubit({
    required FeePaymentsRepository payments,
    required FeeTypesRepository feeTypes,
    String initialFeeType = '',
  })  : _payments = payments,
        _feeTypes = feeTypes,
        super(FeesManagementState(filter: FeePaymentsFilter(feeType: initialFeeType), loading: true));

  final FeePaymentsRepository _payments;
  final FeeTypesRepository _feeTypes;

  /// Number of the newest ledger request; older answers are dropped.
  int _request = 0;

  Future<void> start() => Future.wait([_load(state.filter), _loadCatalog()]);

  Future<void> apply(FeePaymentsFilter filter) => _load(filter);

  Future<void> reload() => _load(state.filter);

  Future<void> _load(FeePaymentsFilter filter) async {
    final request = ++_request;
    final kept = filter == state.filter ? state.ledger : null;
    _emit(filter: filter, ledger: kept, loading: true);
    try {
      final ledger = await _payments.list(filter);
      if (request == _request) _emit(filter: filter, ledger: ledger);
    } catch (e) {
      if (request == _request) _emit(filter: filter, ledger: kept, error: e);
    }
  }

  /// Names only: reading the catalogue needs manage_fee_settings, which not
  /// everybody on this page has, so a failure is no error here.
  Future<void> _loadCatalog() async {
    try {
      final catalog = await _feeTypes.list();
      if (isClosed) return;
      emit(FeesManagementState(
        filter: state.filter,
        ledger: state.ledger,
        catalog: catalog,
        loading: state.loading,
        error: state.error,
      ));
    } catch (_) {
      // The names then come from the payments themselves.
    }
  }

  void _emit({
    required FeePaymentsFilter filter,
    required FeePaymentsLedger? ledger,
    bool loading = false,
    Object? error,
  }) {
    if (isClosed) return;
    emit(FeesManagementState(filter: filter, ledger: ledger, catalog: state.catalog, loading: loading, error: error));
  }
}
