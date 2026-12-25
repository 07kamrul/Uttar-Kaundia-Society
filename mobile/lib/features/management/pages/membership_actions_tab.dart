import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/format/bn_format.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/domain/membership_entities.dart';
import '../../governance/pages/governance_labels.dart' show GovTone;
import '../../governance/pages/governance_widgets.dart';
import '../../governance/pages/membership_labels.dart';
import '../../member/presentation/widgets/member_ui.dart' show NoticeBanner, NoticeTone;
import '../presentation/bloc/membership_governance_cubits.dart';
import '../presentation/widgets/assignee_form.dart' show typedId;
import '../presentation/widgets/management_page_kit.dart' show CardGrid;
import '../presentation/widgets/membership_governance_widgets.dart';

/// The half-written notice. It belongs to the page, so looking up a member in
/// another tab does not lose it.
class NoticeDraft {
  final memberId = TextEditingController();
  final reason = TextEditingController();

  void dispose() {
    memberId.dispose();
    reason.dispose();
  }
}

/// Suspension and termination: write a notice, then close each case.
class ActionsTab extends StatelessWidget {
  const ActionsTab({super.key, required this.draft, required this.nameOf});

  final NoticeDraft draft;

  /// A member's name from the lists on this page, when one knows it.
  final String? Function(int memberId) nameOf;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _NoticeForm(draft: draft, nameOf: nameOf),
      GovernanceTabFrame<MembershipActionsCubit, MembershipAction>(
        title: l.membershipGovernanceActionsTitle,
        subtitle: l.membershipGovernanceActionsListSub,
        emptyText: l.membershipGovernanceEmptyActions,
        rows: (context, cubit, actions) => [
          CardGrid(children: [for (final a in actions) _ActionCard(action: a, cubit: cubit)]),
        ],
      ),
    ]);
  }
}

class _NoticeForm extends StatefulWidget {
  const _NoticeForm({required this.draft, required this.nameOf});

  final NoticeDraft draft;
  final String? Function(int memberId) nameOf;

  @override
  State<_NoticeForm> createState() => _NoticeFormState();
}

class _NoticeFormState extends State<_NoticeForm> {
  final _form = GlobalKey<FormState>();

