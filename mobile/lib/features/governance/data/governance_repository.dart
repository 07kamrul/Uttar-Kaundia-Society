import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/governance_entities.dart';
import 'governance_mappers.dart';

String _s(dynamic v) => v?.toString() ?? '';
String? _sn(dynamic v) => v?.toString();
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse(_s(v)) ?? 0;
num _n(dynamic v) => v is num ? v : num.tryParse(_s(v)) ?? 0;
Map<dynamic, dynamic> _m(dynamic v) => v is Map ? v : const {};
List<dynamic> _l(dynamic v) => v is List ? v : const [];

Petition _petition(dynamic raw) {
  final a = _m(raw);
  return Petition(
    id: _i(a['id']),
    petitionNo: _s(a['petition_no']),
    title: _s(a['title']),
    justification: _s(a['justification']),
    signatureCount: _i(a['signature_count']),
    requiredCount: _i(a['required_count']),
    status: _s(a['status']),
    responseDue: _sn(a['response_due']),
    sla: a['sla'] == null ? null : slaFromApi(a['sla']),
    committeeResponse: _sn(a['committee_response']),
  );
}

WelfareRequest _welfare(dynamic raw) {
  final a = _m(raw);
  return WelfareRequest(
    id: _i(a['id']),
    requestNo: _s(a['request_no']),
    requestType: _s(a['request_type']),
    amountRequested: _n(a['amount_requested']),
    reason: _s(a['reason']),
    status: _s(a['status']),
    approvedAmount: a['approved_amount'] == null ? null : _n(a['approved_amount']),
    committeeReason: _sn(a['committee_reason']),
  );
}

/// Every member-side governance endpoint the Angular services call
/// (governance, elections, petitions, fund-controls, amendments).
class GovernanceRepository {
  GovernanceRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  // ---- complaints and service standard -----------------------------------

  Future<ComplaintConstants> complaintConstants() async =>
      complaintConstantsFromApi(await _api.getUri('/complaints/constants'));

  Future<List<Complaint>> myComplaints() async {
    final data = await _api.getUri('/member/complaints');
    return [for (final c in _l(data)) complaintFromApi(c)];
  }

  Future<Complaint> createComplaint({
    required String category,
    required String subject,
    required String details,
  }) async =>
      complaintFromApi(await _api.post('/member/complaints', {
        'category': category,
        'subject': subject,
        'details': details,
      }));

  /// Land-protection form (Annex 3): JSON `form_data` plus an optional
  /// evidence file, exactly like the Angular multipart request.
  Future<Complaint> submitLandComplaint(
    Map<String, dynamic> formData, {
    String? evidencePath,
    String? evidenceName,
  }) async {
    final form = FormData.fromMap({'form_data': jsonEncode(formData)});
    if (evidencePath != null) {
      form.files.add(MapEntry('evidence', await MultipartFile.fromFile(evidencePath, filename: evidenceName)));
    }
    return complaintFromApi(await _api.postMultipart('/member/complaints/land-protection', form));
  }

  /// The filled-in land-protection form (Annex 3) as a PDF.
  Future<List<int>> landFormPdf(int complaintId) => _api.downloadBytes('/member/complaints/$complaintId/land-form.pdf');

  Future<ServiceStandardData> serviceStandard() async {
    final a = _m(await _api.getUri('/governance/service-standard'));
    return ServiceStandardData(
      notice: _s(a['anti_retaliation_notice']),
      standards: [
        for (final raw in _l(a['standards']))
          ServiceStandard(
            key: _s(_m(raw)['key']),
            label: _s(_m(raw)['bn']),
            target: _s(_m(raw)['target']),
            live: _m(raw)['live'] == null
                ? null
                : LiveStandard(
                    total: _i(_m(_m(raw)['live'])['total']),
                    met: _i(_m(_m(raw)['live'])['met']),
                    metPct: _m(_m(raw)['live'])['met_pct'] as num?,
                    avgWorkingDays: _m(_m(raw)['live'])['avg_working_days'] as num?,
                  ),
          ),
      ],
    );
  }

  Future<GovernanceConstants> governanceConstants() async {
    final a = _m(await _api.getUri('/governance/constants'));
    final days = _m(a['notice_periods'])['petition_response_days'];
    return GovernanceConstants(
      councilPosts: [
        for (final p in _l(a['council_posts']))
          CouncilPost(key: _s(_m(p)['key']), bn: _s(_m(p)['bn']), en: _s(_m(p)['en'])),
      ],
      petitionResponseDays: days == null ? null : _i(days),
    );
  }

