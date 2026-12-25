import '../../../l10n/app_localizations.dart';
import '../domain/membership_entities.dart';
import 'governance_labels.dart';

/// Labels for the membership codes the server returns. An unknown code gets a
/// dash, never the raw code.
const _unknown = '—';

String applicationStatusText(AppLocalizations l, String s) => switch (s) {
      'received' => l.membershipGovStatusesReceived,
      'under_review' => l.membershipGovStatusesUnderReview,
      'approved' => l.membershipGovStatusesApproved,
      'rejected' => l.membershipGovStatusesRejected,
      _ => _unknown,
    };

String applicationEventText(AppLocalizations l, String e) => switch (e) {
      'submitted' || 'membership_application.submitted' => l.membershipGovEventsSubmitted,
      'membership_application.documents_uploaded' => l.membershipGovEventsDocumentsUploaded,
      'membership_application.start_review' => l.membershipGovEventsMembershipApplicationStartReview,
      'reviewed_approved' || 'membership_application.approved' => l.membershipGovEventsReviewedApproved,
      'reviewed_rejected' || 'membership_application.rejected' => l.membershipGovEventsReviewedRejected,
      _ => l.govComplaintEventOther,
    };

String appealStatusText(AppLocalizations l, String s) => switch (s) {
      'submitted' => l.membershipGovAppealStatusesSubmitted,
      'under_review' => l.membershipGovAppealStatusesUnderReview,
      'upheld' => l.membershipGovAppealStatusesUpheld,
      'overturned' => l.membershipGovAppealStatusesOverturned,
      _ => _unknown,
    };

String waiverTypeText(AppLocalizations l, String t) => switch (t) {
      'waiver' => l.membershipGovWaiversTypewaiver,
      'installment' => l.membershipGovWaiversTypeinstallment,
      _ => _unknown,
    };

String waiverStatusText(AppLocalizations l, String s) => switch (s) {
      'pending' => l.membershipGovWaiverStatusesPending,
      'approved' => l.membershipGovWaiverStatusesApproved,
      'rejected' => l.membershipGovWaiverStatusesRejected,
      _ => _unknown,
    };

String actionTypeText(AppLocalizations l, String t) => switch (t) {
      'suspend' || 'suspension' => l.membershipGovNoticesTypesuspend,
      'terminate' || 'termination' => l.membershipGovNoticesTypeterminate,
      _ => _unknown,
    };

String actionStatusText(AppLocalizations l, String s) => switch (s) {
      'draft' => l.membershipGovActionStatusesDraft,
      'noticed' => l.membershipGovActionStatusesNoticed,
      'awaiting_response' => l.membershipGovActionStatusesAwaitingResponse,
      'decided' => l.membershipGovActionStatusesDecided,
      'cancelled' => l.membershipGovActionStatusesCancelled,
      _ => _unknown,
    };

String correctionStatusText(AppLocalizations l, String s) => switch (s) {
      'pending' => l.myDataStatusesPending,
      'applied' => l.myDataStatusesApplied,
      'rejected' => l.myDataStatusesRejected,
      _ => _unknown,
    };

/// Same tones as the Angular statusTone().
GovTone membershipTone(String s) => switch (s) {
      'approved' || 'upheld' || 'applied' => GovTone.good,
      'rejected' || 'overturned' || 'decided' => GovTone.bad,
      'under_review' || 'noticed' || 'awaiting_response' || 'pending' => GovTone.warn,
      _ => GovTone.neutral,
    };

String ownershipText(AppLocalizations l, String o) => switch (o) {
      'owner' => l.membershipGovOwnershipOwner,
      'co_owner' => l.membershipGovOwnershipCoOwner,
      'inheritance' => l.membershipGovOwnershipInheritance,
      'purchased' => l.membershipGovOwnershipPurchased,
      _ => l.membershipGovOwnershipOther,
    };

/// Name of one of the member's own papers. Application papers keep the
/// application number the server puts first ("MA-2026-0004 NID").
String documentLabel(AppLocalizations l, MyDocument d) {
  final applicationNo = d.label.split(' ').first;
  return switch (d.kind) {
    'photo' => l.myDataDocKindsPhoto,
    'receipt' => l.myDataDocKindsReceipt,
    'nid' => '$applicationNo · ${l.myDataDocKindsNid}',
    'ownership' => '$applicationNo · ${l.myDataDocKindsOwnership}',
    _ => d.label,
  };
}