  Future<void> _send() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final l = AppLocalizations.of(context);
    final draft = widget.draft;
    final id = typedId(draft.memberId.text)!;
    final notice = context.read<SuspensionNoticeCubit>();
    final actions = context.read<MembershipActionsCubit>();
    final yes = await confirmDecision(
      context,
      title: l.membershipGovernanceActionsIssueNotice,
      label: l.membershipGovernanceActionsSendNotice,
      message: l.membershipGovernanceActionsNoticeConfirm(memberReference(l, widget.nameOf(id), id)),
    );
    if (!yes) return;
    // The page (and with it the draft) may be gone when the answer arrives.
    if (!await notice.send(memberId: id, reason: draft.reason.text.trim()) || notice.isClosed) return;
    draft.reason.clear();
    await actions.load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isListBusy = context.select((MembershipActionsCubit c) => c.state.busy);
    return BlocBuilder<SuspensionNoticeCubit, SuspensionNoticeState>(
      builder: (context, state) => Form(
        key: _form,
        child: GovCard(
          title: l.membershipGovernanceActionsIssueNotice,
          hint: l.membershipGovernanceActionsNoticeSub,
          icon: Icons.mail_outline,
          children: [
            GovField(
              key: const Key('noticeMemberId'),
              controller: widget.draft.memberId,
              label: l.membershipGovernanceMemberId,
              keyboardType: TextInputType.number,
              validator: (text) => typedId(text ?? '') == null ? l.govFieldRequired : null,
            ),
            GovField(
              key: const Key('noticeReason'),
              controller: widget.draft.reason,
              label: l.membershipGovernanceActionsReason,
              lines: 3,
            ),
            if (state.error != null) ...[
              GovernanceError(apiErrorMessage(l, state.error!)),
              const SizedBox(height: 12),
            ],
            if (state.outcome != null) ...[_NoticeResult(state.outcome!), const SizedBox(height: 12)],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                key: const Key('noticeSend'),
                label: l.membershipGovernanceActionsSendNotice,
                icon: Icons.send_outlined,
                loading: state.isSending,
                onPressed: isListBusy ? null : _send,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeResult extends StatelessWidget {
  const _NoticeResult(this.outcome);

  final NoticeOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final emailed = outcome == NoticeOutcome.emailed;
    return Semantics(
      liveRegion: true,
      child: NoticeBanner(
        tone: emailed ? NoticeTone.success : NoticeTone.warning,
        margin: EdgeInsets.zero,
        message: noticeOutcomeText(AppLocalizations.of(context), outcome),
      ),
    );
  }
}

String noticeOutcomeText(AppLocalizations l, NoticeOutcome outcome) => outcome == NoticeOutcome.emailed
    ? l.membershipGovernanceActionsNoticeSuccess
    : l.membershipGovernanceActionsNoticeNoEmail;

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action, required this.cubit});

  final MembershipAction action;
  final MembershipActionsCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = action;
    return GovernanceRowCard(
      key: Key('action_${a.id}'),
      heading: a.memberName ?? '',
      number: '#${bnNumber(a.memberId, locale: l.localeName)}',
      tone: a.status == 'draft' ? GovTone.warn : membershipTone(a.status),
      status: actionStatusText(l, a.status),
      facts: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GovBadge(a.isTermination ? GovTone.bad : GovTone.warn, actionTypeText(l, a.type)),
        ),
        DetailRow(label: l.membershipGovernanceActionsReason, value: a.reason),
        DetailRow(label: l.membershipGovNoticesDeadline, value: govDate(context, a.responseDeadline)),
      ],
      error: cubit.row == a.id ? cubit.state.actionError : null,
      actions: [
        if (a.awaitsResponse) ...[
          _button(
            'actionConfirm',
            a.isTermination
                ? l.membershipGovernanceActionsConfirmTerminate
                : l.membershipGovernanceActionsConfirmSuspend,
            () => _carryOut(context),
            variant: AppButtonVariant.danger,
            isMain: true,
          ),
          _button('actionDrop', l.membershipGovernanceActionsDrop, () => _drop(context)),
        ],
        if (a.status == 'draft') ...[
          _button('actionNotice', l.membershipGovernanceActionsMarkNoticed, () => _markNoticed(context),
              variant: AppButtonVariant.primary, isMain: true),
          _button('actionCancel', l.membershipGovernanceActionsCancel, () => _cancel(context)),
        ],
      ],
    );
  }

  Widget _button(String key, String label, VoidCallback onPressed,
      {AppButtonVariant variant = AppButtonVariant.secondary, bool isMain = false}) {
    final state = cubit.state;
    return AppButton(
      key: Key('${key}_${action.id}'),
      label: label,
      variant: variant,
      loading: isMain && state.busy && cubit.row == action.id,
      onPressed: state.busy || state.loading ? null : onPressed,
    );
  }

  Future<void> _carryOut(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final yes = await confirmDecision(
      context,
      label: action.isTermination
          ? l.membershipGovernanceActionsConfirmTerminate
          : l.membershipGovernanceActionsConfirmSuspend,
      message: action.isTermination
          ? l.membershipGovernanceActionsTerminateConfirm
          : l.membershipGovernanceActionsSuspendConfirm,
      destructive: true,
    );
    if (yes) await cubit.confirmAction(action);
  }

  Future<void> _drop(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final yes = await confirmDecision(
      context,
      label: l.membershipGovernanceActionsDrop,
      message: l.membershipGovernanceActionsDropConfirm(_member(l)),
      dismissLabel: l.commonClose,
    );
    if (yes) await cubit.dropAction(action);
  }

  Future<void> _cancel(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final yes = await confirmDecision(
      context,
      label: l.membershipGovernanceActionsCancel,
      message: l.membershipGovernanceActionsCancelConfirm(_member(l)),
      dismissLabel: l.commonClose,
      destructive: true,
    );
    if (yes) await cubit.cancelAction(action);
  }

  Future<void> _markNoticed(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final yes = await confirmDecision(
      context,
      label: l.membershipGovernanceActionsMarkNoticed,
      message: l.membershipGovernanceActionsNoticeConfirm(_member(l)),
    );
    if (!yes) return;
    final outcome = await cubit.markNoticed(action);
    if (outcome == null || !context.mounted) return;
    showAppToast(context, noticeOutcomeText(l, outcome), error: outcome == NoticeOutcome.notEmailed);
  }

  String _member(AppLocalizations l) => memberReference(l, action.memberName, action.memberId);
}
