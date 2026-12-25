import 'package:flutter/material.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/domain/election_admin_entities.dart';
import '../../../governance/pages/governance_labels.dart';
import '../../../governance/pages/governance_widgets.dart' show GovBadge, GovCard;
import '../../../governance/pages/post_counts_card.dart';
import '../../../member/presentation/widgets/member_ui.dart' show Gutter;
import '../bloc/elections_admin_cubits.dart';
import 'election_stage_card.dart';
import 'membership_governance_widgets.dart' show GovernanceError, memberReference;
import 'row_decision_view.dart';

/// One election: its stage, nominations, votes per post and complaints.
class ElectionAdminDetailView extends StatelessWidget {
  const ElectionAdminDetailView({super.key, required this.onBack, required this.openFile});

  final VoidCallback onBack;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return RowDecisionView<ElectionDetailCubit, ElectionAdminDetail>(
      header: [
        Gutter(
          vertical: 6,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('electionBack'),
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: Text(l.electionsAdminListTitle),
            ),
          ),
        ),
      ],
      builder: (context, cubit, detail) => [
        ElectionStageCard(detail: detail, cubit: cubit, openFile: openFile),
        if (detail.nominations.isNotEmpty)
          GovCard(
            title: l.electionsAdminNominationsTitle,
            icon: Icons.person_add_alt_outlined,
            children: [for (final n in detail.nominations) _NominationRow(n, detail: detail, cubit: cubit)],
          ),
        if (detail.counts.isNotEmpty)
          PostCountsCard(
            title: l.electionsAdminCountsTitle,
            results: detail.counts,
            postLabel: (key) => electionPostLabel(l, key),
            candidateName: (c) => detail.nameOf(c.memberId) ?? memberReference(l, null, c.memberId),
            leadingLabel: l.electionsAdminLeading,
          ),
        GovCard(
          title: l.electionsAdminComplaintsTitle,
          icon: Icons.shield_outlined,
          children: [
            if (detail.complaints.isEmpty) Text(l.electionsAdminEmptyComplaints),
            for (final c in detail.complaints) _ComplaintRow(c, cubit: cubit),
          ],
        ),
      ],
    );
  }
}

class _NominationRow extends StatelessWidget {
  const _NominationRow(this.nomination, {required this.detail, required this.cubit});

  final AdminNomination nomination;
  final ElectionAdminDetail detail;
  final ElectionDetailCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final n = nomination;
    final error = cubit.errorOf(ElectionDetailCubit.nominationRow(n.id));
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(n.memberName ?? memberReference(l, null, n.memberId), style: text.titleSmall),
        BadgeRow(
            label: electionPostLabel(l, n.postKey), tone: nominationTone(n.status), value: nominationLabel(l, n.status)),
        if ((n.statement ?? '').isNotEmpty) Text(n.statement!),
        if (error != null) GovernanceError(apiErrorMessage(l, error)),
        if (detail.canDecideNominations)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              if (n.status != 'approved') _button(l.electionsAdminApprove, approve: true),
              if (n.status != 'rejected') _button(l.electionsAdminReject, approve: false),
            ]),
          ),
      ]),
    );
  }

  /// No question first: this can be changed until nominations close.
  Widget _button(String label, {required bool approve}) => AppButton(
        key: Key('nomination${approve ? 'Approve' : 'Reject'}_${nomination.id}'),
        label: label,
        icon: approve ? Icons.check : Icons.close,
        variant: approve ? AppButtonVariant.primary : AppButtonVariant.secondary,
        onPressed: cubit.isLocked ? null : () => cubit.decideNomination(nomination.id, approve: approve),
      );
}

class _ComplaintRow extends StatelessWidget {
  const _ComplaintRow(this.complaint, {required this.cubit});

  final ElectionComplaint complaint;
  final ElectionDetailCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = complaint;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(c.subject, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        GovBadge(complaintTone(c.status), complaintStatusLabel(l, c.status)),
        const SizedBox(height: 4),
        Text(c.details),
        if ((c.against ?? '').isNotEmpty) DetailRow(label: l.electionsAdminAgainst, value: c.against!),
        if ((c.resolution ?? '').isNotEmpty) DetailRow(label: l.electionsAdminResolution, value: c.resolution!),
        if (c.isOpen)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              _button(context, l, l.electionsAdminResolve, uphold: true),
              _button(context, l, l.electionsAdminReject, uphold: false),
            ]),
          ),
      ]),
    );
  }

  Widget _button(BuildContext context, AppLocalizations l, String label, {required bool uphold}) => AppButton(
        key: Key('electionComplaint${uphold ? 'Resolve' : 'Reject'}_${complaint.id}'),
        label: label,
        icon: uphold ? Icons.task_alt : Icons.close,
        variant: AppButtonVariant.secondary,
        onPressed: cubit.isLocked
            ? null
            : () => askDecisionText(
                  context,
                  action: label,
                  label: l.electionsAdminResolution,
                  warning: l.electionsAdminDecisionWarning,
                  send: (text) => cubit.decideComplaint(complaint.id, uphold: uphold, resolution: text),
                ),
      );
}
