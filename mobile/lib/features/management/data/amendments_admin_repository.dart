import '../../../core/network/api_client.dart';
import '../../governance/data/governance_mappers.dart';
import '../../governance/domain/governance_entities.dart';

/// Counted votes of a meeting on one proposal.
class VoteTally {
  const VoteTally({required this.votesFor, required this.against, required this.abstain});

  final int votesFor;
  final int against;
  final int abstain;

  int get total => votesFor + against + abstain;
}

/// A meeting a proposal can be put before.
class AmendmentMeeting {
  const AmendmentMeeting({required this.id, required this.meetingNo, required this.date, required this.isNoticed});

  final int id;
  final String meetingNo;
  final String date;

  /// Only meetings with a published notice may decide on an amendment.
  final bool isNoticed;
}

/// As many of the latest meetings as the web offers.
const int _meetingLimit = 50;

/// The committee's side of constitution amendments (backend amendments.py).
class AmendmentsAdminRepository {
  AmendmentsAdminRepository({required ApiClient apiClient}) : _api = apiClient;

  static const _proposals = '/admin/amendments/proposals';

  final ApiClient _api;

  Future<List<AmendmentProposal>> proposals() async {
    final rows = await _api.getUri(_proposals);
    return [if (rows is List) for (final row in rows) amendmentProposalFromApi(row)];
  }

  Future<List<ConstitutionVersion>> versions() async {
    final rows = await _api.getUri('/amendments/versions');
    return [if (rows is List) for (final row in rows) constitutionVersionFromApi(row)];
  }

  Future<List<AmendmentMeeting>> meetings() async {
    final raw = await _api.getUri('/resolution-book/meetings', query: {'limit': _meetingLimit});
    final items = raw is Map ? raw['items'] : null;
    return [
      if (items is List)
        for (final row in items)
          if (row is Map && row['id'] is int)
            AmendmentMeeting(
              id: row['id'] as int,
              meetingNo: '${row['meeting_no'] ?? ''}',
              date: '${row['date'] ?? ''}',
              isNoticed: row['notice_published_at'] != null,
            ),
    ];
  }

  Future<void> create({
    required String title,
    required String rationale,
    required String proposedText,
    required bool isDissolution,
  }) =>
      _api.post(_proposals, {
        'title': title,
        'rationale': rationale,
        'proposed_text': proposedText,
        'is_dissolution': isDissolution,
      });

  Future<void> attachMeeting(int id, int meetingId) =>
      _api.post('$_proposals/$id/attach-meeting', {'meeting_id': meetingId});

  /// Saved only when the majority is met; the proposal is then adopted.
  Future<void> decide(int id, VoteTally votes) => _api.post('$_proposals/$id/decide', {
        'votes_for': votes.votesFor,
        'votes_against': votes.against,
        'votes_abstain': votes.abstain,
      });

  Future<void> reject(int id, String reason) => _api.post('$_proposals/$id/reject', {'reason': reason});

  /// The first version; the server allows it only while there is none.
  Future<void> seed(String fullText) =>
      _api.post('/admin/amendments/versions/seed', {'full_text': fullText, 'changes_summary': null});

  Future<List<int>> certificate(int id) => _api.downloadBytes('$_proposals/$id/certificate.pdf');
}
