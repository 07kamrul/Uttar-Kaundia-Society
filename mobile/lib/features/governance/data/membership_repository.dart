import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/utils/file_utils.dart';
import '../domain/governance_entities.dart';
import '../domain/membership_entities.dart';

/// Prefix the server puts on document links; [ApiClient] adds it itself.
const _apiPrefix = '/api/';

String _s(dynamic v) => v?.toString() ?? '';
String? _sn(dynamic v) => v?.toString();
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse(_s(v)) ?? 0;
int? _in(dynamic v) => v == null ? null : _i(v);
Map<dynamic, dynamic> _m(dynamic v) => v is Map ? v : const {};
List<dynamic> _l(dynamic v) => v is List ? v : const [];

MembershipApplication membershipApplicationFromApi(dynamic raw) {
  final a = _m(raw);
  return MembershipApplication(
    id: _i(a['id']),
    applicationNo: _s(a['application_no']),
    fullName: _s(a['full_name']),
    fatherName: _s(a['father_name']),
    motherName: _s(a['mother_name']),
    mobile: _s(a['mobile']),
    email: _s(a['email']),
    ownershipType: _s(a['ownership_type']),
    address: [
      for (final part in ['house', 'road', 'post_office', 'upazila', 'district', 'division'])
        if (_s(a['address_$part']).isNotEmpty) _s(a['address_$part']),
    ].join(' '),
    status: _s(a['status']),
    rejectionReason: _sn(a['rejection_reason']),
    submittedAt: _s(a['submitted_at']),
    sla: SlaInfo(state: _s(_m(a['sla'])['state']), daysRemaining: _i(_m(a['sla'])['days_remaining'])),
    timeline: [
      for (final t in _l(a['timeline']).map(_m))
        MembershipEvent(event: _s(t['event']), at: _s(t['at']), actor: _sn(t['actor']), note: _sn(t['note'])),
    ],
  );
}

MembershipAppeal membershipAppealFromApi(dynamic raw) {
  final a = _m(raw);
  return MembershipAppeal(
    id: _i(a['id']),
    applicationId: _in(a['application_id']),
    actionId: _in(a['membership_action_id']),
    grounds: _s(a['grounds']),
    filedAt: _s(a['filed_at']),
    windowExpiresAt: _s(a['window_expires_at']),
    reviewerName: _sn(a['reviewer_name']),
    status: _s(a['status']),
    decision: _sn(a['decision']),
  );
}

FeeWaiver feeWaiverFromApi(dynamic raw) {
  final a = _m(raw);
  return FeeWaiver(
    id: _i(a['id']),
    memberId: _i(a['member_id']),
    memberName: _sn(a['member_name']),
    type: _s(a['type']),
    reason: _s(a['reason']),
    months: _in(a['months']),
    status: _s(a['status']),
    decisionNote: _sn(a['decision_note']),
    decidedAt: _sn(a['decided_at']),
  );
}

MembershipAction membershipActionFromApi(dynamic raw) {
  final a = _m(raw);
  return MembershipAction(
    id: _i(a['id']),
    memberId: _i(a['member_id']),
    memberName: _sn(a['member_name']),
    type: _s(a['type']),
    reason: _s(a['reason']),
    responseDeadline: _sn(a['response_deadline']),
    status: _s(a['status']),
    decision: _sn(a['decision']),
  );
}

DataCorrection dataCorrectionFromApi(dynamic raw) {
  final a = _m(raw);
  return DataCorrection(
    id: _i(a['id']),
    memberId: _i(a['member_id']),
    memberName: _sn(a['member_name']),
    field: _s(a['field']),
    requestedValue: _s(a['requested_value']),
    reason: _s(a['reason']),
    status: _s(a['status']),
    handledAt: _sn(a['handled_at']),
  );
}

/// The member's side of membership governance (backend membership_appeal.py).
class MembershipRepository {
  MembershipRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  static const _applications = '/member/membership-applications';

  Future<List<T>> _list<T>(String path, T Function(dynamic) map) async =>
      [for (final row in _l(await _api.getUri(path))) map(row)];

  Future<List<MembershipApplication>> applications() => _list(_applications, membershipApplicationFromApi);
  Future<List<MembershipAppeal>> appeals() => _list('/member/appeals', membershipAppealFromApi);
  Future<List<FeeWaiver>> waivers() => _list('/member/fee-waivers', feeWaiverFromApi);
  Future<List<MembershipAction>> actions() => _list('/member/membership-actions', membershipActionFromApi);
  Future<List<DataCorrection>> corrections() => _list('/member/data-correction-requests', dataCorrectionFromApi);

  /// Returns the id of the new application.
  Future<int> submitApplication(MembershipApplicationInput input) async =>
      _i(_m(await _api.post(_applications, input.toJson()))['id']);

  Future<void> uploadDocuments(int applicationId, MembershipDocuments docs) => _api.postMultipart(
        '$_applications/$applicationId/documents',
        FormData.fromMap({
          if (docs.nid != null) 'nid_document': toMultipart(docs.nid!),
          if (docs.ownership != null) 'ownership_document': toMultipart(docs.ownership!),
        }),
      );

  Future<void> fileAppeal(AppealTarget target, String grounds) => _api.post('/member/appeals', {
        target.isApplication ? 'application_id' : 'membership_action_id': target.id,
        'grounds': grounds,
      });

  Future<void> applyWaiver({required String type, required String reason, int? months}) =>
      _api.post('/member/fee-waivers', {'type': type, 'reason': reason, 'months': months});

  Future<void> respond(int actionId, String response) =>
      _api.post('/member/membership-actions/$actionId/response', {'response': response});

  Future<void> requestCorrection({required String field, required String value, required String reason}) =>
      _api.post('/member/data-correction-requests', {'field': field, 'requested_value': value, 'reason': reason});

  /// Links that do not point into this API are dropped: they would carry the
  /// session elsewhere.
  Future<List<MyDocument>> documents() async => [
        for (final d in _l(_m(await _api.getUri('/member/my-documents'))['documents']).map(_m))
          if (_s(d['url']).startsWith(_apiPrefix))
            MyDocument(
              kind: _s(d['kind']),
              label: _s(d['label']),
              path: _s(d['url']).substring(_apiPrefix.length - 1),
            ),
      ];

  Future<List<int>> downloadDocument(MyDocument document) => _api.downloadBytes(document.path);
}
