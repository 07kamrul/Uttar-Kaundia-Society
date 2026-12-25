import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/validation/bd_input.dart' show toAsciiDigits;
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../domain/membership_entities.dart';
import '../presentation/governance_errors.dart';
import '../presentation/list_form_cubit.dart';
import '../presentation/membership_cubit.dart';
import 'governance_widgets.dart';
import 'membership_labels.dart';
import 'membership_page.dart' show MembershipListError;

const _waiverTypes = ['waiver', 'installment'];

class MembershipWaiverForm extends StatefulWidget {
  const MembershipWaiverForm({super.key, required this.state});

  final ListFormState<MembershipData> state;

  @override
  State<MembershipWaiverForm> createState() => _MembershipWaiverFormState();
}

class _MembershipWaiverFormState extends State<MembershipWaiverForm> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  final _months = TextEditingController();
  String _type = _waiverTypes.first;
  bool _showResult = false;

  @override
  void dispose() {
    _reason.dispose();
    _months.dispose();
    super.dispose();
  }

  int? get _monthCount => int.tryParse(toAsciiDigits(_months.text.trim()));

  String? _validateMonths(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    return (_monthCount ?? 0) >= 1 ? null : AppLocalizations.of(context).registrationSubmitReasonsInvalid;
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _showResult = true);
    final ok = await context
        .read<MembershipCubit>()
        .applyWaiver(type: _type, reason: _reason.text.trim(), months: _monthCount);
    if (!ok || !mounted) return;
    _reason.clear();
    _months.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GovCard(
      title: l10n.membershipGovWaiversApply,
      icon: Icons.savings_outlined,
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            DropdownButtonFormField<String>(
              key: const Key('waiverType'),
              initialValue: _type,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.membershipGovWaiversType),
              items: [
                for (final t in _waiverTypes) DropdownMenuItem(value: t, child: Text(waiverTypeText(l10n, t))),
              ],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 12),
            GovField(
              key: const Key('waiverReason'),
              controller: _reason,
              label: l10n.membershipGovWaiversReason,
              lines: 3,
              validator: (v) => (v ?? '').trim().isEmpty ? l10n.membershipGovWaiversReasonRequired : null,
            ),
            GovField(
              key: const Key('waiverMonths'),
              controller: _months,
              label: l10n.membershipGovWaiversMonths,
              keyboardType: TextInputType.number,
              validator: _validateMonths,
            ),
            if (_showResult) GovActionError(error: widget.state.actionError, action: GovAction.other),
            AppButton(
              key: const Key('waiverSubmit'),
              label: l10n.membershipGovWaiversSubmit,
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

class MembershipWaiverList extends StatelessWidget {
  const MembershipWaiverList({super.key, required this.waivers});

  final List<FeeWaiver>? waivers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = waivers;
    if (rows == null) return const MembershipListError();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l10n.membershipGovMyWaivers),
      if (rows.isEmpty) EmptyState(message: l10n.membershipGovEmptyWaivers, icon: Icons.savings_outlined),
      for (final w in rows)
        AppCard(
          title: waiverTypeText(l10n, w.type),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GovBadge(membershipTone(w.status), waiverStatusText(l10n, w.status)),
            const SizedBox(height: 8),
            Text(w.reason),
            if (w.months != null)
              DetailRow(label: l10n.membershipGovWaiversMonths, value: govNumber(context, w.months!)),
            DetailRow(label: l10n.membershipGovWaiversNote, value: w.decisionNote ?? ''),
          ]),
        ),
    ]);
  }
}
