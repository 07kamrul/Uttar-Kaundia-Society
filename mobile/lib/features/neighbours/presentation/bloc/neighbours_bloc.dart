import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/neighbours_repository_impl.dart';
import '../../domain/neighbour_entities.dart';
import '../../domain/neighbours_failure.dart';
import '../../domain/neighbours_repository.dart';

part 'neighbours_event.dart';
part 'neighbours_state.dart';

class NeighboursBloc extends Bloc<NeighboursEvent, NeighboursState> {
  NeighboursBloc({GetNeighbours? getNeighbours})
      : _getNeighbours = getNeighbours ??
            GetNeighbours(NeighboursRepositoryImpl(apiClient: sl<ApiClient>())),
        super(const NeighboursState()) {
    on<NeighboursLoadRequested>(_onLoad);
    on<NeighboursDagTypeChanged>(_onDagTypeChanged);
  }

  final GetNeighbours _getNeighbours;

  /// Only the latest request may update state (rapid RS/CS toggling).
  int _ticket = 0;

  Future<void> _onLoad(
    NeighboursLoadRequested event,
    Emitter<NeighboursState> emit,
  ) async {
    final ticket = ++_ticket;
    emit(state.copyWith(status: NeighboursStatus.loading, clearFailure: true));
    try {
      final directory = await _getNeighbours(dagType: state.dagType);
      if (ticket != _ticket) return;
      emit(state.copyWith(
        status: directory.hasAnyOwner
            ? NeighboursStatus.loaded
            : NeighboursStatus.empty,
        directory: directory,
        dagType: directory.dagType,
        clearFailure: true,
      ));
    } on ApiException catch (e) {
      if (ticket != _ticket) return;
      emit(state.copyWith(
        status: NeighboursStatus.failure,
        failureKind: neighboursFailureKindOf(e),
      ));
    } on FormatException {
      if (ticket != _ticket) return;
      emit(state.copyWith(
        status: NeighboursStatus.failure,
        failureKind: NeighboursFailureKind.other,
      ));
    }
  }

  Future<void> _onDagTypeChanged(
    NeighboursDagTypeChanged event,
    Emitter<NeighboursState> emit,
  ) async {
    final settled = state.status == NeighboursStatus.loaded ||
        state.status == NeighboursStatus.empty;
    if (event.dagType == state.dagType && settled) return;
    emit(state.copyWith(dagType: event.dagType));
    await _onLoad(const NeighboursLoadRequested(), emit);
  }
}
