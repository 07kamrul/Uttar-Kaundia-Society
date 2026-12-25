import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/resolution_book_entities.dart';

String _str(dynamic v) => v?.toString() ?? '';
String? _s(dynamic v) => v?.toString();
int _int(dynamic v) => (v is num) ? v.toInt() : 0;
num _num(dynamic v) => (v is num) ? v : 0;

MemberRef? _memberRef(Map<dynamic, dynamic>? api) => api == null
    ? null
    : MemberRef(id: _str(api['id']), fullName: _str(api['full_name']), memberId: _s(api['member_id']));

Resolution resolutionFromApi(Map<dynamic, dynamic> api) => Resolution(
      id: _str(api['id']),
      meetingId: _str(api['meeting_id']),
      resolutionNo: _int(api['resolution_no']),
      decision: _str(api['decision']),
      voteFor: _int(api['vote_for']),
      voteAgainst: _int(api['vote_against']),
      voteNeutral: _int(api['vote_neutral']),
      assignedTo: _memberRef(api['assigned_to'] as Map<dynamic, dynamic>?),
      task: _s(api['task']),
      dueDate: _s(api['due_date']),
      status: ResolutionStatusX.fromName(_s(api['status'])),
      updatedAt: _s(api['updated_at']),
      voteMode: VoteMode.fromName(_s(api['vote_mode'])),
      castingVote: VoteChoice.fromName(_s(api['casting_vote'])),
      castingNote: _s(api['casting_note']),
      openChoices: [
        for (final c in (api['open_choices'] as List<dynamic>? ?? const []).whereType<Map<dynamic, dynamic>>())
          if (c['member'] is Map && VoteChoice.fromName(_s(c['choice'])) != null)
            OpenChoice(
              member: _memberRef(c['member'] as Map<dynamic, dynamic>)!,
              choice: VoteChoice.fromName(_s(c['choice']))!,
            ),
      ],
    );

Recording _recording(Map<dynamic, dynamic> api) => Recording(
      id: _str(api['id']),
      meetingId: _str(api['meeting_id']),
      originalName: _str(api['original_name']),
      fileType: RecordingTypeX.fromName(_s(api['file_type'])),
      fileSize: _int(api['file_size']),
      uploadedBy: _s(api['uploaded_by']),
      uploadedAt: _s(api['uploaded_at']),
    );

MeetingListItem meetingListItemFromApi(Map<dynamic, dynamic> api) => MeetingListItem(
      id: _str(api['id']),
      meetingNo: _str(api['meeting_no']),
      date: _str(api['date']),
      time: _s(api['time']),
      meetingType: MeetingTypeX.fromName(_s(api['meeting_type'])),
      chairperson: _str(api['chairperson']),
      nextMeetingDate: _s(api['next_meeting_date']),
      status: MeetingStatusX.fromName(_s(api['status'])),
      resolutionCount: _int(api['resolution_count']),
      attendancePresent: _int(api['attendance_present']),
      attendanceTotal: _int(api['attendance_total']),
      attendancePercent: _num(api['attendance_percent']),
    );

MeetingDetail meetingDetailFromApi(Map<dynamic, dynamic> api) {
  final base = meetingListItemFromApi(api);
  return MeetingDetail(
    id: base.id,
    meetingNo: base.meetingNo,
    date: base.date,
    time: base.time,
    meetingType: base.meetingType,
    chairperson: base.chairperson,
    nextMeetingDate: base.nextMeetingDate,
    status: base.status,
    resolutionCount: base.resolutionCount,
    attendancePresent: base.attendancePresent,
    attendanceTotal: base.attendanceTotal,
    attendancePercent: base.attendancePercent,
    agenda: _str(api['agenda']),
    summary: _s(api['summary']),
    createdBy: _s(api['created_by']),
    updatedAt: _s(api['updated_at']),
    resolutions: [
      for (final r in (api['resolutions'] as List<dynamic>? ?? const []))
        resolutionFromApi(r as Map<dynamic, dynamic>),
    ],
    attendance: [
      // Skip malformed rows (missing member) instead of crashing the page.
      for (final a in (api['attendance'] as List<dynamic>? ?? const []))
        if (a is Map<dynamic, dynamic> && a['member'] is Map<dynamic, dynamic>)
          AttendanceEntry(
            member: _memberRef(a['member'] as Map<dynamic, dynamic>)!,
            status: AttendanceStatusX.fromName(_s(a['status'])),
          ),
    ],
    recordings: [
      for (final r in (api['recordings'] as List<dynamic>? ?? const []))
        _recording(r as Map<dynamic, dynamic>),
    ],
    councilType: CouncilType.fromName(_s(api['council_type'])),
    noticePublishedAt: _s(api['notice_published_at']),
    scheduledStartAt: _s(api['scheduled_start_at']),
    quorumPresent: (api['quorum_present'] as num?)?.toInt(),
    quorumRequired: (api['quorum_required'] as num?)?.toInt(),
    quorumAcknowledged: api['quorum_acknowledged'] == true,
  );
}

