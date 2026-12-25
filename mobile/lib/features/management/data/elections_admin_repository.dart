import '../../../core/network/api_client.dart';
import '../../governance/data/governance_mappers.dart';
import '../../governance/domain/election_admin_entities.dart';
import '../../governance/domain/governance_entities.dart';

/// The committee's side of elections (backend elections.py).
class ElectionsAdminRepository {
  ElectionsAdminRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  /// Newest first. With `election.manage` drafts and cancelled ones are included.
  Future<List<Election>> elections() async {
    final raw = await _api.getUri('/elections');
    final items = raw is Map ? raw['items'] : null;
    return [
      if (items is List)
        for (final row in items)
          if (row is Map) electionFromApi(row),
    ];
  }

  Future<Election> create(ElectionDraft draft) async {
    final raw = await _api.post('/elections', {
      'title': draft.title,
      'nomination_start': draft.nominationStart,
      'nomination_end': draft.nominationEnd,
      'voting_start': draft.votingStart,
      'voting_end': draft.votingEnd,
    });
    return electionFromApi(raw is Map ? raw : const {});
  }

  Future<ElectionAdminDetail> detail(int id) async =>
      electionAdminDetailFromApi(await _api.getUri('/elections/$id/admin'));

  Future<void> take(int id, ElectionStep step) => _api.post('/elections/$id/${step.path}', <String, dynamic>{});

  Future<void> decideNomination(int nominationId, {required bool approve}) =>
      _api.post('/elections/nominations/$nominationId/decide', {'approved': approve});

  Future<void> decideComplaint(int complaintId, {required bool uphold, required String resolution}) =>
      _api.post('/elections/complaints/$complaintId/decide', {
        'status': uphold ? 'resolved' : 'rejected',
        'resolution': resolution,
      });

  Future<List<int>> resultSheet(int id) => _api.downloadBytes('/elections/$id/result-sheet.pdf');
}
