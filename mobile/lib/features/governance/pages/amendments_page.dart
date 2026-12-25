import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/plain_confirm.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../data/governance_repository.dart';
import '../domain/governance_entities.dart';
import '../presentation/governance_cubits.dart';
import '../presentation/governance_errors.dart';
import '../presentation/list_form_cubit.dart';
import 'amendment_widgets.dart';
import 'governance_widgets.dart';

/// Constitution amendments: propose one, follow or withdraw it, and read the
/// version history.
class AmendmentsPage extends StatelessWidget {
  const AmendmentsPage({super.key, this.repository});

  final GovernanceRepository? repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => AmendmentsCubit(governanceRepo(repository))..load(),
      child: GovPage<AmendmentsCubit, AmendmentsData>(
        title: l10n.govAmendTitle,
        subtitle: l10n.govAmendSubtitle,
        icon: Icons.gavel_outlined,
        builder: (context, data, state) => [
          _ProposeForm(state: state),
          SectionTitle(l10n.govAmendMine),
          if (data.proposals.isEmpty)
            EmptyState(message: l10n.govAmendEmpty, icon: Icons.gavel_outlined)
          else
            for (final p in data.proposals) _ProposalCard(proposal: p, state: state),
          SectionTitle(l10n.govAmendVersionsTitle),
          Gutter(child: Text(l10n.govAmendVersionsHint, style: Theme.of(context).textTheme.bodySmall)),
          if (data.versions.isEmpty)
            EmptyState(message: l10n.govAmendNoVersions, icon: Icons.history_edu_outlined)
          else
            for (final v in data.versions) ConstitutionVersionCard(version: v),
        ],
      ),
    );
  }
}

/// The error belongs to the form only when the form caused it.
class _ProposeForm extends StatefulWidget {
  const _ProposeForm({required this.state});

  final ListFormState<AmendmentsData> state;

  @override
  State<_ProposeForm> createState() => _ProposeFormState();
}

class _ProposeFormState extends State<_ProposeForm> {
  bool _mine = false;

  Future<bool> _submit({
    required String title,
    required String rationale,
    required String proposedText,
    required bool isDissolution,
  }) async {
    setState(() => _mine = true);
    final ok = await context.read<AmendmentsCubit>().propose(
          title: title,
          rationale: rationale,
          proposedText: proposedText,
          isDissolution: isDissolution,
        );
    if (ok && mounted) showAppToast(context, AppLocalizations.of(context).govAmendSubmitDone);
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmendmentProposeForm(
      title: l10n.govAmendProposeTitle,
      hint: l10n.govAmendProposeHint,
      isBusy: widget.state.busy,
      error: _mine ? GovActionError(error: widget.state.actionError, action: GovAction.other) : null,
      onSubmit: _submit,
    );
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.proposal, required this.state});

  final AmendmentProposal proposal;
  final ListFormState<AmendmentsData> state;

  Future<void> _withdraw(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final yes = await showPlainConfirm(
      context,
      title: l10n.govAmendWithdraw,
      consequence: l10n.govAmendWithdrawConfirm,
      action: l10n.govAmendWithdraw,
      destructive: true,
    );
    if (!yes || !context.mounted) return;
    final cubit = context.read<AmendmentsCubit>();
    final ok = await cubit.withdraw(proposal.id);
    if (!context.mounted) return;
    if (ok) {
      showAppToast(context, l10n.govAmendWithdrawDone);
    } else {
      showAppToast(context, govErrorMessage(l10n, cubit.state.actionError ?? '', GovAction.withdraw), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = proposal;
    return AppCard(
      title: p.title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.proposalNo, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        AmendmentBadges(p),
        const SizedBox(height: 8),
        Text(p.proposedText, maxLines: 3, overflow: TextOverflow.ellipsis),
        if (p.decisionNote != null && p.decisionNote!.isNotEmpty)
          DetailRow(label: l10n.govAmendDecisionNote, value: p.decisionNote!),
        if (p.canWithdraw)
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              key: Key('amendWithdraw_${p.id}'),
              label: l10n.govAmendWithdraw,
              variant: AppButtonVariant.ghost,
              loading: state.busy,
              onPressed: () => _withdraw(context),
            ),
          ),
      ]),
    );
  }
}
