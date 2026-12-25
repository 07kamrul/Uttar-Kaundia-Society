import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/layout/responsive.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/phone_display.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/domain/membership_entities.dart' show MembershipEvent;
import '../../../governance/pages/governance_labels.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../../governance/pages/membership_labels.dart';
import '../../domain/console_entities.dart';

/// Audit rows that repeat a step the application itself already lists.
const _repeatedSteps = {
  'membership_application.submitted': 'submitted',
  'membership_application.approved': 'reviewed_approved',
  'membership_application.rejected': 'reviewed_rejected',
};

/// The history with each step once: the server sends the application's own
/// steps plus the audit row of the same step.
List<MembershipEvent> applicationSteps(List<MembershipEvent> timeline) {
  final codes = {for (final e in timeline) e.event};
  return [
    for (final e in timeline)
      if (!codes.contains(_repeatedSteps[e.event])) e,
  ];
}

/// One application of the review queue: who applied, how far it is, the
/// decision buttons and, on demand, the details with the history.
class MembershipApplicationCard extends StatefulWidget {
  const MembershipApplicationCard({
    super.key,
    required this.app,
    required this.isBusy,
    required this.isLocked,
    required this.onStart,
    required this.onApprove,
    required this.onReject,
    required this.onLetter,
  });

  final MembershipApplication app;

  /// An action for this application is running.
  final bool isBusy;

  /// No button works: something is being saved or the list is being read.
  final bool isLocked;
  final VoidCallback onStart;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onLetter;

  @override
  State<MembershipApplicationCard> createState() => _MembershipApplicationCardState();
}

class _MembershipApplicationCardState extends State<MembershipApplicationCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final app = widget.app;
    final sla = app.slaState;
    final days = app.slaDaysRemaining;
    return Card(
      key: app.isOverdue ? Key('maOverdue_${app.id}') : null,
      margin: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 6),
      shape: app.isOverdue
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: theme.colorScheme.error, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.fullName, style: theme.textTheme.titleMedium),
            Text('${l.membershipReviewNo}: ${bnNumber(app.applicationNo, locale: l.localeName)}',
                style: theme.textTheme.bodySmall),
            PhoneDisplay(app.mobile, compact: true),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              GovBadge(membershipTone(app.status), applicationStatusText(l, app.status)),
              if (sla != null)
                GovBadge(
                  slaTone(sla),
                  days == null
                      ? slaLabel(l, sla)
                      : l.govSlaDays(slaLabel(l, sla), bnNumber(days, locale: l.localeName)),
                ),
            ]),
            if ((app.rejectionReason ?? '').isNotEmpty)
              DetailRow(label: l.membershipGovRejectionReason, value: app.rejectionReason!),
            if (app.isOpen) ...[const SizedBox(height: 10), _decisions(l)],
            TextButton.icon(
              key: Key('maDetails_${app.id}'),
              onPressed: () => setState(() => _open = !_open),
              icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
              label: Text(l.membershipReviewDetails),
            ),
            if (_open) ..._details(l),
          ],
        ),
      ),
    );
  }

  Widget _decisions(AppLocalizations l) {
    final app = widget.app;
    VoidCallback? when(VoidCallback action) => widget.isLocked ? null : action;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (app.status == 'received')
          AppButton(
            key: Key('maStart_${app.id}'),
            label: l.membershipReviewStartReview,
            variant: AppButtonVariant.secondary,
            loading: widget.isBusy,
            onPressed: when(widget.onStart),
          ),
        if (app.status == 'under_review')
          AppButton(
            key: Key('maApprove_${app.id}'),
            label: l.membershipReviewApprove,
            icon: Icons.check,
            loading: widget.isBusy,
            onPressed: when(widget.onApprove),
          ),
        AppButton(
          key: Key('maReject_${app.id}'),
          label: l.membershipReviewReject,
          variant: AppButtonVariant.danger,
          icon: Icons.close,
          onPressed: when(widget.onReject),
        ),
      ],
    );
  }

  List<Widget> _details(AppLocalizations l) {
    final app = widget.app;
    String provided(bool has) => has ? l.membershipReviewDocumentProvided : l.adminSubmissionDetailNotProvided;
    return [
      DetailRow(label: l.membershipReviewFather, value: app.fatherName),
      DetailRow(label: l.membershipReviewMother, value: app.motherName),
      DetailRow(label: l.membershipReviewEmail, value: app.email),
      DetailRow(
        label: l.membershipReviewOwnership,
        value: app.ownershipType.isEmpty ? '' : ownershipText(l, app.ownershipType),
      ),
      DetailRow(label: l.applicationFieldsAddress, value: app.address),
      DetailRow(label: l.myDataDocKindsNid, value: provided(app.hasNidDocument)),
      DetailRow(label: l.myDataDocKindsOwnership, value: provided(app.hasOwnershipDocument)),
      const SizedBox(height: 8),
      Text(l.applicationTimelineTitle, style: Theme.of(context).textTheme.titleSmall),
      for (final e in applicationSteps(app.timeline))
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text([
            '${applicationEventText(l, e.event)} — ${govDate(context, e.at)}',
            if ((e.actor ?? '').isNotEmpty) '(${e.actor})',
          ].join(' ')),
        ),
      const SizedBox(height: 12),
      AppButton(
        key: Key('maLetter_${app.id}'),
        label: l.membershipReviewPdf,
        icon: Icons.picture_as_pdf_outlined,
        variant: AppButtonVariant.secondary,
        onPressed: widget.isLocked ? null : widget.onLetter,
      ),
    ];
  }
}
