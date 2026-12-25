part of 'notices_bloc.dart';

sealed class NoticesState extends Equatable {
  const NoticesState();
  @override
  List<Object?> get props => const [];
}

class NoticesInitial extends NoticesState {
  const NoticesInitial();
}

class NoticesLoading extends NoticesState {
  const NoticesLoading();
}

class NoticesLoaded extends NoticesState {
  const NoticesLoaded({required this.notices, this.categories = const {}, this.events});
  final List<Notice> notices;

  /// Category label by id; empty when unavailable.
  final Map<String, String> categories;

  /// Null until read, and when they cannot be read.
  final List<EventItem>? events;
  @override
  List<Object?> get props => [notices, categories, events];
}

class NoticesFailure extends NoticesState {
  const NoticesFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}
