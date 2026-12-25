import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../domain/membership_entities.dart';
import '../presentation/governance_errors.dart';
import '../presentation/list_form_cubit.dart';
import '../presentation/membership_cubit.dart';
import 'governance_widgets.dart';
import 'membership_labels.dart';
import 'membership_page.dart' show MembershipListError;

class MembershipAppealForm extends StatefulWidget {
  const MembershipAppealForm({super.key, required this.state, required this.data, this.initialTarget});

  final ListFormState<MembershipData> state;
  final MembershipData data;
  final AppealTarget? initialTarget;

  @override
  State<MembershipAppealForm> createState() => _MembershipAppealFormState();
}

class _MembershipAppealFormState extends State<MembershipAppealForm> {
  final _form = GlobalKey<FormState>();
  final _grounds = TextEditingController();
  late AppealTarget? _target = widget.initialTarget;
  bool _showResult = false;
  int _round = 0;

  @override
  void dispose() {
    _grounds.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _showResult = true);
    final ok = await context.read<MembershipCubit>().appeal(_target!, _grounds.text.trim());
    if (!ok || !mounted) return;
    _grounds.clear();
    setState(() {
      _target = null;
      _round++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final targets = <AppealTarget, String>{
      for (final a in widget.data.appealableApplications) AppealTarget.application(a.id): a.applicationNo,
      for (final a in widget.data.appealableActions)
        AppealTarget.action(a.id): '${l10n.membershipGovActionNo} #${govNumber(context, a.id)}',
    };
    return GovCard(
      title: l10n.membershipGovAppealsFile,
      hint: l10n.membershipGovAppealsWindowNote,
      icon: Icons.gavel_outlined,
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            DropdownButtonFormField<AppealTarget>(
              key: ValueKey('appealTarget_$_round'),
              initialValue: targets.containsKey(_target) ? _target : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.membershipGovAppealsTarget),
              hint: Text(l10n.membershipGovAppealsSelectTarget),
              items: [for (final t in targets.entries) DropdownMenuItem(value: t.key, child: Text(t.value))],
              validator: (v) => v == null ? l10n.govFieldRequired : null,
              onChanged: (v) => setState(() => _target = v),
            ),
            const SizedBox(height: 12),
            GovField(
              key: const Key('appealGrounds'),
              controller: _grounds,
              label: l10n.membershipGovAppealsGrounds,
              lines: 3,
            ),
            if (_showResult) GovActionError(error: widget.state.actionError, action: GovAction.appeal),
            AppButton(
              key: const Key('appealSubmit'),
              label: l10n.membershipGovAppealsSubmit,
              icon: Icons.send_outlined,
              expanded: true,
              loading: widget.state.busy,
              onPressed: _submit,
            ),
          ]),
        ),
      ],
    );
  }
}

class MembershipAppealList extends StatelessWidget {
  const MembershipAppealList({super.key, required this.appeals});

  final List<MembershipAppeal>? appeals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = appeals;
    if (rows == null) return const MembershipListError();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l10n.membershipGovMyAppeals),
      if (rows.isEmpty) EmptyState(message: l10n.membershipGovEmptyAppeals, icon: Icons.gavel_outlined),
      for (final a in rows)
        AppCard(
          title: '#${govNumber(context, a.id)}',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GovBadge(membershipTone(a.status), appealStatusText(l10n, a.status)),
            DetailRow(label: l10n.membershipGovAppealsWindow, value: govDate(context, a.windowExpiresAt)),
            DetailRow(label: l10n.membershipGovAppealsDecision, value: a.decision ?? ''),
          ]),
        ),
    ]);
  }
}
