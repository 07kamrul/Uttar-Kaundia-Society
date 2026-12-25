import '../../../../core/network/api_exception.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/boundary_review_entities.dart';
import '../../domain/plot_boundary_failure.dart';
import '../bloc/boundary_review_cubit.dart';
import 'boundary_editor_messages.dart';

String queueStatusText(AppLocalizations l, BoundaryQueueStatus status) => switch (status) {
      BoundaryQueueStatus.pending => l.plotMapStatusPending,
      BoundaryQueueStatus.approved => l.plotMapStatusApproved,
      BoundaryQueueStatus.rejected => l.plotMapStatusRejected,
      BoundaryQueueStatus.deleted => l.plotMapStatusDeleted,
    };

StatusKind queueStatusKind(BoundaryQueueStatus status) => switch (status) {
      BoundaryQueueStatus.pending => StatusKind.pending,
      BoundaryQueueStatus.approved => StatusKind.approved,
      BoundaryQueueStatus.rejected => StatusKind.rejected,
      BoundaryQueueStatus.deleted => StatusKind.neutral,
    };

String versionStatusText(AppLocalizations l, VersionStatus status) => switch (status) {
      VersionStatus.pending => l.plotMapStatusPending,
      VersionStatus.approved => l.plotMapStatusApproved,
      VersionStatus.rejected => l.plotMapStatusRejected,
      VersionStatus.superseded => l.plotMapStatusSuperseded,
      VersionStatus.withdrawn => l.plotMapStatusWithdrawn,
    };

/// An unknown kind of change is left out rather than shown as a code.
String? changeTypeText(AppLocalizations l, String type) => switch (type) {
      'create' || 'admin_create' => l.plotBoundariesChangeCreate,
      'edit' || 'admin_edit' => l.plotBoundariesChangeEdit,
      'delete' => l.plotBoundariesChangeDelete,
      _ => null,
    };

String disputeStatusText(AppLocalizations l, DisputeStatus status) => switch (status) {
      DisputeStatus.open => l.plotBoundariesDisputeOpen,
      DisputeStatus.resolved => l.plotBoundariesDisputeResolved,
      DisputeStatus.dismissed => l.plotBoundariesDisputeDismissed,
    };

StatusKind disputeStatusKind(DisputeStatus status) => switch (status) {
      DisputeStatus.open => StatusKind.pending,
      DisputeStatus.resolved => StatusKind.approved,
      DisputeStatus.dismissed => StatusKind.neutral,
    };

String reviewDoneText(AppLocalizations l, BoundaryReviewDone done) => switch (done) {
      BoundaryReviewDone.approved => l.plotBoundariesApproved,
      BoundaryReviewDone.rejected => l.plotBoundariesRejected,
      BoundaryReviewDone.deleted => l.plotBoundariesDeleted,
      BoundaryReviewDone.saved => l.plotBoundariesSaved,
      BoundaryReviewDone.disputeClosed => l.plotBoundariesDisputeClosed,
    };

/// Why a decision or a save failed, in words the committee can act on.
String reviewErrorText(AppLocalizations l, Object error) {
  if (error is! ApiException) return l.plotBoundariesActionFailed;
  switch (error.errorCode) {
    case 'NOT_PENDING' || 'BOUNDARY_DELETED' || 'ALREADY_DELETED' || 'ALREADY_RESOLVED':
      return l.plotBoundariesAlreadyDecided;
    case 'OVERLAP_CONFIRMATION_REQUIRED':
      return l.plotBoundariesOverlapConfirm;
    case 'PROPERTY_NOT_OWNED' || 'NOT_YOUR_PROPERTY':
      return l.plotBoundariesWrongProperty;
  }
  if (error.statusCode == 403) return l.plotBoundariesForbidden;
  if (error.statusCode == 404) return l.plotBoundariesNotFound;
  final kind = plotBoundaryFailureKindOf(error);
  return kind == PlotBoundaryFailureKind.other ? l.plotBoundariesActionFailed : boundaryFailureMessage(kind, l);
}