  // ---- elections -----------------------------------------------------------

  /// Elections members can see: drafts and cancelled ones are hidden.
  Future<List<Election>> listElections() async {
    final a = _m(await _api.getUri('/elections'));
    return [
      for (final e in _l(a['items']))
        if (_s(_m(e)['status']) != 'draft' && _s(_m(e)['status']) != 'cancelled') electionFromApi(_m(e)),
    ];
  }

  Future<MyElection> myElection(int id) async {
    final a = _m(await _api.getUri('/elections/$id/me'));
    final results = a['results'];
    return MyElection(
      election: electionFromApi(a),
      today: _s(a['today']),
      eligible: a['eligible'] == true,
      fromSnapshot: a['eligibility_source'] == 'snapshot',
      myNominations: [
        for (final n in _l(a['my_nominations']))
          MyNomination(id: _i(_m(n)['id']), postKey: _s(_m(n)['post_key']), status: _s(_m(n)['status'])),
      ],
      votedPosts: [for (final p in _l(a['voted_posts'])) _s(p)],
      roster: a['candidates'] == null
          ? null
          : [
              for (final b in _l(a['candidates']))
                PostRoster(postKey: _s(_m(b)['post_key']), candidates: [
                  for (final c in _l(_m(b)['candidates']))
                    RosterCandidate(
                      nominationId: _i(_m(c)['nomination_id']),
                      memberId: _i(_m(c)['member_id']),
                      name: _sn(_m(c)['name']),
                    ),
                ]),
            ],
      results: results == null ? null : postCountsFromApi(results),
    );
  }

  Future<void> nominateSelf(int electionId, String postKey, String statement) =>
      _api.post('/elections/$electionId/nominations', {
        'post_key': postKey,
        'statement': statement.isEmpty ? null : statement,
      });

  Future<void> castVote(int electionId, String postKey, int nominationId) =>
      _api.post('/elections/$electionId/vote', {'post_key': postKey, 'nomination_id': nominationId});

  Future<void> fileElectionComplaint(
    int electionId, {
    required String subject,
    required String details,
    required String against,
  }) =>
      _api.post('/elections/$electionId/complaints', {
        'subject': subject,
        'details': details,
        'against': against.isEmpty ? null : against,
      });

  // ---- petitions -----------------------------------------------------------

  Future<List<Petition>> myPetitions() async {
    final a = _m(await _api.getUri('/petitions/mine'));
    return [for (final p in _l(a['items'])) _petition(p)];
  }

  Future<Petition> createPetition({required String title, required String justification}) async =>
      _petition(await _api.post('/petitions', {'title': title, 'justification': justification}));

  Future<Petition> signPetition(int id) async => _petition(await _api.post('/petitions/$id/sign', {}));

  // ---- welfare fund --------------------------------------------------------

  Future<List<WelfareRequest>> myWelfareRequests() async {
    final data = await _api.getUri('/member/welfare-fund/requests');
    return [for (final r in _l(data)) _welfare(r)];
  }

  Future<WelfareRequest> applyWelfare({
    required String requestType,
    required num amount,
    required String reason,
  }) async =>
      _welfare(await _api.post('/member/welfare-fund/requests', {
        'request_type': requestType,
        'amount_requested': amount,
        'reason': reason,
      }));

  /// The committee's decision on a request as a PDF letter.
  Future<List<int>> welfareLetter(int requestId) =>
      _api.downloadBytes('/member/welfare-fund/requests/$requestId/decision-letter.pdf');

  // ---- constitution amendments ---------------------------------------------

  Future<List<ConstitutionVersion>> amendmentVersions() async {
    final data = await _api.getUri('/amendments/versions');
    return [for (final v in _l(data)) constitutionVersionFromApi(v)];
  }

  Future<List<AmendmentProposal>> myProposals() async {
    final data = await _api.getUri('/member/amendments/proposals');
    return [for (final p in _l(data)) amendmentProposalFromApi(p)];
  }

  Future<AmendmentProposal> createProposal({
    required String title,
    required String rationale,
    required String proposedText,
    required bool isDissolution,
  }) async =>
      amendmentProposalFromApi(await _api.post('/member/amendments/proposals', {
        'title': title,
        'rationale': rationale,
        'proposed_text': proposedText,
        'is_dissolution': isDissolution,
      }));

  Future<AmendmentProposal> withdrawProposal(int id) async =>
      amendmentProposalFromApi(await _api.post('/member/amendments/proposals/$id/withdraw', {}));
}
