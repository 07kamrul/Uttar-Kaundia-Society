import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/router/guards.dart' show applicantEdit;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/applicant_application.dart';
import 'correction_banner.dart' show correctionFieldLabel;

/// Current state of the application and, when it was returned, what to fix.
class ApplicationStatusCard extends StatelessWidget {
  const ApplicationStatusCard({super.key, required this.app});

  final ApplicantApplication app;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (kind, label) = switch (app.status) {
      SubmissionStatus.approved => (StatusKind.approved, l10n.applicationStatusApproved),
      SubmissionStatus.rejected => (StatusKind.rejected, l10n.applicationStatusRejected),
      _ => (StatusKind.pending, l10n.applicationStatusPending),
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(kind: kind, label: label),
          const SizedBox(height: 12),
          ...switch (applicationView(app)) {
            ApplicationView.needsCorrection => _correction(context, l10n),
            ApplicationView.resubmitted =>
              _message(context, l10n.applicationStatusUnderReviewTitle, l10n.applicationStatusUnderReviewBody),
            ApplicationView.underReview =>
              _message(context, l10n.applicationStatusReviewingTitle, l10n.applicationStatusReviewingBody),
          },
        ],
      ),
    );
  }

  List<Widget> _message(BuildContext context, String title, String body) => [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(body),
      ];

  List<Widget> _correction(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final reason = app.rejectionReason;
    return [
      Text(l10n.applicationStatusNeedsCorrection, style: theme.textTheme.titleMedium),
      if (reason != null && reason.isNotEmpty) ...[
        const SizedBox(height: 10),
        Text(l10n.applicationStatusReasonLabel, style: theme.textTheme.labelLarge),
        Text(reason),
      ],
      if (app.correctionFields.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l10n.applicationEditFixThese, style: theme.textTheme.labelLarge),
        for (final field in app.correctionFields)
          Padding(
            key: Key('fixItem_${field.apiValue}'),
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(Icons.radio_button_unchecked, size: 18, color: theme.colorScheme.error),
                const SizedBox(width: 8),
                Expanded(child: Text(correctionFieldLabel(l10n, field))),
              ],
            ),
          ),
      ],
      const SizedBox(height: 16),
      AppButton(
        key: const Key('startCorrection'),
        label: l10n.applicationStatusCorrectCta,
        icon: Icons.edit_outlined,
        expanded: true,
        onPressed: () => context.go(applicantEdit),
      ),
    ];
  }
}