/// Public resolution-book reads + manage_resolution_book writes
/// (resolution-book.service.ts).
class ResolutionBookRepository {
  ResolutionBookRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;
  static const _meetings = '/resolution-book/meetings';
  static const _defaultCouncilSize = 11;

  Future<MeetingPage> listMeetings({
    String? q,
    String? meetingType,
    String? meetingStatus,
    String? dateFrom,
    String? dateTo,
    int limit = 10,
    int offset = 0,
  }) async {
    final query = <String, String>{
      if (q != null && q.isNotEmpty) 'q': q,
      if (meetingType != null && meetingType.isNotEmpty) 'meeting_type': meetingType,
      if (meetingStatus != null && meetingStatus.isNotEmpty) 'meeting_status': meetingStatus,
      if (dateFrom != null && dateFrom.isNotEmpty) 'date_from': dateFrom,
      if (dateTo != null && dateTo.isNotEmpty) 'date_to': dateTo,
      'limit': '$limit',
      'offset': '$offset',
    };
    final api = await _api.getUri('/resolution-book/meetings', query: query)
        as Map<dynamic, dynamic>;
    return MeetingPage(
      total: _int(api['total']),
      items: [
        for (final row in (api['items'] as List<dynamic>? ?? const []))
          meetingListItemFromApi(row as Map<dynamic, dynamic>),
      ],
    );
  }

  Future<MeetingSummary> summary() async {
    final api = await _api.getUri('/resolution-book/summary') as Map<dynamic, dynamic>;
    return meetingSummaryFromApi(api);
  }

  Future<SuggestedMeetingNo> suggestMeetingNo(String forDate) async {
    final api = await _api.getUri('/resolution-book/meetings/suggest-no',
        query: {'for_date': forDate}) as Map<dynamic, dynamic>;
    return SuggestedMeetingNo(
      meetingNo: _str(api['meeting_no']),
      available: api['available'] == true,
    );
  }

  Future<MeetingDetail> getMeeting(String id) async {
    final api = await _api.getUri('/resolution-book/meetings/$id') as Map<dynamic, dynamic>;
    return meetingDetailFromApi(api);
  }

  Future<MeetingDetail> createMeeting(MeetingCreateInput input) async {
    final data = await _api.post(_meetings, _createBody(input))
        as Map<dynamic, dynamic>;
    return meetingDetailFromApi(data);
  }

  Future<MeetingDetail> updateMeeting(String id, MeetingCreateInput input) async {
    final data = await _api.put('/resolution-book/meetings/$id', _updateBody(input))
        as Map<dynamic, dynamic>;
    return meetingDetailFromApi(data);
  }

  Future<Resolution> updateResolutionStatus(String id, ResolutionStatus status) =>
      _updateResolution(id, {'status': status.apiName});

  /// Null goes back to the plain counted tally.
  Future<Resolution> updateVoteMode(String id, VoteMode? mode) => _updateResolution(id, {'vote_mode': mode?.name});

  Future<Resolution> updateCastingVote(String id, VoteChoice? vote) =>
      _updateResolution(id, {'casting_vote': vote?.apiName});

  Future<Resolution> _updateResolution(String id, Map<String, dynamic> changes) async {
    final data = await _api.put('/resolution-book/resolutions/$id', changes) as Map<dynamic, dynamic>;
    return resolutionFromApi((data['resolution'] as Map<dynamic, dynamic>? ?? data));
  }

  /// Publishes the sitting notice (meeting.manage). Too late for the notice
  /// period answers 409 unless [override] is set, which is audited.
  Future<MeetingDetail> publishNotice(String id, {required bool override}) async =>
      meetingDetailFromApi(await _api.post('$_meetings/$id/publish-notice', {'override': override}) as Map);

  /// Completes a scheduled sitting (meeting.manage). Below quorum answers 409
  /// unless [acknowledgeNoQuorum] is set.
  Future<MeetingDetail> completeMeeting(String id, {required bool acknowledgeNoQuorum}) async => meetingDetailFromApi(
      await _api.post('$_meetings/$id/complete', {'acknowledge_no_quorum': acknowledgeNoQuorum}) as Map);

