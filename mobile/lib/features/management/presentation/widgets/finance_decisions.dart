import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../domain/finance_entities.dart';
import '../../domain/finance_rules.dart';
import '../bloc/bloc_actions.dart';
import '../bloc/finance_bloc.dart';
import 'management_page_kit.dart';
import 'management_widgets.dart';
import 'reason_request_dialog.dart';

/// The steps open for a ledger row. Every decision about money is asked for
/// first; the server has the last word on who may take it.
class FinanceTxnActions extends StatelessWidget {
  const FinanceTxnActions({
    super.key,
    required this.txn,
    required this.bloc,
    required this.isBusy,
    required this.canSecondApprove,
    required this.onEdit,
    required this.now,
  });

  final FinanceTransaction txn;
  final FinanceBloc bloc;
  final bool isBusy;
  final bool canSecondApprove;
  final VoidCallback onEdit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final needsReceipt = (txn.canBeApproved || txn.awaitsSecondApproval) && txn.lacksReceipt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (needsReceipt)
          ManagementCallout(
            message: l10n.adminFinanceManagementModalsApproveReceiptRequired,
            icon: Icons.receipt_long_outlined,
          ),
        if (!txn.isEditable(now)) Text(l10n.adminFinanceManagementLedgerEditWindowClosed),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: _buttons(context, l10n),
        ),
      ],
    );
  }

  List<Widget> _buttons(BuildContext context, AppLocalizations l10n) => [
        DangerTextButton(
          key: Key('financeDelete_${txn.id}'),
          label: l10n.commonDelete,
          icon: Icons.delete_outline,
          onPressed: isBusy ? null : () => _delete(context),
        ),
        if (txn.isEditable(now))
          _button('Edit', l10n.commonEdit, Icons.edit_outlined, AppButtonVariant.ghost, onEdit),
        if (txn.status == FinanceStatus.approved)
          _button('Reverse', l10n.adminFinanceManagementActionsReverse, Icons.undo_rounded,
              AppButtonVariant.secondary, () => _reverse(context)),
        if (txn.canBeRejected)
          _button('Reject', l10n.adminFinanceManagementActionsReject, Icons.block, AppButtonVariant.secondary,
              () => _reject(context)),
        if (txn.status == FinanceStatus.draft)
          _button('Submit', l10n.adminFinanceManagementActionsSubmit, Icons.send_outlined,
              AppButtonVariant.secondary, () => _submit(context)),
        if (txn.canBeApproved && !txn.lacksReceipt)
          _button('Approve', l10n.adminFinanceManagementActionsApprove, Icons.check_circle_outline,
              AppButtonVariant.primary, () => _approve(context)),
        if (txn.awaitsSecondApproval && canSecondApprove && !txn.lacksReceipt)
          _button('SecondApprove', l10n.adminFinanceManagementActionsSecondaryApprove, Icons.how_to_reg_outlined,
              AppButtonVariant.primary, () => _secondApprove(context)),
      ];

  Widget _button(String step, String label, IconData icon, AppButtonVariant variant, VoidCallback onPressed) =>
      AppButton(
        key: Key('finance${step}_${txn.id}'),
        label: label,
        icon: icon,
        variant: variant,
        onPressed: isBusy ? null : onPressed,
      );

  String _summary(BuildContext context) =>
      '${txn.description} · ${taka(txn.amount, locale: govLang(context))}';

  Future<void> _submit(BuildContext context) =>
      _send(context, (done) => FinanceDraftSubmitted(txn: txn, completer: done));

  Future<void> _approve(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final note = l10n.adminFinanceManagementModalsApproveTwoPerson;
    final isSure = await confirmDialog(
      context,
      title: l10n.adminFinanceManagementModalsApproveTitle,
      message: '${_summary(context)}\n\n$note',
      confirmLabel: l10n.adminFinanceManagementModalsApproveConfirm,
    );
    if (!isSure || !context.mounted) return;
    await _send(context, (done) => FinanceApproved(txn: txn, completer: done), statusCode: 403, reason: note);
  }

  Future<void> _secondApprove(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final note = l10n.adminFinanceManagementErrorsSecondApproverSame;
    final isSure = await confirmDialog(
      context,
      title: l10n.adminFinanceManagementActionsSecondaryApprove,
      message: '${_summary(context)}\n\n$note',
      confirmLabel: l10n.adminFinanceManagementActionsSecondaryApprove,
    );
    if (!isSure || !context.mounted) return;
    await _send(context, (done) => FinanceSecondApproved(txn: txn, completer: done), statusCode: 409, reason: note);
  }

  /// Shows [reason] instead of the general text when the server answers
  /// [statusCode], the status it uses for that rule.
  Future<void> _send(
    BuildContext context,
    FinanceEvent Function(Completer<bool> done) event, {
    int? statusCode,
    String? reason,
  }) async {
    final l10n = AppLocalizations.of(context);
    final isDone = await dispatchForBool(bloc, event);
    final error = bloc.state.actionError;
    if (isDone || error == null || !context.mounted) return;
    final isRule = statusCode != null && error is ApiException && error.statusCode == statusCode;
    showAppToast(context, isRule && reason != null ? reason : apiErrorMessage(l10n, error), error: true);
  }

  Future<void> _reject(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _withReason(
      context,
      title: l10n.adminFinanceManagementModalsRejectTitle,
      label: l10n.adminFinanceManagementModalsRejectReason,
      confirm: l10n.adminFinanceManagementModalsRejectConfirm,
      event: (reason, done) => FinanceRejected(txn: txn, reason: reason, completer: done),
    );
  }

  Future<void> _reverse(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _withReason(
      context,
      title: l10n.adminFinanceManagementModalsReverseTitle,
      label: l10n.adminFinanceManagementModalsReverseReason,
      confirm: l10n.adminFinanceManagementModalsReverseConfirm,
      event: (reason, done) => FinanceReversed(txn: txn, reason: reason, completer: done),
    );
  }

  Future<void> _delete(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _withReason(
      context,
      title: l10n.adminFinanceManagementModalsDeleteTitle,
      label: l10n.adminFinanceManagementModalsDeleteReason,
      confirm: l10n.adminFinanceManagementModalsDeleteConfirm,
      event: (reason, done) => FinanceDeleted(txn: txn, reason: reason, completer: done),
    );
  }

  Future<void> _withReason(
    BuildContext context, {
    required String title,
    required String label,
    required String confirm,
    required FinanceEvent Function(String reason, Completer<bool> done) event,
  }) =>
      showReasonRequestDialog(
        context,
        title: title,
        label: label,
        confirmLabel: confirm,
        summary: _summary(context),
        requiredMessage: AppLocalizations.of(context).adminFinanceManagementErrorsReasonRequired,
        send: (reason) async {
          final isDone = await dispatchForBool(bloc, (done) => event(reason, done));
          return isDone ? null : bloc.state.actionError ?? const _NotSent();
        },
      );
}

/// Another action was still running, so nothing was sent.
class _NotSent implements Exception {
  const _NotSent();
}
