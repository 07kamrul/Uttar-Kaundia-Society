part of 'neighbours_bloc.dart';

sealed class NeighboursEvent extends Equatable {
  const NeighboursEvent();
  @override
  List<Object?> get props => const [];
}

/// Initial load and retry; uses the currently selected dag type.
final class NeighboursLoadRequested extends NeighboursEvent {
  const NeighboursLoadRequested();
}

final class NeighboursDagTypeChanged extends NeighboursEvent {
  const NeighboursDagTypeChanged(this.dagType);
  final DagType dagType;
  @override
  List<Object?> get props => [dagType];
}