  /// Recordings go up to 100 MB, which a slow phone line needs minutes for.
  static const _recordingTimeout = Duration(minutes: 20);

  Future<Recording> uploadRecording(String meetingId, MeetingFile file) async {
    final form = FormData.fromMap({'file': await MultipartFile.fromFile(file.path, filename: file.name)});
    return _recording(
        await _api.postMultipart('$_meetings/$meetingId/recordings', form, sendTimeout: _recordingTimeout) as Map);
  }

  /// How many must be present at a council sitting. A general meeting's number
  /// depends on the member count and is only known to the server.
  Future<int> councilQuorum() async {
    final data = await _api.getUri('/governance/constants') as Map;
    final executive = (data['quorum'] as Map?)?['executive'] as num?;
    final size = (data['council_size'] as num?)?.toInt() ?? _defaultCouncilSize;
    return executive?.toInt() ?? size ~/ 2 + 1;
  }

  /// Server-rendered official minutes (GET .../export.pdf).
  Future<List<int>> downloadPdf(String meetingId) =>
      _api.downloadBytes('/resolution-book/meetings/$meetingId/export.pdf');

  static String? _orNull(String? value) => (value ?? '').isEmpty ? null : value;

  Map<String, dynamic> _createBody(MeetingCreateInput input) => {
        'meeting_no': _orNull(input.meetingNo),
        ..._commonBody(input),
        'chairperson_member_id': _orNull(input.chairpersonMemberId),
        'scheduled_start_at': input.scheduledStartAt,
        'acknowledge_no_quorum': input.acknowledgeNoQuorum,
        'resolutions': [
          for (final r in input.resolutions)
            {
              'decision': r.decision,
              'vote_for': r.voteFor,
              'vote_against': r.voteAgainst,
              'vote_neutral': r.voteNeutral,
              'assigned_to_member_id': _orNull(r.assignedToMemberId),
              'task': _orNull(r.task),
              'due_date': _orNull(r.dueDate),
              'status': (r.status ?? ResolutionStatus.pending).apiName,
              'vote_mode': r.voteMode?.name,
              'casting_vote': r.castingVote?.apiName,
              'casting_note': _orNull(r.castingNote),
            },
        ],
        'attendance': [
          for (final a in input.attendance) {'member_id': a.memberId, 'status': a.status.apiName},
        ],
        'notify': input.notify,
      };

  /// Attendance and resolutions are not part of an update: the server would
  /// ignore them. Absent keys keep what is stored.
  Map<String, dynamic> _updateBody(MeetingCreateInput input) => {
        ..._commonBody(input),
        if (_orNull(input.chairpersonMemberId) != null) 'chairperson_member_id': input.chairpersonMemberId,
        if (input.scheduledStartAt != null) 'scheduled_start_at': input.scheduledStartAt,
        if (input.acknowledgeNoQuorum) 'acknowledge_no_quorum': true,
      };

  Map<String, dynamic> _commonBody(MeetingCreateInput input) => {
        'date': input.date,
        'time': _orNull(input.time),
        'meeting_type': input.meetingType.apiName,
        'chairperson': input.chairperson,
        'agenda': input.agenda,
        'summary': _orNull(input.summary),
        'next_meeting_date': _orNull(input.nextMeetingDate),
        'status': (input.status ?? MeetingStatus.completed).apiName,
        'council_type': input.councilType.apiName,
      };

  /// Recording bytes (GET /resolution-book/recordings/{id}/download).
  Future<List<int>> downloadRecording(String recordingId) =>
      _api.downloadBytes('/resolution-book/recordings/$recordingId/download');

}

MeetingSummary meetingSummaryFromApi(Map<dynamic, dynamic> api) => MeetingSummary(
      totalMeetings: _int(api['total_meetings']),
      meetingsThisYear: _int(api['meetings_this_year']),
      averageAttendancePercent: _num(api['average_attendance_percent']),
      openActionItems: _int(api['open_action_items']),
      upcomingMeetingDate: _s(api['upcoming_meeting_date']),
      recentMeetings: [
        for (final row in (api['recent_meetings'] as List<dynamic>? ?? const []))
          meetingListItemFromApi(row as Map<dynamic, dynamic>),
      ],
    );

class SuggestedMeetingNo {
  const SuggestedMeetingNo({required this.meetingNo, required this.available});

  final String meetingNo;
  final bool available;
}
