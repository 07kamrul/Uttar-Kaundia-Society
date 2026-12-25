import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../domain/verification_row.dart';
import '../verification_texts.dart';
import 'management_page_kit.dart';
import 'management_widgets.dart';
import 'verification_decisions.dart';
import 'verification_facts.dart';
import 'verification_proof.dart';

/// Everything about one payment, with the decision at the bottom (Angular
/// payment-review-drawer). Closes once the payment is decided.
Future<void> showVerificationReview(
  BuildContext context,
  VerificationRow row,
  VerificationDecisions decisions,
) =>
    showFormSheet<void>(context, builder: (_) => VerificationReviewSheet(row: row, decisions: decisions));

/// What to compare with the statement. An aid only: never sent or stored.
enum _Check { amount, trx, date }

class VerificationReviewSheet extends StatefulWidget {
  const VerificationReviewSheet({required this.row, required this.decisions})
      : super(key: const Key('verificationSheet'));

  final VerificationRow row;
  final VerificationDecisions decisions;

  @override
  State<VerificationReviewSheet> createState() => _VerificationReviewSheetState();
}

class _VerificationReviewSheetState extends State<VerificationReviewSheet> {
  Set<_Check> _checked = const {};
  bool _busy = false;
  Object? _error;

  Future<void> _accept() async {
    if (!await widget.decisions.confirmApproval(context, widget.row) || !mounted || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.decisions.cubit.approve(widget.row);
    if (!mounted) return;
    if (error == null) return Navigator.of(context).pop();
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  Future<void> _reject() async {
    final done = await widget.decisions.reject(context, widget.row);
    if (done && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final row = widget.row;
    return FormSheet(
      title: l10n.adminPaymentVerificationsDrawerTitle,
      subtitle: verificationMember(row),
      icon: Icons.fact_check_outlined,
      actions: [
        if (row.isPending) ...[
          AppButton(
            key: const Key('sheetReject'),
            label: l10n.adminPaymentVerificationsRejectAction,
            variant: AppButtonVariant.danger,
            onPressed: _busy ? null : _reject,
          ),
          AppButton(
            key: const Key('sheetAccept'),
            label: l10n.adminPaymentVerificationsAcceptAction,
            loading: _busy,
            onPressed: _accept,
          ),
        ],
      ],
      children: [
        if (_error case final error?)
          ManagementCallout(message: apiErrorMessage(l10n, error), icon: Icons.error_outline, error: true),
        VerificationProof(url: row.proofUrl),
        VerificationFacts(row: row),
        if (row.isPending) _checklist(context, l10n),
        _items(context, l10n),
        if (row.note case final note?)
          InfoRow(label: l10n.adminPaymentVerificationsDrawerMemberNote, value: note, expanded: true),
        if (row.rejectionReason case final reason?) VerificationRejection(reason: reason),
      ],
    );
  }

  Widget _checklist(BuildContext context, AppLocalizations l10n) {
    final progress = '${govNumber(context, _checked.length)}/${govNumber(context, _Check.values.length)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading('${l10n.adminPaymentVerificationsChecklistTitle} ($progress)'),
        Text(l10n.adminPaymentVerificationsChecklistAidNote, style: Theme.of(context).textTheme.bodySmall),
        for (final check in _Check.values)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(switch (check) {
              _Check.amount => l10n.adminPaymentVerificationsChecklistAmount,
              _Check.trx => l10n.adminPaymentVerificationsChecklistTrx,
              _Check.date => l10n.adminPaymentVerificationsChecklistDate,
            }),
            value: _checked.contains(check),
            onChanged: (on) => setState(
              () => _checked = on ?? false ? {..._checked, check} : _checked.difference({check}),
            ),
          ),
      ],
    );
  }

  Widget _items(BuildContext context, AppLocalizations l10n) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(l10n.adminPaymentVerificationsDrawerItems),
          for (final item in widget.row.items)
            InfoRow(
              label: verificationItemText(l10n, item),
              value: taka(item.amount, locale: govLang(context)),
            ),
        ],
      );
}
