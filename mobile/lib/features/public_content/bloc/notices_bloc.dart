import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../data/content_repository.dart';
import '../domain/content_entities.dart';

part 'notices_event.dart';
part 'notices_state.dart';

class NoticesBloc extends Bloc<NoticesEvent, NoticesState> {
  /// [withEvents] also reads the events for the "upcoming" list beside the notices.
  NoticesBloc({ContentRepository? repository, this.withEvents = false})
      : _repo = repository ?? ContentRepository(apiClient: sl<ApiClient>()),
        super(const NoticesInitial()) {
    on<NoticesRequested>(_onRequested);
  }

  final ContentRepository _repo;
  final bool withEvents;

  Future<void> _onRequested(NoticesRequested e, Emitter<NoticesState> emit) async {
    emit(const NoticesLoading());
    try {
      final notices = await _repo.listNotices();
      emit(NoticesLoaded(notices: notices));
      // The notices are readable straight away; chips and events follow.
      final (labels, events) = await (_repo.categoryLabels('notice_category'), _events()).wait;
      emit(NoticesLoaded(notices: notices, categories: labels, events: events));
    } on ApiException catch (err) {
      emit(NoticesFailure(error: err));
    }
  }

  /// Supplementary: null hides the list when it cannot be read.
  Future<List<EventItem>?> _events() async {
    if (!withEvents) return null;
    try {
      return await _repo.listEvents();
    } on ApiException {
      return null;
    }
  }
}
