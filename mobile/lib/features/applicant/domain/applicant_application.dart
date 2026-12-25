import '../../../core/enums/enums.dart';
import '../../registration/domain/correction_start.dart';
import '../../registration/domain/registration_form.dart';
import 'application_review.dart';

/// The applicant's own application (GET /applicant/application).
class ApplicantApplication {
  const ApplicantApplication({
    required this.id,
    required this.fullName,
    required this.status,
    required this.canEdit,
    required this.form,
    this.rejectionReason,
    this.correctionFields = const [],
    this.reviews = const [],
    this.resubmissionCount = 0,
    this.photoPath,
    this.submittedAt,
    this.resubmittedAt,
  });

  final String id;
  final String fullName;
  final SubmissionStatus status;

  /// True only while the application is returned; resubmitting locks it.
  final bool canEdit;
  final String? rejectionReason;
  final List<CorrectionField> correctionFields;
  final List<ApplicationReview> reviews;
  final int resubmissionCount;
  final String? photoPath;
  final DateTime? submittedAt;

  /// Latest resubmission; the backend does not keep earlier ones.
  final DateTime? resubmittedAt;

  /// Wizard form value; files already on the server are kept by path.
  final RegistrationForm form;
}

/// Null when the application is locked (under review).
CorrectionStart? correctionFrom(ApplicantApplication app) {
  if (!app.canEdit) return null;
  final returns = app.reviews.where((r) => r.decision == ReviewDecision.rejected).length;
  return CorrectionStart(
    form: app.form,
    context: CorrectionContext(
      reason: app.rejectionReason,
      fields: app.correctionFields,
      round: returns == 0 ? 1 : returns,
    ),
  );
}

enum ApplicationView { needsCorrection, resubmitted, underReview }

ApplicationView applicationView(ApplicantApplication app) {
  if (app.canEdit) return ApplicationView.needsCorrection;
  return app.resubmissionCount > 0 ? ApplicationView.resubmitted : ApplicationView.underReview;
}

enum HistoryKind { submitted, returned, resubmitted, approved }

class HistoryEntry {
  const HistoryEntry(this.kind, {this.date, this.reason, this.fields = const [], this.isUpcoming = false});

  final HistoryKind kind;

  /// Null when the backend does not store it.
  final DateTime? date;
  final String? reason;
  final List<CorrectionField> fields;
  final bool isUpcoming;
}

/// Submitted, returned, resubmitted … approved, built only from stored data
/// (Angular application-status.view.ts reviewHistory).
List<HistoryEntry> reviewHistory(ApplicantApplication app) {
  final reviews = [...app.reviews]..sort((a, b) => a.round.compareTo(b.round));
  final returned = reviews.where((r) => r.decision == ReviewDecision.rejected).toList();
  final approved = reviews.where((r) => r.decision == ReviewDecision.approved).toList();
  return [
    HistoryEntry(HistoryKind.submitted, date: app.submittedAt),
    for (var i = 0; i < returned.length; i++) ...[
      HistoryEntry(
        HistoryKind.returned,
        date: returned[i].createdAt,
        reason: returned[i].reason,
        fields: returned[i].correctionFields,
      ),
      if (i < app.resubmissionCount)
        HistoryEntry(
          HistoryKind.resubmitted,
          date: i + 1 == app.resubmissionCount ? app.resubmittedAt : null,
        ),
    ],
    approved.isEmpty
        ? const HistoryEntry(HistoryKind.approved, isUpcoming: true)
        : HistoryEntry(HistoryKind.approved, date: approved.last.createdAt),
  ];
}
