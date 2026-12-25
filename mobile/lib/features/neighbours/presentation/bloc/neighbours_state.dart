part of 'neighbours_bloc.dart';

enum NeighboursStatus { loading, loaded, empty, failure }

class NeighboursState extends Equatable {
  const NeighboursState({
    this.status = NeighboursStatus.loading,
    this.directory,
    this.dagType,
    this.failureKind,
  });

  final NeighboursStatus status;
  final NeighbourDirectory? directory;

  /// Requested dag type; null until the server picks the member's default.
  final DagType? dagType;
  final NeighboursFailureKind? failureKind;

  NeighboursState copyWith({
    NeighboursStatus? status,
    NeighbourDirectory? directory,
    DagType? dagType,
    NeighboursFailureKind? failureKind,
    bool clearFailure = false,
  }) {
    return NeighboursState(
      status: status ?? this.status,
      directory: directory ?? this.directory,
      dagType: dagType ?? this.dagType,
      failureKind: clearFailure ? null : (failureKind ?? this.failureKind),
    );
  }

  @override
  List<Object?> get props =>
      [status, directory, dagType, failureKind];
}
