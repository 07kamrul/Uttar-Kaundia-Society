part of 'resolution_book_form_bloc.dart';

sealed class ResolutionBookFormEvent extends Equatable {
  const ResolutionBookFormEvent();

  @override
  List<Object?> get props => const [];
}

class ResolutionBookFormInitialized extends ResolutionBookFormEvent {
  const ResolutionBookFormInitialized({this.editId});

  final String? editId;

  @override
  List<Object?> get props => [editId];
}

class ResolutionBookFormSuggestedNoRequested extends ResolutionBookFormEvent {
  const ResolutionBookFormSuggestedNoRequested(this.forDate);

  final String forDate;

  @override
  List<Object?> get props => [forDate];
}

class ResolutionBookFormChanged extends ResolutionBookFormEvent {
  const ResolutionBookFormChanged({
    this.meetingNo,
    this.date,
    this.time,
    this.meetingType,
    this.chairperson,
    this.agenda,
    this.summary,
    this.nextMeetingDate,
    this.status,
    this.chairpersonId,
    this.councilType,
    this.scheduledDate,
    this.scheduledTime,
    this.acknowledgeNoQuorum,
    this.notify,
  });

  final String? meetingNo;
  final String? date;
  final String? time;
  final MeetingType? meetingType;
  final String? chairperson;
  final String? agenda;
  final String? summary;
  final String? nextMeetingDate;
  final MeetingStatus? status;
  final String? chairpersonId;
  final CouncilType? councilType;
  final String? scheduledDate;
  final String? scheduledTime;
  final bool? acknowledgeNoQuorum;
  final bool? notify;

  @override
  List<Object?> get props => [
        meetingNo,
        date,
        time,
        meetingType,
        chairperson,
        agenda,
        summary,
        nextMeetingDate,
        status,
        chairpersonId,
        councilType,
        scheduledDate,
        scheduledTime,
        acknowledgeNoQuorum,
        notify,
      ];
}

class ResolutionBookFormResolutionAdded extends ResolutionBookFormEvent {
  const ResolutionBookFormResolutionAdded();
}

class ResolutionBookFormResolutionRemoved extends ResolutionBookFormEvent {
  const ResolutionBookFormResolutionRemoved(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

class ResolutionBookFormResolutionChanged extends ResolutionBookFormEvent {
  const ResolutionBookFormResolutionChanged(this.index, this.row);

  final int index;
  final FormResolutionRow row;

  @override
  List<Object?> get props => [index, row];
}

/// The people picked for the attendance list; new ones start as absent.
class ResolutionBookFormAttendeesPicked extends ResolutionBookFormEvent {
  const ResolutionBookFormAttendeesPicked(this.members);

  final List<MemberRef> members;

  @override
  List<Object?> get props => [members];
}

/// Marks [memberId], or everyone when it is null.
class ResolutionBookFormAttendanceMarked extends ResolutionBookFormEvent {
  const ResolutionBookFormAttendanceMarked(this.status, {this.memberId});

  final AttendanceStatus status;
  final String? memberId;

  @override
  List<Object?> get props => [status, memberId];
}

class ResolutionBookFormFilesChanged extends ResolutionBookFormEvent {
  const ResolutionBookFormFilesChanged(this.files);

  final List<MeetingFile> files;

  @override
  List<Object?> get props => [files];
}

class ResolutionBookFormDraftDiscarded extends ResolutionBookFormEvent {
  const ResolutionBookFormDraftDiscarded();
}

class ResolutionBookFormSubmitted extends ResolutionBookFormEvent {
  const ResolutionBookFormSubmitted();
}
