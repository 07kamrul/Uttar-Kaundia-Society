part of 'events_bloc.dart';

sealed class EventsState extends Equatable {
  const EventsState();
  @override
  List<Object?> get props => const [];
}

class EventsInitial extends EventsState {
  const EventsInitial();
}

class EventsLoading extends EventsState {
  const EventsLoading();
}

class EventsLoaded extends EventsState {
  const EventsLoaded({required this.events, required this.now, this.categories = const {}});
  final List<EventItem> events;
  final DateTime now;

  /// Category label by id; empty when unavailable.
  final Map<String, String> categories;

  /// The endpoint returns upcoming rows first; a single pass over the response
  /// keeps both sections in the server's order (mirrors Angular component).
  List<EventItem> get upcoming => events.where((row) => row.isUpcoming(now)).toList();
  List<EventItem> get past => events.where((row) => !row.isUpcoming(now)).toList();

  @override
  List<Object?> get props => [events, now, categories];
}

class EventsFailure extends EventsState {
  const EventsFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}
