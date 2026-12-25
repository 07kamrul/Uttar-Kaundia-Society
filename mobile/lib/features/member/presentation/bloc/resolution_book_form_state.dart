part of 'resolution_book_form_bloc.dart';

class FormResolutionRow extends Equatable {
  const FormResolutionRow({
    this.decision = '',
    this.voteFor = 0,
    this.voteAgainst = 0,
    this.voteNeutral = 0,
    this.task = '',
    this.dueDate = '',
    this.assignee,
    this.voteMode,
    this.castingVote,
    this.castingNote = '',
  });

  final String decision;
  final int voteFor;
  final int voteAgainst;
  final int voteNeutral;
  final String task;
  final String dueDate;
  final MemberRef? assignee;
  final VoteMode? voteMode;
  final VoteChoice? castingVote;
  final String castingNote;

  int get votes => voteFor + voteAgainst + voteNeutral;
  bool get isValid => decision.trim().isNotEmpty;
  bool get isTied => isTiedVote(voteFor, voteAgainst);

  /// The nullable values are given as functions, so they can be emptied.
  FormResolutionRow copyWith({
    String? decision,
    int? voteFor,
    int? voteAgainst,
    int? voteNeutral,
    String? task,
    String? dueDate,
    MemberRef? Function()? assignee,
    VoteMode? Function()? voteMode,
    VoteChoice? Function()? castingVote,
    String? castingNote,
  }) {
    return FormResolutionRow(
      decision: decision ?? this.decision,
      voteFor: voteFor ?? this.voteFor,
      voteAgainst: voteAgainst ?? this.voteAgainst,
      voteNeutral: voteNeutral ?? this.voteNeutral,
      task: task ?? this.task,
      dueDate: dueDate ?? this.dueDate,
      assignee: assignee == null ? this.assignee : assignee(),
      voteMode: voteMode == null ? this.voteMode : voteMode(),
      castingVote: castingVote == null ? this.castingVote : castingVote(),
      castingNote: castingNote ?? this.castingNote,
    );
  }

  @override
  List<Object?> get props => [
        decision,
        voteFor,
        voteAgainst,
        voteNeutral,
        task,
        dueDate,
        assignee,
        voteMode,
        castingVote,
        castingNote,
      ];
}

enum ResolutionBookFormStatus {
  idle,
  loading,
  ready,
  submitting,
  success,
  failure
}

/// Refusals the form explains itself; anything else is an [ApiException].
enum MeetingFormProblem { duplicateNo, noticeLocked, quorum, upload }

class ResolutionBookFormState extends Equatable {
  const ResolutionBookFormState({
    this.status = ResolutionBookFormStatus.idle,
    this.editId,
    this.loadedMeeting,
    this.meetingNo = '',
    this.isMeetingNoSuggested = false,
    this.date = '',
    this.time = '',
    this.meetingType = MeetingType.offline,
    this.chairperson = '',
    this.chairpersonId = '',
    this.agenda = '',
    this.summary = '',
    this.nextMeetingDate = '',
    this.status_ = MeetingStatus.completed,
    this.councilType = CouncilType.executive,
    this.scheduledDate = '',
    this.scheduledTime = '',
    this.acknowledgeNoQuorum = false,
    this.quorumRejected = false,
    this.councilQuorum,
    this.members = const [],
    this.attendance = const [],
    this.resolutions = const [],
    this.files = const [],
    this.notify = true,
    this.isDraftRestored = false,
    this.createdMeetingId,
    this.submitAttempted = false,
    this.submitError,
  });

  final ResolutionBookFormStatus status;
  final String? editId;
  final MeetingDetail? loadedMeeting;

  final String meetingNo;

  /// The number is the server's suggestion, so the server also assigns it.
  final bool isMeetingNoSuggested;
  final String date;
  final String time;
  final MeetingType meetingType;
  final String chairperson;

  /// Empty when the chair's name was typed.
  final String chairpersonId;
  final String agenda;
  final String summary;
  final String nextMeetingDate;
  final MeetingStatus status_;
  final CouncilType councilType;

  /// The formal start in local time; the notice period counts back from it.
  final String scheduledDate;
  final String scheduledTime;
  final bool acknowledgeNoQuorum;

  /// The server refused to complete the sitting below quorum.
  final bool quorumRejected;
  final int? councilQuorum;

  /// Approved members to pick from; empty when they may not be read.
  final List<MemberRef> members;
  final List<AttendanceEntry> attendance;
  final List<FormResolutionRow> resolutions;
  final List<MeetingFile> files;
  final bool notify;
  final bool isDraftRestored;

  /// Set once the meeting is saved, so a retry only sends the files left.
  final String? createdMeetingId;
  final bool submitAttempted;

