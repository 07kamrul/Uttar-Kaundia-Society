import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/fee_types_repository.dart';
import '../../domain/fee_type_entities.dart';

class FeeHistoryState extends Equatable {
  const FeeHistoryState({this.rates, this.error});

  /// Null while loading and after a failure.
  final List<FeeRate>? rates;
  final Object? error;

  @override
  List<Object?> get props => [rates, error];
}

/// The rates one fee has had.
class FeeHistoryCubit extends Cubit<FeeHistoryState> {
  FeeHistoryCubit(this._repository, this._fee) : super(const FeeHistoryState());

  final FeeTypesRepository _repository;
  final AdminFeeType _fee;

  Future<void> load() async {
    emit(const FeeHistoryState());
    FeeHistoryState next;
    try {
      next = FeeHistoryState(rates: await _repository.versions(_fee));
    } catch (e) {
      next = FeeHistoryState(error: e);
    }
    if (!isClosed) emit(next);
  }
}
