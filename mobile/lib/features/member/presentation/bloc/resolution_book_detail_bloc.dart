import 'dart:io' show HttpStatus;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../../../shared/utils/file_utils.dart' show FileTooLargeError;
import '../../data/resolution_book_repository.dart';
import '../../domain/resolution_book_entities.dart';
import 'resolution_book_bloc.dart' show ResolutionBookStatus;

export 'resolution_book_bloc.dart' show ResolutionBookStatus;

part 'resolution_book_detail_event.dart';
part 'resolution_book_detail_state.dart';

class ResolutionBookDetailBloc
    extends Bloc<ResolutionBookDetailEvent, ResolutionBookDetailState> {
  ResolutionBookDetailBloc({ResolutionBookRepository? repository})
      : _repository =
            repository ?? ResolutionBookRepository(apiClient: sl<ApiClient>()),
        super(const ResolutionBookDetailState()) {
    on<ResolutionBookDetailLoadRequested>(_onLoadRequested);
    on<ResolutionBookDetailPdfDownloadRequested>(_onPdfDownloadRequested);
    on<ResolutionBookDetailPdfSavedPathCleared>(_onPdfSavedPathCleared);
    on<ResolutionBookDetailResolutionStatusChanged>(_onResolutionStatusChanged);
    on<ResolutionBookDetailNoticePublished>((e, emit) => _runAction(emit, MeetingAction.notice,
        (m) => _repository.publishNotice(m.id, override: e.force)));
    on<ResolutionBookDetailCompleted>((e, emit) => _runAction(emit, MeetingAction.complete,
        (m) => _repository.completeMeeting(m.id, acknowledgeNoQuorum: e.acknowledgeNoQuorum)));
    on<ResolutionBookDetailRecordingAdded>((e, emit) => _runAction(emit, MeetingAction.upload, (m) async {
          if (e.file.isTooLarge) throw const FileTooLargeError();
          final added = await _repository.uploadRecording(m.id, e.file);
          return m.copyWith(recordings: [...m.recordings, added]);
        }));
    on<ResolutionBookDetailVoteModeChanged>((e, emit) => _changeVote(
        emit, e.resolutionId, () => _repository.updateVoteMode(e.resolutionId, e.mode)));
    on<ResolutionBookDetailCastingVoteChanged>((e, emit) => _changeVote(
        emit, e.resolutionId, () => _repository.updateCastingVote(e.resolutionId, e.vote)));
  }

  final ResolutionBookRepository _repository;

  /// Exposed so the page can download recordings without another dependency.
  ResolutionBookRepository get repository => _repository;

  Future<void> _onLoadRequested(
    ResolutionBookDetailLoadRequested event,
    Emitter<ResolutionBookDetailState> emit,
  ) async {
    emit(
        state.copyWith(status: ResolutionBookStatus.loading, clearError: true));
    try {
      final meeting = await _repository.getMeeting(event.id);
      emit(state.copyWith(
          status: ResolutionBookStatus.loaded,
          meeting: meeting,
          clearError: true));
    } on ApiException {
      emit(state.copyWith(status: ResolutionBookStatus.failure, error: true));
      return;
    }
    await _loadQuorum(emit);
  }

  /// Only a hint on the page; the server checks the quorum itself.
  Future<void> _loadQuorum(Emitter<ResolutionBookDetailState> emit) async {
    if (state.councilQuorum != null || state.meeting?.status != MeetingStatus.scheduled) return;
    try {
      final quorum = await _repository.councilQuorum();
      emit(state.copyWith(councilQuorum: quorum));
    } on ApiException {
      // Shown as unknown.
    }
  }

  Future<void> _runAction(
    Emitter<ResolutionBookDetailState> emit,
    MeetingAction action,
    Future<MeetingDetail> Function(MeetingDetail meeting) run,
  ) async {
    final meeting = state.meeting;
    if (meeting == null || state.busyAction != null) return;
    emit(state.copyWith(clearAction: true, busyAction: action));
    try {
      final updated = await run(meeting);
      emit(state.copyWith(clearAction: true, meeting: updated));
    } catch (e) {
      emit(state.copyWith(clearAction: true, failedAction: action, actionError: e));
    }
  }

  Future<void> _changeVote(
    Emitter<ResolutionBookDetailState> emit,
    String id,
    Future<Resolution> Function() save,
  ) async {
    emit(state.copyWith(statusSavingId: id));
    final otherErrors = {
      for (final e in state.resolutionErrors.entries)
        if (e.key != id) e.key: e.value,
    };
    try {
      final updated = await save();
      emit(state.copyWith(
        meeting: _withResolution(state.meeting, updated),
        clearStatusSaving: true,
        resolutionErrors: otherErrors,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(clearStatusSaving: true, resolutionErrors: {...otherErrors, id: e}));
    }
  }

  static MeetingDetail? _withResolution(MeetingDetail? meeting, Resolution updated) => meeting?.copyWith(
        resolutions: [for (final r in meeting.resolutions) r.id == updated.id ? updated : r],
      );

  Future<void> _onPdfDownloadRequested(
    ResolutionBookDetailPdfDownloadRequested event,
    Emitter<ResolutionBookDetailState> emit,
  ) async {
    final meeting = state.meeting;
    if (meeting == null || state.pdfDownloading) return;
    emit(state.copyWith(
        pdfDownloading: true, clearExportError: true, clearPdfSavedPath: true));
    try {
      final bytes = await _repository.downloadPdf(meeting.id);
      final file = await saveDownload(bytes,
          'minutes-${meeting.meetingNo.isEmpty ? meeting.id : meeting.meetingNo}.pdf');
      emit(state.copyWith(pdfDownloading: false, pdfSavedPath: file.path));
    } on ApiException {
      emit(state.copyWith(pdfDownloading: false, exportError: true));
    }
  }

  void _onPdfSavedPathCleared(
    ResolutionBookDetailPdfSavedPathCleared event,
    Emitter<ResolutionBookDetailState> emit,
  ) {
    emit(state.copyWith(clearPdfSavedPath: true));
  }

  Future<void> _onResolutionStatusChanged(
    ResolutionBookDetailResolutionStatusChanged event,
    Emitter<ResolutionBookDetailState> emit,
  ) async {
    emit(state.copyWith(
        statusSavingId: event.resolutionId, clearStatusSaveFailed: true));
    try {
      final updated = await _repository.updateResolutionStatus(
          event.resolutionId, event.status);
      emit(state.copyWith(
        meeting: _withResolution(state.meeting, updated),
        clearStatusSaving: true,
      ));
    } on ApiException {
      emit(state.copyWith(clearStatusSaving: true, statusSaveFailed: true));
    }
  }
}
