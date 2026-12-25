import 'dart:async';
import 'dart:convert';
import 'dart:io' show HttpStatus;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../data/resolution_book_repository.dart';
import '../../domain/resolution_book_entities.dart';

part 'meeting_draft.dart';
part 'resolution_book_form_event.dart';
part 'resolution_book_form_state.dart';

class ResolutionBookFormBloc
    extends Bloc<ResolutionBookFormEvent, ResolutionBookFormState> {
  ResolutionBookFormBloc({
    ResolutionBookRepository? repository,
    Future<List<MemberRef>> Function()? loadMembers,
    MeetingDraftStore? drafts,
  })  : _repository =
            repository ?? ResolutionBookRepository(apiClient: sl<ApiClient>()),
        _loadMembers = loadMembers,
        _drafts = drafts,
        super(const ResolutionBookFormState()) {
    on<ResolutionBookFormInitialized>(_onInitialized);
    on<ResolutionBookFormSuggestedNoRequested>(_onSuggestNo);
    on<ResolutionBookFormChanged>(_onChanged);
    on<ResolutionBookFormResolutionAdded>(_onResolutionAdded);
    on<ResolutionBookFormResolutionRemoved>(_onResolutionRemoved);
    on<ResolutionBookFormResolutionChanged>(_onResolutionChanged);
    on<ResolutionBookFormAttendeesPicked>(_onAttendeesPicked);
    on<ResolutionBookFormAttendanceMarked>(_onAttendanceMarked);
    on<ResolutionBookFormFilesChanged>((e, emit) =>
        emit(state.copyWith(files: e.files, clearSubmitError: true)));
    on<ResolutionBookFormDraftDiscarded>(_onDraftDiscarded);
    on<ResolutionBookFormSubmitted>(_onSubmitted);
  }

  final ResolutionBookRepository _repository;
  final Future<List<MemberRef>> Function()? _loadMembers;
  final MeetingDraftStore? _drafts;

  /// Every change of a new meeting is kept on the phone.
  @override
  void onChange(Change<ResolutionBookFormState> change) {
    super.onChange(change);
    final next = change.nextState;
    if (next.isEdit || next.createdMeetingId != null || next.status != ResolutionBookFormStatus.ready) return;
    next.hasContent ? _drafts?.save(next) : _drafts?.clear();
  }

  Future<void> _onInitialized(
    ResolutionBookFormInitialized event,
    Emitter<ResolutionBookFormState> emit,
  ) async {
    final editId = event.editId;
    if (editId == null) {
      emit(_drafts?.read() ?? _emptyForm);
      if (state.isMeetingNoSuggested) await _suggestNo(state.date, emit);
      await _loadChoices(emit);
      return;
    }
    emit(state.copyWith(
        status: ResolutionBookFormStatus.loading, editId: editId));
    try {
      final meeting = await _repository.getMeeting(editId);
      emit(ResolutionBookFormState(
        status: ResolutionBookFormStatus.ready,
        editId: editId,
        loadedMeeting: meeting,
        meetingNo: meeting.meetingNo,
        date: meeting.date,
        time: meeting.time ?? '',
        meetingType: meeting.meetingType,
        chairperson: meeting.chairperson,
        agenda: meeting.agenda,
        summary: meeting.summary ?? '',
        nextMeetingDate: meeting.nextMeetingDate ?? '',
        status_: meeting.status,
        councilType: meeting.councilType,
        scheduledDate: _datePart(meeting.scheduledStartAt),
        scheduledTime: _timePart(meeting.scheduledStartAt),
      ));
    } on ApiException {
      emit(state.copyWith(status: ResolutionBookFormStatus.failure));
      return;
    }
    await _loadChoices(emit);
  }

  static const _emptyForm = ResolutionBookFormState(
    status: ResolutionBookFormStatus.ready,
    isMeetingNoSuggested: true,
    resolutions: [FormResolutionRow()],
  );

  /// Members to pick and the quorum. The form works without either.
  Future<void> _loadChoices(Emitter<ResolutionBookFormState> emit) async {
    try {
      final members = await _loadMembers?.call();
      if (members != null) emit(state.copyWith(members: members));
    } on ApiException {
      // Names can be typed instead.
    }
    try {
      final quorum = await _repository.councilQuorum();
      emit(state.copyWith(councilQuorum: quorum));
    } on ApiException {
      // The server checks the quorum itself.
    }
  }

  static DateTime? _local(String? iso) => DateTime.tryParse(iso ?? '')?.toLocal();

  static String _datePart(String? iso) => _local(iso)?.toIso8601String().substring(0, 10) ?? '';

  static String _timePart(String? iso) => _local(iso)?.toIso8601String().substring(11, 16) ?? '';

  Future<void> _onSuggestNo(
    ResolutionBookFormSuggestedNoRequested event,
    Emitter<ResolutionBookFormState> emit,
  ) =>
      _suggestNo(event.forDate, emit);

  int _suggestRequest = 0;

  /// [forDate] empty means today. A late answer never replaces a newer one or
  /// what was typed meanwhile.
  Future<void> _suggestNo(String forDate, Emitter<ResolutionBookFormState> emit) async {
    final day = forDate.isEmpty ? DateTime.now().toIso8601String().substring(0, 10) : forDate;
    final request = ++_suggestRequest;
    final before = state.meetingNo;
    try {
      final suggestion = await _repository.suggestMeetingNo(day);
      final isStale = request != _suggestRequest || state.meetingNo != before;
      if (suggestion.available && !isStale) {
        emit(state.copyWith(meetingNo: suggestion.meetingNo));
      }
    } on ApiException {
      // Suggestion is a nicety; ignore failures.
    }
  }

  Future<void> _onChanged(
    ResolutionBookFormChanged event,
    Emitter<ResolutionBookFormState> emit,
  ) async {
    emit(state.copyWith(
      meetingNo: event.meetingNo,
      isMeetingNoSuggested: event.meetingNo == null ? null : false,
      date: event.date,
      time: event.time,
      meetingType: event.meetingType,
      chairperson: event.chairperson,
      agenda: event.agenda,
      summary: event.summary,
      nextMeetingDate: event.nextMeetingDate,
      status_: event.status,
      chairpersonId: event.chairpersonId,
      councilType: event.councilType,
      scheduledDate: event.scheduledDate,
      scheduledTime: event.scheduledTime,
      acknowledgeNoQuorum: event.acknowledgeNoQuorum,
      notify: event.notify,
      clearSubmitError: true,
    ));
    if (event.date != null && state.isMeetingNoSuggested) await _suggestNo(state.date, emit);
  }

  void _onAttendeesPicked(ResolutionBookFormAttendeesPicked event, Emitter<ResolutionBookFormState> emit) {
    final known = {for (final a in state.attendance) a.member.id: a};
    emit(state.copyWith(
      attendance: [
        for (final m in event.members) known[m.id] ?? AttendanceEntry(member: m, status: AttendanceStatus.absent),
      ],
      clearSubmitError: true,
    ));
  }

  void _onAttendanceMarked(ResolutionBookFormAttendanceMarked event, Emitter<ResolutionBookFormState> emit) {
    emit(state.copyWith(
      attendance: [
        for (final a in state.attendance)
          event.memberId == null || event.memberId == a.member.id
              ? AttendanceEntry(member: a.member, status: event.status)
              : a,
      ],
      clearSubmitError: true,
    ));
  }

  Future<void> _onDraftDiscarded(
    ResolutionBookFormDraftDiscarded event,
    Emitter<ResolutionBookFormState> emit,
  ) async {
    emit(ResolutionBookFormState(
      status: ResolutionBookFormStatus.ready,
      isMeetingNoSuggested: true,
      resolutions: const [FormResolutionRow()],
      members: state.members,
      councilQuorum: state.councilQuorum,
    ));
    await _suggestNo('', emit);
  }

  void _onResolutionAdded(
    ResolutionBookFormResolutionAdded event,
    Emitter<ResolutionBookFormState> emit,
  ) {
    emit(state.copyWith(
      resolutions: [...state.resolutions, const FormResolutionRow()],
      clearSubmitError: true,
    ));
  }

  void _onResolutionRemoved(
    ResolutionBookFormResolutionRemoved event,
    Emitter<ResolutionBookFormState> emit,
  ) {
    final rows = [...state.resolutions]..removeAt(event.index);
    emit(state.copyWith(resolutions: rows, clearSubmitError: true));
  }

  void _onResolutionChanged(
    ResolutionBookFormResolutionChanged event,
    Emitter<ResolutionBookFormState> emit,
  ) {
    final rows = [...state.resolutions];
    if (event.index < 0 || event.index >= rows.length) return;
    rows[event.index] = event.row;
    emit(state.copyWith(resolutions: rows, clearSubmitError: true));
  }

  Future<void> _onSubmitted(
    ResolutionBookFormSubmitted event,
    Emitter<ResolutionBookFormState> emit,
  ) async {
    if (state.status == ResolutionBookFormStatus.submitting) return;
    emit(state.copyWith(submitAttempted: true, clearSubmitError: true));
    if (!state.canSubmit) return;
    emit(state.copyWith(status: ResolutionBookFormStatus.submitting));
    try {
      if (state.isEdit) {
        await _repository.updateMeeting(state.editId!, _input());
      } else {
        await _create(emit);
      }
      emit(state.copyWith(status: ResolutionBookFormStatus.success));
    } on ApiException catch (e) {
      final problem = _problem(e);
      emit(state.copyWith(
        status: ResolutionBookFormStatus.ready,
        quorumRejected: problem == MeetingFormProblem.quorum ? true : null,
        submitError: problem ?? e,
      ));
    }
  }

  /// Saves the meeting once, then sends its files one by one. What was sent
  /// leaves the list, so a retry repeats nothing.
  Future<void> _create(Emitter<ResolutionBookFormState> emit) async {
    if (state.createdMeetingId == null) {
      final created = await _repository.createMeeting(_input());
      emit(state.copyWith(createdMeetingId: created.id));
      _drafts?.clear();
    }
    for (final file in state.files) {
      await _repository.uploadRecording(state.createdMeetingId!, file);
      emit(state.copyWith(files: [
        for (final f in state.files)
          if (f != file) f,
      ]));
    }
  }

  /// The server explains a missing quorum only in words, so they are looked
  /// for; every other conflict depends on what was being saved.
  MeetingFormProblem? _problem(ApiException e) {
    if (state.createdMeetingId != null) return e.isNetwork ? null : MeetingFormProblem.upload;
    if (e.statusCode != HttpStatus.conflict) return null;
    if ((e.message ?? e.businessMessage ?? '').contains('কোরাম')) return MeetingFormProblem.quorum;
    return state.isEdit ? MeetingFormProblem.noticeLocked : MeetingFormProblem.duplicateNo;
  }

  static String? _textOrNull(String value) => value.trim().isEmpty ? null : value.trim();

  MeetingCreateInput _input() => MeetingCreateInput(
        meetingNo: state.isMeetingNoSuggested ? null : _textOrNull(state.meetingNo),
        date: state.date,
        time: _textOrNull(state.time),
        meetingType: state.meetingType,
        chairperson: state.chairperson.trim(),
        chairpersonMemberId: _textOrNull(state.chairpersonId),
        agenda: state.agenda.trim(),
        summary: _textOrNull(state.summary),
        nextMeetingDate: _textOrNull(state.nextMeetingDate),
        status: state.status_,
        councilType: state.councilType,
        scheduledStartAt: _scheduledStart(),
        acknowledgeNoQuorum: state.needsQuorumAcknowledgement && state.acknowledgeNoQuorum,
        notify: state.notify,
        resolutions: [
          for (final r in state.resolutions)
            ResolutionInput(
              decision: r.decision.trim(),
              voteFor: r.voteFor,
              voteAgainst: r.voteAgainst,
              voteNeutral: r.voteNeutral,
              assignedToMemberId: r.assignee?.id,
              task: _textOrNull(r.task),
              dueDate: _textOrNull(r.dueDate),
              status: ResolutionStatus.pending,
              voteMode: r.voteMode,
              castingVote: r.isTied ? r.castingVote : null,
              castingNote: r.isTied ? _textOrNull(r.castingNote) : null,
            ),
        ],
        attendance: [
          for (final a in state.attendance) AttendanceInput(memberId: a.member.id, status: a.status),
        ],
      );

  /// As a UTC moment, which is how the server stores and counts it. Null when
  /// unset, or unchanged on an edit.
  String? _scheduledStart() {
    if (state.scheduledDate.isEmpty) return null;
    final stored = state.loadedMeeting?.scheduledStartAt;
    if (stored != null && _datePart(stored) == state.scheduledDate && _timePart(stored) == state.scheduledTime) {
      return null;
    }
    final time = state.scheduledTime.isEmpty ? '00:00' : state.scheduledTime;
    return DateTime.tryParse('${state.scheduledDate}T$time')?.toUtc().toIso8601String();
  }
}
