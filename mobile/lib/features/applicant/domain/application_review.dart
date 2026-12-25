import 'package:equatable/equatable.dart';

/// Review rounds of a membership application and the sections a reviewer can
/// flag for correction. Mirrors Angular application-review.model.ts and
/// backend applicant_access.py CORRECTION_FIELDS.
enum CorrectionField {
  personalInfo('personal_info', 1),
  photo('photo', 1),
  nid('nid', 1),
  contact('contact', 1),
  address('address', 1),
  properties('properties', 2),
  documents('documents', 2),
  nominees('nominees', 3),
  urgentContact('urgent_contact', 3),
  payment('payment', 4),
  signature('signature', 5);

  const CorrectionField(this.apiValue, this.step);

  final String apiValue;

  /// Registration wizard step (1-based) where the section is edited.
  final int step;

  /// Unknown keys (a newer backend) are dropped rather than shown raw.
  static List<CorrectionField> listFromApi(Object? raw) => [
        if (raw is List)
          for (final key in raw)
            for (final field in values)
              if (field.apiValue == key) field,
      ];
}

/// Lowest wizard step holding any flagged section; null when none is flagged.
int? firstStepToCorrect(List<CorrectionField> fields) =>
    fields.isEmpty ? null : fields.map((f) => f.step).reduce((a, b) => a < b ? a : b);

enum ReviewDecision { rejected, approved }

class ApplicationReview extends Equatable {
  const ApplicationReview({
    required this.id,
    required this.round,
    required this.decision,
    required this.createdAt,
    this.reason,
    this.correctionFields = const [],
  });

  factory ApplicationReview.fromApi(Map<dynamic, dynamic> api) => ApplicationReview(
        id: api['id'].toString(),
        round: (api['round'] as num?)?.toInt() ?? 0,
        decision: api['decision'] == 'approved' ? ReviewDecision.approved : ReviewDecision.rejected,
        reason: api['reason'] as String?,
        correctionFields: CorrectionField.listFromApi(api['correction_fields']),
        createdAt: DateTime.tryParse('${api['created_at']}'),
      );

  final String id;
  final int round;
  final ReviewDecision decision;
  final String? reason;
  final List<CorrectionField> correctionFields;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, round, decision, reason, correctionFields, createdAt];
}

/// Why the application came back, shown above the wizard while correcting it.
class CorrectionContext extends Equatable {
  const CorrectionContext({this.reason, this.fields = const [], this.round = 1});

  final String? reason;
  final List<CorrectionField> fields;
  final int round;

  Set<int> get steps => {for (final f in fields) f.step};

  @override
  List<Object?> get props => [reason, fields, round];
}
