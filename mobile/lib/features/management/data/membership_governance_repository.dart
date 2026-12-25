import '../../../core/network/api_client.dart';
import '../../governance/data/membership_repository.dart';
import '../../governance/domain/membership_entities.dart';

num _amount(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;
List<dynamic> _rows(dynamic v) => v is List ? v : const [];
Map<dynamic, dynamic> _body(dynamic v) => v is Map ? v : const {};

ArrearItem arrearItemFromApi(dynamic raw) {
  final a = _body(raw);
  return ArrearItem(
    memberId: _amount(a['member_id']).toInt(),
    fullName: '${a['full_name'] ?? ''}',
    monthsExpected: _amount(a['months_expected']).toInt(),
    expectedAmount: _amount(a['expected_amount']),
    paidAmount: _amount(a['paid_amount']),
    arrearsAmount: _amount(a['arrears_amount']),
    inArrears: a['in_arrears'] == true,
  );
}

/// The society's side of membership governance (backend membership_appeal.py).
class MembershipGovernanceRepository {
  MembershipGovernanceRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  Future<List<T>> _list<T>(String path, T Function(dynamic) map) async =>
      [for (final row in _rows(await _api.getUri(path))) map(row)];

  Future<List<FeeWaiver>> waivers() => _list('/admin/fee-waivers', feeWaiverFromApi);
  Future<List<MembershipAction>> actions() => _list('/admin/membership-actions', membershipActionFromApi);
  Future<List<MembershipAppeal>> appeals() => _list('/admin/appeals', membershipAppealFromApi);
  Future<List<DataCorrection>> corrections() => _list('/admin/data-correction-requests', dataCorrectionFromApi);

  /// Every member with what was expected and paid, also those who owe nothing.
  Future<List<ArrearItem>> arrears() async =>
      [for (final row in _rows(_body(await _api.getUri('/admin/members-arrears'))['items'])) arrearItemFromApi(row)];

  Future<void> decideWaiver(int id, {required bool approve}) =>
      _api.post('/admin/fee-waivers/$id/decide', {'status': approve ? 'approved' : 'rejected'});

  /// Starts a suspension with a written notice. True when the e-mail left: the
  /// server records the notice either way.
  Future<bool> sendNotice({required int memberId, required String reason}) =>
      _notice('/admin/member-governance/$memberId/suspension-notice', {'reason': reason});

  /// Sends the notice of a draft action; true when the e-mail left.
  Future<bool> markNoticed(int actionId) => _notice('/admin/membership-actions/$actionId/notice', {});

  Future<bool> _notice(String path, Map<String, dynamic> body) async =>
      _body(await _api.post(path, body))['notification_email_sent'] == true;

  /// Closes an action: [confirm] carries it out, otherwise it is dropped.
  Future<void> decideAction(int id, {required String decision, required bool confirm}) =>
      _api.post('/admin/membership-actions/$id/decide', {'decision': decision, 'confirm_action': confirm});

  Future<void> cancelAction(int id) => _api.post('/admin/membership-actions/$id/cancel', {});

  Future<void> assignAppeal(int id, int reviewerAdminId) =>
      _api.post('/admin/appeals/$id/assign', {'reviewer_admin_id': reviewerAdminId});

  /// Only marks the request: the server never changes the member's record here.
  Future<void> decideCorrection(int id, {required bool apply}) =>
      _api.post('/admin/data-correction-requests/$id/decide', {'status': apply ? 'applied' : 'rejected'});
}
