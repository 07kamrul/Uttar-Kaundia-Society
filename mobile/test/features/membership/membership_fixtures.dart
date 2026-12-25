/// GET bodies spelled exactly like backend membership_appeal.py.
Map<String, dynamic> applicationJson({int id = 4, String status = 'rejected'}) => {
      'id': id,
      'application_no': 'MA-2026-000$id',
      'full_name': 'রহিম',
      'father_name': 'করিম',
      'mother_name': 'আমেনা',
      'mobile': '+8801712345678',
      'email': 'rahim@example.com',
      'address_house': '১২',
      'address_post_office': null,
      'address_upazila': 'সাভার',
      'ownership_type': 'owner',
      'status': status,
      'rejection_reason': status == 'rejected' ? 'দলিল অস্পষ্ট' : null,
      'submitted_at': '2026-10-01T10:00:00',
      'sla': {'state': 'due_soon', 'days_remaining': 2},
      'timeline': [
        {'event': 'submitted', 'at': '2026-10-01T10:00:00', 'actor': null, 'note': null},
        {'event': 'reviewed_rejected', 'at': '2026-10-03T10:00:00', 'actor': 'এডমিন', 'note': 'দলিল দিন'},
      ],
    };

Map<String, dynamic> appealJson() => {
      'id': 9,
      'membership_action_id': null,
      'application_id': 4,
      'grounds': 'দলিল ঠিক আছে',
      'filed_at': '2026-10-04T10:00:00',
      'window_expires_at': '2026-11-02',
      'reviewer_name': null,
      'status': 'submitted',
      'decision': null,
    };

Map<String, dynamic> waiverJson() => {
      'id': 3,
      'member_id': 41,
      'type': 'installment',
      'reason': 'অসুস্থ',
      'months': 6,
      'status': 'pending',
      'decision_note': null,
      'decided_at': null,
    };

Map<String, dynamic> actionJson({int id = 5, String status = 'noticed'}) => {
      'id': id,
      'member_id': 41,
      'type': 'suspend',
      'reason': 'চাঁদা বকেয়া',
      'response_deadline': '2026-12-31',
      'status': status,
      'decision': null,
    };

Map<String, dynamic> correctionJson({String status = 'pending'}) => {
      'id': 2,
      'member_id': 41,
      'field': 'mobile',
      'requested_value': '01712345678',
      'reason': 'ভুল নম্বর',
      'status': status,
      'handled_at': null,
    };
