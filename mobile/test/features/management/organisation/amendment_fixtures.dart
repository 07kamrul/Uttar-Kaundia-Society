/// GET /admin/amendments/proposals row, spelled like the backend's ProposalOut.
Map<String, dynamic> proposalJson({
  int id = 1,
  String status = 'submitted',
  bool isDissolution = false,
  int? meetingId,
  bool isDecided = false,
}) =>
    {
      'id': id,
      'proposal_no': 'AMD-2026-0$id',
      'title': 'সংশোধনী $id',
      'rationale': 'কারণ $id',
      'proposed_text': 'নতুন পাঠ $id',
      'current_version_id': 1,
      'proposed_by_member_id': id == 1 ? 41 : null,
      'proposed_by_member_name': id == 1 ? 'রহিম' : null,
      'proposed_by_admin_id': id == 1 ? null : 2,
      'status': status,
      'is_dissolution': isDissolution,
      'meeting_id': meetingId,
      'meeting_no': meetingId == null ? null : 'M-2026-07',
      'votes_for': isDecided ? 12 : null,
      'votes_against': isDecided ? 3 : null,
      'votes_abstain': isDecided ? 1 : null,
      'required_majority': isDissolution ? 'four_fifths' : 'simple',
      'decided_at': null,
      'decision_note': status == 'rejected' ? 'যথেষ্ট নয়' : null,
      'adopted_version_no': isDecided ? 2 : null,
      'created_at': '2026-09-01T04:00:00Z',
    };

Map<String, dynamic> versionJson() => {
      'id': 1,
      'version_no': 1,
      'full_text': 'মূল গঠনতন্ত্র',
      'changes_summary': null,
      'is_current': true,
      'created_at': '2026-01-01T04:00:00Z',
    };

/// GET /resolution-book/meetings.
Map<String, dynamic> meetingsJson() => {
      'items': [
        {'id': 7, 'meeting_no': 'M-2026-07', 'date': '2026-10-13', 'notice_published_at': '2026-10-01T04:00:00Z'},
        {'id': 8, 'meeting_no': 'M-2026-08', 'date': '2026-11-13', 'notice_published_at': null},
      ],
      'total': 2,
    };
