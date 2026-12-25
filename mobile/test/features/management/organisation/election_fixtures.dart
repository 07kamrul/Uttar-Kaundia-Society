/// GET /elections row, spelled like the backend's election_to_dict.
Map<String, dynamic> electionJson({int id = 3, String status = 'draft'}) => {
      'id': id,
      'title': 'কমিটি নির্বাচন $id',
      'nomination_start': '2026-10-01',
      'nomination_end': '2026-10-05',
      'voting_start': '2026-10-10',
      'voting_end': '2026-10-12',
      'status': status,
      'confirmed_at': status == 'confirmed' ? '2026-10-13T04:00:00Z' : null,
      'created_at': '2026-09-01T04:00:00Z',
    };

/// GET /elections/{id}/admin. The nomination and the complaint share the
/// number 5 on purpose.
Map<String, dynamic> electionAdminJson({
  String status = 'draft',
  List<String> nominations = const ['pending', 'approved'],
  int eligibleVoters = 0,
}) =>
    {
      ...electionJson(status: status),
      'eligible_voters': eligibleVoters,
      'nominations': [
        for (final (i, s) in nominations.indexed)
          {
            'id': 5 + i,
            'post_key': 'president',
            'member_id': 41 + i,
            'member_name': i == 0 ? 'রহিম' : null,
            'status': s,
            'statement': i == 0 ? 'সেবা করতে চাই' : null,
            'created_at': null,
          },
      ],
      'counts': {
        'president': {
          'candidates': [
            {'nomination_id': 5, 'member_id': 41, 'votes': 7},
            {'nomination_id': 6, 'member_id': 42, 'votes': 2},
          ],
          'votes_total': 9,
        },
      },
      'complaints': [
        {
          'id': 5,
          'complainant_member_id': 50,
          'against': 'করিম',
          'subject': 'প্রচারণা',
          'details': 'সময়ের পরে প্রচারণা',
          'status': 'submitted',
          'resolution': null,
          'created_at': null,
        },
        {
          'id': 6,
          'complainant_member_id': 51,
          'against': null,
          'subject': 'তালিকা',
          'details': 'নাম নেই',
          'status': 'resolved',
          'resolution': 'নাম যোগ হয়েছে',
          'created_at': null,
        },
      ],
    };
