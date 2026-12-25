import 'package:flutter/material.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attachment_viewer.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/verification_row.dart';
import '../bloc/verification_queue_cubit.dart';
import '../verification_texts.dart';
import 'management_page_kit.dart';
import 'management_widgets.dart';
import 'verification_decisions.dart';
import 'verification_facts.dart';
import 'verification_review_sheet.dart';

/// One payment of the queue, with its decisions.
class VerificationCard extends StatelessWidget {
  VerificationCard({
    required this.row,
    required this.state,
    required this.selectable,
    required this.decisions,
  }) : super(key: _key(row, 'Card'));

  final VerificationRow row;
  final VerificationQueueState state;
  final bool selectable;
  final VerificationDecisions decisions;

  static Key _key(VerificationRow row, String part) {
    final prefix = switch (row.kind) {
      VerificationKind.installment => 'installment',
      VerificationKind.costShare => 'costShare',
      VerificationKind.otherFee => 'otherFee',
    };
    return Key('$prefix${part}_${row.idRef ?? row.id}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final note = row.note;
    return ManagementRecordCard(
      leading: ManagementAvatar(name: row.memberName ?? '?'),
      title: verificationMember(row),
      subtitle: verificationHeadline(l10n, row),
      actions: _actions(context, l10n),
      children: [
        if (selectable && row.isPending) _select(context, l10n),
        if (!row.isPending)
          Align(
            alignment: Alignment.centerLeft,
            child: FitBadge(
              child: StatusBadge(
                kind: row.status == SubmissionStatus.approved ? StatusKind.approved : StatusKind.rejected,
                label: verificationStatusText(l10n, row.status),
              ),
            ),
          ),
        VerificationFacts(row: row),
        InfoRow(
          label: l10n.adminPaymentVerificationsProof,
          value: l10n.adminPaymentVerificationsNoProof,
          valueWidget: row.proofUrl == null ? null : _proofLink(context, l10n),
        ),
        if (note != null) InfoRow(label: l10n.adminPaymentVerificationsDrawerMemberNote, value: note),
        if (row.rejectionReason case final reason?) VerificationRejection(reason: reason),
      ],
    );
  }

  Widget _select(BuildContext context, AppLocalizations l10n) => Row(
        children: [
          Checkbox(
            key: row.kind == VerificationKind.installment ? Key('bulkSelect_${row.id}') : _key(row, 'Select'),
            semanticLabel: '${l10n.bulkSelectRow}: ${verificationMember(row)}',
            value: state.selection.containsKey(row.key),
            onChanged: state.isDeciding ? null : (_) => decisions.cubit.toggle(row),
          ),
          Expanded(child: Text(l10n.bulkSelectRow)),
        ],
      );

  Widget _proofLink(BuildContext context, AppLocalizations l10n) => Align(
        alignment: Alignment.centerLeft,
        child: AppButton(
          label: l10n.adminPaymentVerificationsViewProof,
          icon: Icons.receipt_long_outlined,
          variant: AppButtonVariant.ghost,
          onPressed: () => showAttachmentViewer(
            context,
            rawPathOrUrl: row.proofUrl ?? '',
            title: l10n.adminPaymentVerificationsDrawerProof,
          ),
        ),
      );

  List<Widget> _actions(BuildContext context, AppLocalizations l10n) {
    final sending = state.busyKey == row.key;
    return [
      AppButton(
        key: _key(row, 'Review'),
        label: row.isPending ? l10n.adminPaymentVerificationsReview : l10n.adminPaymentVerificationsDetails,
        icon: Icons.fact_check_outlined,
        variant: AppButtonVariant.secondary,
        onPressed: sending ? null : () => showVerificationReview(context, row, decisions),
      ),
      if (row.isPending) ...[
        AppButton(
          key: _key(row, 'Reject'),
          label: l10n.adminPaymentVerificationsReject,
          icon: Icons.close,
          variant: AppButtonVariant.danger,
          onPressed: state.isDeciding ? null : () => decisions.reject(context, row),
        ),
        AppButton(
          key: _key(row, 'Approve'),
          label: l10n.adminPaymentVerificationsApprove,
          icon: Icons.check,
          loading: sending,
          onPressed: state.isDeciding ? null : () => _approve(context),
        ),
      ],
    ];
  }

  Future<void> _approve(BuildContext context) async {
    // The card may be gone when the answer comes, so the page is asked first.
    final page = context.findAncestorStateOfType<ScaffoldState>()?.context ?? context;
    if (!await decisions.confirmApproval(context, row)) return;
    final error = await decisions.cubit.approve(row);
    if (error != null && page.mounted) {
      showAppToast(page, apiErrorMessage(AppLocalizations.of(page), error), error: true);
    }
  }
}
