import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/fee_types_repository.dart';
import '../../domain/fee_type_draft.dart';

class FeeCalculatorState extends Equatable {
  const FeeCalculatorState({this.isBusy = false, this.total, this.error});

  final bool isBusy;
  final num? total;
  final Object? error;

  @override
  List<Object?> get props => [isBusy, total, error];
}

/// The server works the fee out, so the quote is what a member is charged.
class FeeCalculatorCubit extends Cubit<FeeCalculatorState> {
  FeeCalculatorCubit(this._repository) : super(const FeeCalculatorState());

  final FeeTypesRepository _repository;
  int _request = 0;

  /// Drops the answer, also one still under way.
  void clear() {
    _request++;
    emit(const FeeCalculatorState());
  }

  Future<void> calculate(String key, FeeCalculationInput input) async {
    if (state.isBusy) return;
    final request = ++_request;
    emit(const FeeCalculatorState(isBusy: true));
    FeeCalculatorState next;
    try {
      next = FeeCalculatorState(total: await _repository.calculate(key, input));
    } catch (e) {
      next = FeeCalculatorState(error: e);
    }
    if (request == _request && !isClosed) emit(next);
  }
}
