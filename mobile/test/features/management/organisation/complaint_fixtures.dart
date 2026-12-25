/// A complaint spelled like the backend's ComplaintOut.
Map<String, dynamic> complaintJson({
  int id = 7,
  String status = 'submitted',
  String? acknowledgedAt,
  String? firstUpdateAt,
  String ackState = 'on_track',
  bool hasEvidence = false,
  String? resolution,
}) =>
    {
      'id': id,
      'complaint_no': 'KRMF-AB-2026-000$id',
      'complainant_member_id': 41,
      'complainant_name': 'রহিম',
      'category': 'service',
      'subject': 'রাস্তার বাতি $id',
      'details': 'বাতি জ্বলে না',
      'is_land_protection': false,
      'form_data': null,
      'has_evidence': hasEvidence,
      'accused_admin_id': 3,
      'assigned_admin_id': 5,
      'assigned_admin_name': 'হাসান',
      'status': status,
      'submitted_at': '2026-10-01T04:00:00Z',
      'sla_ack_due': '2026-10-04',
      'sla_update_due': '2026-10-20',
      'sla_ack': {'state': ackState, 'days_remaining': 2},
      'sla_update': {'state': 'on_track', 'days_remaining': 9},
      'acknowledged_at': acknowledgedAt,
      'first_update_at': firstUpdateAt,
      'resolved_at': null,
      'resolution_note': resolution,
      'timeline': [
        {'event': 'submitted', 'at': '2026-10-01T04:00:00Z', 'actor': null, 'note': 'বিষয়ের নোট'},
        {'event': 'complaint.assigned', 'at': '2026-10-02T04:00:00Z', 'actor': 'হাসান', 'note': '{"assigned_admin_id": 5}'},
        {'event': 'complaint.brand_new', 'at': '2026-10-03T04:00:00Z', 'actor': null, 'note': null},
      ],
    };

const constantsJson = {
  'anti_retaliation_notice': '',
  'land_evidence_checklist': <String>[],
  'emergency_contacts': <Object>[],
  'categories': [
    {'key': 'service', 'bn': 'সেবা সংক্রান্ত'},
  ],
};
