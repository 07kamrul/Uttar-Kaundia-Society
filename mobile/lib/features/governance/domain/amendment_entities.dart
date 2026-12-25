/// Constitution versions and the proposals to amend it.
library;

class ConstitutionVersion {
  const ConstitutionVersion({
    required this.id,
    required this.versionNo,
    required this.fullText,
    required this.changesSummary,
    required this.isCurrent,
  });

  final int id;
  final int versionNo;
  final String fullText;
  final String? changesSummary;
  final bool isCurrent;
}

class AmendmentProposal {
  const AmendmentProposal({
    required this.id,
    required this.proposalNo,
    required this.title,
    required this.rationale,
    required this.proposedText,
    required this.status,
    required this.isDissolution,
    required this.adoptedVersionNo,
    required this.decisionNote,
    this.requiredMajority = 'simple',
    this.proposedByMemberName,
    this.meetingId,
    this.meetingNo,
    this.votesFor,
    this.votesAgainst,
    this.votesAbstain,
  });

  final int id;
  final String proposalNo;
  final String title;
  final String rationale;
  final String proposedText;
  final String status;
  final bool isDissolution;
  final int? adoptedVersionNo;
  final String? decisionNote;

  /// `simple` or `four_fifths` (needed to dissolve the society).
  final String requiredMajority;

  /// Null when an admin proposed it.
  final String? proposedByMemberName;
  final int? meetingId;
  final String? meetingNo;
  final int? votesFor;
  final int? votesAgainst;
  final int? votesAbstain;

  bool get isOpen => status == 'submitted' || status == 'scheduled';
  bool get canWithdraw => isOpen;

  /// Votes only count from a meeting, so one must be attached first.
  bool get canRecordVotes => isOpen && meetingId != null;
}

class AmendmentsData {
  const AmendmentsData({required this.proposals, required this.versions});

  final List<AmendmentProposal> proposals;
  final List<ConstitutionVersion> versions;

  int get currentVersionNo => versions.where((v) => v.isCurrent).map((v) => v.versionNo).firstOrNull ?? 1;
}
