import 'package:flutter/material.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../../../shared/widgets/download_button.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/domain/election_admin_entities.dart';
import '../../../governance/pages/governance_labels.dart';
import '../../../governance/pages/governance_widgets.dart' show GovBadge, GovCard, govDate, govDateTime, govNumber;
import '../bloc/elections_admin_cubits.dart';
import 'management_widgets.dart' show confirmDialog;
import 'membership_governance_widgets.dart' show GovernanceError;

/// The way of an election; `cancelled` leaves it.
const _stages = ['draft', 'nominations_open', 'nominations_closed', 'voting', 'tabulated', 'confirmed'];

/// Where the election stands, and the one step that can follow.
class ElectionStageCard extends StatelessWidget {
  const ElectionStageCard({super.key, required this.detail, required this.cubit, required this.openFile});

  final ElectionAdminDetail detail;
  final ElectionDetailCubit cubit;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = detail.election;
    final error = cubit.errorOf(ElectionDetailCubit.stageRow);
    return GovCard(
      title: e.title,
      icon: Icons.how_to_vote_outlined,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GovBadge(electionTone(e.status), electionStatusLabel(l, e.status)),
        ),
        const SizedBox(height: 8),
        Text(l.govElectionsNominationWindow(govDate(context, e.nominationStart), govDate(context, e.nominationEnd))),
        Text(l.govElectionsVotingWindow(govDate(context, e.votingStart), govDate(context, e.votingEnd))),
        if (detail.isVoterListFrozen)
          Text(l.electionsAdminEligibleVoters(govNumber(context, detail.eligibleVoters))),
        if (detail.confirmedAt != null) Text(l.electionsAdminConfirmedAt(govDateTime(context, detail.confirmedAt))),
        const SizedBox(height: 8),
        if (e.status == 'cancelled') Text(l.electionsAdminCancelledNote) else _progress(context, l),
        if (error != null) ...[const SizedBox(height: 8), GovernanceError(apiErrorMessage(l, error))],
        ..._hint(context, l),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (detail.nextStep case final step?) _stepButton(context, l, step),
          if (detail.hasResultSheet) _resultSheet(l),
          if (detail.canCancel) _stepButton(context, l, ElectionStep.cancel),
        ]),
      ],
    );
  }

  Widget _progress(BuildContext context, AppLocalizations l) {
    final theme = Theme.of(context);
    final current = _stages.indexOf(detail.status);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.electionsAdminProcessLabel, style: theme.textTheme.titleSmall),
      for (final (i, stage) in _stages.indexed)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Icon(
              i < current
                  ? Icons.check_circle
                  : i == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
              size: 18,
              color: i <= current ? theme.colorScheme.primary : theme.colorScheme.outline,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                electionStatusLabel(l, stage),
                style: i == current ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold) : null,
              ),
            ),
          ]),
        ),
    ]);
  }

  List<Widget> _hint(BuildContext context, AppLocalizations l) {
    final hint = switch (detail.nextStep) {
      ElectionStep.closeNominations => l.electionsAdminCloseNominationsHint,
      ElectionStep.openVoting => l.electionsAdminOpenVotingHint,
      _ => null,
    };
    if (hint == null) return const [];
    return [const SizedBox(height: 8), Text(hint, style: Theme.of(context).textTheme.bodySmall)];
  }

  Widget _resultSheet(AppLocalizations l) => DownloadButton(
        key: const Key('electionResultSheet'),
        label: l.electionsAdminResultSheet,
        fetch: () => cubit.repository.resultSheet(detail.election.id),
        fileName: 'election-result-${detail.election.id}.pdf',
        failedMessage: l.electionsAdminPdfError,
        openFile: openFile,
      );

  Widget _stepButton(BuildContext context, AppLocalizations l, ElectionStep step) {
    final isCancel = step == ElectionStep.cancel;
    final (label, warning, icon) = _texts(l, step);
    final canTake = !cubit.isLocked && (isCancel || detail.isNextStepReady);
    return AppButton(
      key: Key('electionStep_${step.name}'),
      label: label,
      icon: icon,
      variant: isCancel ? AppButtonVariant.secondary : AppButtonVariant.primary,
      loading: !isCancel && cubit.isSaving(ElectionDetailCubit.stageRow),
      onPressed: canTake ? () => _take(context, l, step, label, warning) : null,
    );
  }

  (String, String, IconData) _texts(AppLocalizations l, ElectionStep step) => switch (step) {
        ElectionStep.openNominations => (
            l.electionsAdminOpenNominations,
            l.electionsAdminStepWarning,
            Icons.play_arrow,
          ),
        ElectionStep.closeNominations => (
            l.electionsAdminCloseNominations,
            l.electionsAdminFreezeWarning,
            Icons.lock_outline,
          ),
        ElectionStep.openVoting => (l.electionsAdminOpenVoting, l.electionsAdminStepWarning, Icons.how_to_vote),
        ElectionStep.tabulate => (l.electionsAdminTabulate, l.electionsAdminTabulateWarning, Icons.calculate_outlined),
        ElectionStep.confirm => (l.electionsAdminConfirmResults, l.electionsAdminConfirmWarning, Icons.verified_outlined),
        ElectionStep.cancel => (l.electionsAdminCancel, l.electionsAdminCancelWarning, Icons.cancel_outlined),
      };

  Future<void> _take(
      BuildContext context, AppLocalizations l, ElectionStep step, String label, String warning) async {
    final isCancel = step == ElectionStep.cancel;
    final yes = await confirmDialog(
      context,
      title: label,
      message: warning,
      confirmLabel: label,
      // "Cancel" would mean two opposite things here.
      cancelLabel: isCancel ? l.commonClose : null,
      destructive: isCancel || step == ElectionStep.closeNominations || step == ElectionStep.tabulate,
    );
    if (yes && !cubit.isClosed) await cubit.take(step);
  }
}
