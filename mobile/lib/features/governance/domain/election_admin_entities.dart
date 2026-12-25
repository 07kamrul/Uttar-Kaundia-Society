import 'governance_entities.dart';

/// What the committee does next in an election, with the last part of its
/// address (backend elections.py). There is no way back from any of them.
enum ElectionStep {
  openNominations('open-nominations'),
  closeNominations('close-nominations'),
  openVoting('open-voting'),
  tabulate('tabulate'),
  confirm('confirm'),
  cancel('cancel');

  const ElectionStep(this.path);

  final String path;
}

class AdminNomination {
  const AdminNomination({
    required this.id,
    required this.postKey,
    required this.memberId,
    required this.memberName,
    required this.status,
    required this.statement,
  });

  final int id;
  final String postKey;
  final int memberId;
  final String? memberName;

  /// `pending`, `approved` or `rejected`.
  final String status;
  final String? statement;
}

class ElectionComplaint {
  const ElectionComplaint({
    required this.id,
    required this.subject,
    required this.details,
    required this.against,
    required this.status,
    required this.resolution,
  });

  final int id;
  final String subject;
  final String details;
  final String? against;

  /// `submitted`, then once and for all `resolved` or `rejected`.
  final String status;
  final String? resolution;

  bool get isOpen => status == 'submitted';
}

/// GET /elections/{id}/admin.
class ElectionAdminDetail {
  const ElectionAdminDetail({
    required this.election,
    required this.confirmedAt,
    required this.eligibleVoters,
    required this.nominations,
    required this.counts,
    required this.complaints,
  });

  final Election election;
  final String? confirmedAt;
  final int eligibleVoters;
  final List<AdminNomination> nominations;
  final List<PostCounts> counts;
  final List<ElectionComplaint> complaints;

  String get status => election.status;

  ElectionStep? get nextStep => switch (status) {
        'draft' => ElectionStep.openNominations,
        'nominations_open' => ElectionStep.closeNominations,
        'nominations_closed' => ElectionStep.openVoting,
        'voting' => ElectionStep.tabulate,
        'tabulated' => ElectionStep.confirm,
        _ => null,
      };

  /// Voting needs somebody to vote for.
  bool get isNextStepReady =>
      nextStep != ElectionStep.openVoting || nominations.any((n) => n.status == 'approved');

  bool get canCancel => nextStep != null;
  bool get canDecideNominations => status == 'nominations_open';
  bool get hasResultSheet => status == 'tabulated' || status == 'confirmed';

  /// The voter list is written when nominations close; before that its count
  /// is always zero.
  bool get isVoterListFrozen => hasResultSheet || status == 'nominations_closed' || status == 'voting';

  String? nameOf(int memberId) =>
      nominations.where((n) => n.memberId == memberId).map((n) => n.memberName).firstOrNull;
}

/// A new election; dates are `yyyy-MM-dd`.
class ElectionDraft {
  const ElectionDraft({
    required this.title,
    required this.nominationStart,
    required this.nominationEnd,
    required this.votingStart,
    required this.votingEnd,
  });

  final String title;
  final String nominationStart;
  final String nominationEnd;
  final String votingStart;
  final String votingEnd;

  /// The same order the server requires; one day may serve twice.
  bool get isInOrder =>
      nominationStart.compareTo(nominationEnd) <= 0 &&
      nominationEnd.compareTo(votingStart) <= 0 &&
      votingStart.compareTo(votingEnd) <= 0;
}
