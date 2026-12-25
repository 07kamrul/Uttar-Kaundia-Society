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

/// Suspension/termination notices with the member's written response.
class MembershipNoticeList extends StatelessWidget {
  const MembershipNoticeList({super.key, required this.actions, required this.state});

  final List<MembershipAction>? actions;
  final ListFormState<MembershipData> state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = actions;
    if (rows == null) return const MembershipListError();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l10n.membershipGovNoticesTitle),
      if (rows.isEmpty) EmptyState(message: l10n.membershipGovEmptyNotices, icon: Icons.check_circle_outline),
      for (final a in rows)
        AppCard(
          title: actionTypeText(l10n, a.type),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GovBadge(membershipTone(a.status), actionStatusText(l10n, a.status)),
            ),
            DetailRow(label: l10n.membershipGovNoticesReason, value: a.reason),
            DetailRow(label: l10n.membershipGovNoticesDeadline, value: govDate(context, a.responseDeadline)),
            if (a.awaitsResponse) _ResponseForm(key: ValueKey('response_${a.id}'), actionId: a.id, state: state),
          ]),
        ),
    ]);
  }
}

class _ResponseForm extends StatefulWidget {
  const _ResponseForm({super.key, required this.actionId, required this.state});

  final int actionId;
  final ListFormState<MembershipData> state;

  @override
  State<_ResponseForm> createState() => _ResponseFormState();
}

class _ResponseFormState extends State<_ResponseForm> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  bool _showResult = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _showResult = true);
    final ok = await context.read<MembershipCubit>().respond(widget.actionId, _text.text.trim());
    if (!mounted) return;
    setState(() => _showResult = !ok);
    if (ok) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 8),
        GovField(
          key: Key('noticeResponse_${widget.actionId}'),
          controller: _text,
          label: l10n.membershipGovNoticesRespond,
          lines: 2,
        ),
        if (_showResult) GovActionError(error: widget.state.actionError, action: GovAction.respond),
        AppButton(
          key: Key('noticeSend_${widget.actionId}'),
          label: l10n.membershipGovNoticesSendResponse,
          icon: Icons.send_outlined,
          expanded: true,
          loading: widget.state.busy,
          onPressed: _send,
        ),
      ]),
    );
  }
}
