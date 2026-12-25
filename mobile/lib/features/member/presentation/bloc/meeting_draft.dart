part of 'resolution_book_form_bloc.dart';

/// The unfinished meeting on this phone. Files are never part of it: their
/// paths may be gone by the next visit.
class MeetingDraftStore {
  const MeetingDraftStore(this._preferences);

  final AppPreferences _preferences;

  void save(ResolutionBookFormState s) => unawaited(_preferences.setMeetingDraft(jsonEncode(_encode(s))));

  void clear() {
    if (_preferences.meetingDraft != null) unawaited(_preferences.clearMeetingDraft());
  }

  /// Null when there is none or it cannot be read.
  ResolutionBookFormState? read() {
    final raw = _preferences.meetingDraft;
    if (raw == null) return null;
    try {
      final draft = _decode(jsonDecode(raw) as Map<String, dynamic>);
      return draft.hasContent ? draft : null;
    } catch (_) {
      return null;
    }
  }

  static Map<String, dynamic> _encode(ResolutionBookFormState s) => {
        if (!s.isMeetingNoSuggested) 'meetingNo': s.meetingNo,
        'date': s.date,
        'time': s.time,
        'meetingType': s.meetingType.apiName,
        'chairperson': s.chairperson,
        'chairpersonId': s.chairpersonId,
        'agenda': s.agenda,
        'summary': s.summary,
        'nextMeetingDate': s.nextMeetingDate,
        'status': s.status_.apiName,
        'councilType': s.councilType.apiName,
        'scheduledDate': s.scheduledDate,
        'scheduledTime': s.scheduledTime,
        'notify': s.notify,
        'attendance': [
          for (final a in s.attendance) {..._member(a.member), 'status': a.status.apiName},
        ],
        'resolutions': [
          for (final r in s.resolutions)
            {
              'decision': r.decision,
              'voteFor': r.voteFor,
              'voteAgainst': r.voteAgainst,
              'voteNeutral': r.voteNeutral,
              'task': r.task,
              'dueDate': r.dueDate,
              'assignee': r.assignee == null ? null : _member(r.assignee!),
              'voteMode': r.voteMode?.name,
              'castingVote': r.castingVote?.apiName,
              'castingNote': r.castingNote,
            },
        ],
      };

  static Map<String, dynamic> _member(MemberRef m) => {'id': m.id, 'name': m.fullName, 'code': m.memberId};

  static MemberRef _memberFrom(Map<dynamic, dynamic> d) =>
      MemberRef(id: '${d['id']}', fullName: '${d['name'] ?? ''}', memberId: d['code'] as String?);

  static ResolutionBookFormState _decode(Map<String, dynamic> d) {
    String text(String key) => d[key] as String? ?? '';
    Iterable<Map<dynamic, dynamic>> rows(String key) => (d[key] as List? ?? const []).whereType<Map>();
    final status = MeetingStatusX.fromName(d['status'] as String?);
    final resolutions = [for (final r in rows('resolutions')) _resolution(r)];
    return ResolutionBookFormState(
      status: ResolutionBookFormStatus.ready,
      isDraftRestored: true,
      meetingNo: text('meetingNo'),
      isMeetingNoSuggested: text('meetingNo').isEmpty,
      date: text('date'),
      time: text('time'),
      meetingType: MeetingTypeX.fromName(d['meetingType'] as String?),
      chairperson: text('chairperson'),
      chairpersonId: text('chairpersonId'),
      agenda: text('agenda'),
      summary: text('summary'),
      nextMeetingDate: text('nextMeetingDate'),
      status_: status == MeetingStatus.unknown ? MeetingStatus.completed : status,
      councilType: CouncilType.fromName(d['councilType'] as String?),
      scheduledDate: text('scheduledDate'),
      scheduledTime: text('scheduledTime'),
      notify: d['notify'] as bool? ?? true,
      attendance: [
        for (final a in rows('attendance'))
          AttendanceEntry(member: _memberFrom(a), status: AttendanceStatusX.fromName(a['status'] as String?)),
      ],
      resolutions: resolutions.isEmpty ? const [FormResolutionRow()] : resolutions,
    );
  }

  static FormResolutionRow _resolution(Map<dynamic, dynamic> d) {
    int count(String key) => (d[key] as num?)?.toInt() ?? 0;
    String text(String key) => d[key] as String? ?? '';
    final assignee = d['assignee'];
    return FormResolutionRow(
      decision: text('decision'),
      voteFor: count('voteFor'),
      voteAgainst: count('voteAgainst'),
      voteNeutral: count('voteNeutral'),
      task: text('task'),
      dueDate: text('dueDate'),
      assignee: assignee is Map ? _memberFrom(assignee) : null,
      voteMode: VoteMode.fromName(d['voteMode'] as String?),
      castingVote: VoteChoice.fromName(d['castingVote'] as String?),
      castingNote: text('castingNote'),
    );
  }
}
