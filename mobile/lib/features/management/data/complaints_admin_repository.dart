import '../../../core/network/api_client.dart';
import '../../governance/data/governance_mappers.dart';
import '../../governance/domain/governance_entities.dart';

/// The committee's side of complaints (backend complaints.py).
class ComplaintsAdminRepository {
  ComplaintsAdminRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  Future<List<Complaint>> complaints() async {
    final rows = await _api.getUri('/admin/complaints');
    return [if (rows is List) for (final row in rows) complaintFromApi(row)];
  }

  Future<List<ComplaintCategory>> categories() async =>
      complaintConstantsFromApi(await _api.getUri('/complaints/constants')).categories;

  Future<void> acknowledge(int id) => _act(id, 'acknowledge', {});
  Future<void> assign(int id, int adminId) => _act(id, 'assign', {'admin_id': adminId});
  Future<void> sendUpdate(int id, String note) => _act(id, 'update', {'note': note});
  Future<void> resolve(int id, String note) => _act(id, 'resolve', {'resolution_note': note});
  Future<void> close(int id) => _act(id, 'close', {});

  Future<void> _act(int id, String action, Map<String, dynamic> body) =>
      _api.post('/admin/complaints/$id/$action', body);

  /// Receipt of the complaint, or the settlement letter once it is resolved.
  Future<List<int>> letter(int id) => _api.downloadBytes('/admin/complaints/$id/letter.pdf');

  /// Same address as for the member; the server lets the committee in too.
  Future<List<int>> evidence(int id) => _api.downloadBytes('/member/complaints/$id/evidence/download');
}