  /// A [MeetingFormProblem] or the error itself.
  final Object? submitError;

  bool get isEdit => editId != null;

  /// The type and start are frozen once the notice is out.
  bool get isNoticePublished => loadedMeeting?.noticePublishedAt != null;

  int get presentCount => isEdit
      ? loadedMeeting?.attendancePresent ?? 0
      : attendance.where((a) => a.status == AttendanceStatus.present).length;

  bool get votesExceedPresent => !isEdit && resolutions.any((r) => r.votes > presentCount);

  bool get isBelowQuorum {
    final required = councilType == CouncilType.agm ? null : councilQuorum;
    return status_ == MeetingStatus.completed &&
        loadedMeeting?.status != MeetingStatus.completed &&
        required != null &&
        presentCount < required;
  }

  bool get needsQuorumAcknowledgement => status_ == MeetingStatus.completed && (isBelowQuorum || quorumRejected);

  bool get formValid =>
      date.isNotEmpty &&
      chairperson.trim().isNotEmpty &&
      agenda.trim().isNotEmpty &&
      (isEdit || (resolutions.isNotEmpty && resolutions.every((r) => r.isValid)));

  bool get canSubmit => formValid && !votesExceedPresent && (!needsQuorumAcknowledgement || acknowledgeNoQuorum);

  /// Anything worth keeping as a draft.
  bool get hasContent =>
      date.isNotEmpty ||
      chairperson.isNotEmpty ||
      agenda.isNotEmpty ||
      summary.isNotEmpty ||
      attendance.isNotEmpty ||
      resolutions.any((r) => r != const FormResolutionRow());

  ResolutionBookFormState copyWith({
    ResolutionBookFormStatus? status,
    String? editId,
    bool clearEditId = false,
    MeetingDetail? loadedMeeting,
    String? meetingNo,
    bool? isMeetingNoSuggested,
    String? date,
    String? time,
    MeetingType? meetingType,
    String? chairperson,
    String? chairpersonId,
    String? agenda,
    String? summary,
    String? nextMeetingDate,
    MeetingStatus? status_,
    CouncilType? councilType,
    String? scheduledDate,
    String? scheduledTime,
    bool? acknowledgeNoQuorum,
    bool? quorumRejected,
    int? councilQuorum,
    List<MemberRef>? members,
    List<AttendanceEntry>? attendance,
    List<FormResolutionRow>? resolutions,
    List<MeetingFile>? files,
    bool? notify,
    String? createdMeetingId,
    bool? submitAttempted,
    Object? submitError,
    bool clearSubmitError = false,
  }) {
    return ResolutionBookFormState(
      status: status ?? this.status,
      editId: clearEditId ? null : (editId ?? this.editId),
      loadedMeeting: loadedMeeting ?? this.loadedMeeting,
      meetingNo: meetingNo ?? this.meetingNo,
      isMeetingNoSuggested: isMeetingNoSuggested ?? this.isMeetingNoSuggested,
      date: date ?? this.date,
      time: time ?? this.time,
      meetingType: meetingType ?? this.meetingType,
      chairperson: chairperson ?? this.chairperson,
      chairpersonId: chairpersonId ?? this.chairpersonId,
      agenda: agenda ?? this.agenda,
      summary: summary ?? this.summary,
      nextMeetingDate: nextMeetingDate ?? this.nextMeetingDate,
      status_: status_ ?? this.status_,
      councilType: councilType ?? this.councilType,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      acknowledgeNoQuorum: acknowledgeNoQuorum ?? this.acknowledgeNoQuorum,
      quorumRejected: quorumRejected ?? this.quorumRejected,
      councilQuorum: councilQuorum ?? this.councilQuorum,
      members: members ?? this.members,
      attendance: attendance ?? this.attendance,
      resolutions: resolutions ?? this.resolutions,
      files: files ?? this.files,
      notify: notify ?? this.notify,
      isDraftRestored: isDraftRestored,
      createdMeetingId: createdMeetingId ?? this.createdMeetingId,
      submitAttempted: submitAttempted ?? this.submitAttempted,
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        editId,
        loadedMeeting,
        meetingNo,
        isMeetingNoSuggested,
        date,
        time,
        meetingType,
        chairperson,
        chairpersonId,
        agenda,
        summary,
        nextMeetingDate,
        status_,
        councilType,
        scheduledDate,
        scheduledTime,
        acknowledgeNoQuorum,
        quorumRejected,
        councilQuorum,
        members,
        attendance,
        resolutions,
        files,
        notify,
        isDraftRestored,
        createdMeetingId,
        submitAttempted,
        submitError,
      ];
}
