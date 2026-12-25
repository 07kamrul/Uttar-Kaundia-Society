import '../domain/election_admin_entities.dart';
import '../domain/governance_entities.dart';

String _s(dynamic v) => v?.toString() ?? '';
String? _sn(dynamic v) => v?.toString();
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse(_s(v)) ?? 0;
Map<dynamic, dynamic> _m(dynamic v) => v is Map ? v : const {};
List<dynamic> _l(dynamic v) => v is List ? v : const [];
int? _in(dynamic v) => v == null ? null : _i(v);

SlaInfo slaFromApi(dynamic v) => SlaInfo(state: _s(_m(v)['state']), daysRemaining: _i(_m(v)['days_remaining']));

Complaint complaintFromApi(dynamic raw) {
  final a = _m(raw);
  return Complaint(
    id: _i(a['id']),
    complaintNo: _s(a['complaint_no']),
    category: _s(a['category']),
    subject: _s(a['subject']),
    details: _s(a['details']),
    isLandProtection: a['is_land_protection'] == true,
    status: _s(a['status']),
    slaAck: slaFromApi(a['sla_ack']),
    slaUpdate: slaFromApi(a['sla_update']),
    resolutionNote: _sn(a['resolution_note']),
    timeline: [
      for (final t in _l(a['timeline'])) _timelineEvent(_m(t)),
    ],
    complainantName: _sn(a['complainant_name']),
    assignedAdminName: _sn(a['assigned_admin_name']),
    hasEvidence: a['has_evidence'] == true,
    submittedAt: _sn(a['submitted_at']),
    acknowledgedAt: _sn(a['acknowledged_at']),
    firstUpdateAt: _sn(a['first_update_at']),
  );
}

TimelineEvent _timelineEvent(Map<dynamic, dynamic> t) =>
    TimelineEvent(event: _s(t['event']), at: _s(t['at']), actor: _sn(t['actor']), note: _sn(t['note']));

Election electionFromApi(Map<dynamic, dynamic> a) => Election(
      id: _i(a['id']),
      title: _s(a['title']),
      nominationStart: _s(a['nomination_start']),
      nominationEnd: _s(a['nomination_end']),
      votingStart: _s(a['voting_start']),
      votingEnd: _s(a['voting_end']),
      status: _s(a['status']),
    );

ElectionAdminDetail electionAdminDetailFromApi(dynamic raw) {
  final a = _m(raw);
  return ElectionAdminDetail(
    election: electionFromApi(a),
    confirmedAt: _sn(a['confirmed_at']),
    eligibleVoters: _i(a['eligible_voters']),
    counts: postCountsFromApi(a['counts']),
    nominations: [for (final n in _l(a['nominations'])) _adminNomination(_m(n))],
    complaints: [for (final c in _l(a['complaints'])) _electionComplaint(_m(c))],
  );
}

AdminNomination _adminNomination(Map<dynamic, dynamic> n) => AdminNomination(
      id: _i(n['id']),
      postKey: _s(n['post_key']),
      memberId: _i(n['member_id']),
      memberName: _sn(n['member_name']),
      status: _s(n['status']),
      statement: _sn(n['statement']),
    );

ElectionComplaint _electionComplaint(Map<dynamic, dynamic> c) => ElectionComplaint(
      id: _i(c['id']),
      subject: _s(c['subject']),
      details: _s(c['details']),
      against: _sn(c['against']),
      status: _s(c['status']),
      resolution: _sn(c['resolution']),
    );

AmendmentProposal amendmentProposalFromApi(dynamic raw) {
  final a = _m(raw);
  return AmendmentProposal(
    id: _i(a['id']),
    proposalNo: _s(a['proposal_no']),
    title: _s(a['title']),
    rationale: _s(a['rationale']),
    proposedText: _s(a['proposed_text']),
    status: _s(a['status']),
    isDissolution: a['is_dissolution'] == true,
    adoptedVersionNo: _in(a['adopted_version_no']),
    requiredMajority: _s(a['required_majority']),
    decisionNote: _sn(a['decision_note']),
    proposedByMemberName: _sn(a['proposed_by_member_name']),
    meetingId: _in(a['meeting_id']),
    meetingNo: _sn(a['meeting_no']),
    votesFor: _in(a['votes_for']),
    votesAgainst: _in(a['votes_against']),
    votesAbstain: _in(a['votes_abstain']),
  );
}

/// Votes per post. The admin detail sends a map keyed by post, the member view
/// (GET /elections/{id}/me) a list whose rows carry `post_key`.
List<PostCounts> postCountsFromApi(dynamic raw) => [
      if (raw is Map)
        for (final e in raw.entries) _postCounts(_s(e.key), _m(e.value))
      else
        for (final row in _l(raw)) _postCounts(_s(_m(row)['post_key']), _m(row)),
    ];

PostCounts _postCounts(String postKey, Map<dynamic, dynamic> bucket) => PostCounts(
      postKey: postKey,
      votesTotal: _i(bucket['votes_total']),
      candidates: [
        for (final c in _l(bucket['candidates']))
          CountCandidate(
            nominationId: _i(_m(c)['nomination_id']),
            memberId: _i(_m(c)['member_id']),
            votes: _i(_m(c)['votes']),
            name: _sn(_m(c)['name']),
          ),
      ],
    );

ConstitutionVersion constitutionVersionFromApi(dynamic raw) {
  final v = _m(raw);
  return ConstitutionVersion(
    id: _i(v['id']),
    versionNo: _i(v['version_no']),
    fullText: _s(v['full_text']),
    changesSummary: _sn(v['changes_summary']),
    isCurrent: v['is_current'] == true,
  );
}

ComplaintConstants complaintConstantsFromApi(dynamic raw) {
  final a = _m(raw);
  return ComplaintConstants(
    antiRetaliationNotice: _s(a['anti_retaliation_notice']),
    landEvidenceChecklist: [for (final e in _l(a['land_evidence_checklist'])) _s(e)],
    emergencyContacts: [
      for (final c in _l(a['emergency_contacts']))
        EmergencyContact(key: _s(_m(c)['key']), number: _s(_m(c)['number']), label: _s(_m(c)['bn'])),
    ],
    categories: [
      for (final c in _l(a['categories'])) ComplaintCategory(key: _s(_m(c)['key']), label: _s(_m(c)['bn'])),
    ],
  );
}
