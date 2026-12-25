import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attachment_viewer.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../../registers/domain/fund_controls_entities.dart' show IncomeSource;
import '../../domain/finance_entities.dart';
import '../../domain/finance_rules.dart';
import '../finance_texts.dart';
import 'management_page_kit.dart';
import 'management_widgets.dart';

/// Signed amount: income in the brand colour, expense in the error tone.
class FinanceAmount extends StatelessWidget {
  const FinanceAmount({super.key, required this.txn});

  final FinanceTransaction txn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isExpense = txn.type == FinanceType.expense;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '${isExpense ? '−' : '+'} ${taka(txn.amount, locale: govLang(context))}',
        style: theme.textTheme.titleMedium?.copyWith(
          color: isExpense ? theme.colorScheme.error : theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Ledger row; tapping the head shows the details and [actions].
class FinanceTxnCard extends StatelessWidget {
  const FinanceTxnCard({
    super.key,
    required this.txn,
    required this.isExpanded,
    required this.onToggle,
    required this.incomeSources,
    required this.actions,
  });

  final FinanceTransaction txn;
  final bool isExpanded;
  final VoidCallback onToggle;
  final List<IncomeSource> incomeSources;
  final Widget actions;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: isExpanded,
              child: InkWell(
                key: Key('financeRow_${txn.id}'),
                onTap: onToggle,
                child: Padding(padding: const EdgeInsets.all(14), child: _head(context)),
              ),
            ),
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    const Divider(height: 8),
                    _Details(txn: txn, incomeSources: incomeSources),
                    actions,
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _head(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                txn.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              FinanceAmount(txn: txn),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [_status(l10n), MetaText(icon: Icons.event_outlined, text: govDate(context, txn.txnDate))],
              ),
              MetaText(
                icon: Icons.sell_outlined,
                text: '${financeTypeLabel(l10n, txn.type)} · ${txn.categoryLabel ?? '—'}',
              ),
            ],
          ),
        ),
        Icon(isExpanded ? Icons.expand_less : Icons.expand_more, color: theme.colorScheme.onSurfaceVariant),
      ],
    );
  }

  Widget _status(AppLocalizations l10n) => FitBadge(
        child: StatusBadge(
          kind: financeStatusKind(txn.status),
          label: txn.awaitsSecondApproval
              ? l10n.adminFinanceManagementActionsAwaitingSecondary
              : financeStatusLabel(l10n, txn.status),
        ),
      );
}

class _Details extends StatelessWidget {
  const _Details({required this.txn, required this.incomeSources});

  final FinanceTransaction txn;
  final List<IncomeSource> incomeSources;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final url = txn.attachmentUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoRow(label: l10n.adminFinanceManagementLedgerReference, value: txn.referenceNo ?? '—'),
        for (final (label, value) in _facts(context, l10n))
          if (value != null && value.isNotEmpty) InfoRow(label: label, value: value),
        if (url != null)
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: l10n.adminFinanceManagementLedgerViewAttachment,
              variant: AppButtonVariant.ghost,
              icon: Icons.attach_file,
              onPressed: () => showAttachmentViewer(context, rawPathOrUrl: url, title: txn.description),
            ),
          ),
      ],
    );
  }

  List<(String, String?)> _facts(BuildContext context, AppLocalizations l10n) {
    final linked = txn.linkedPaymentType;
    final source = txn.incomeSource;
    final reversed = txn.reversalOfId;
    return [
      if (linked != null)
        (
          l10n.adminFinanceManagementLedgerLinkedPayment,
          '${financeSourceLabel(l10n, linked)} #${govNumber(context, txn.linkedPaymentId ?? 0)}',
        ),
      if (reversed != null)
        (l10n.adminFinanceManagementLedgerReversalOf, '#${govNumber(context, reversed)}'),
      if (source != null)
        (l10n.adminFinanceManagementLedgerIncomeSource, incomeSourceLabel(incomeSources, source, govLang(context))),
      (l10n.adminFinanceManagementIncomeSourceJustification, txn.incomeJustification),
      if (txn.isForeignFunding)
        (l10n.adminFinanceManagementLedgerForeignFunding, txn.governmentApprovalRef ?? '—'),
      (l10n.adminFinanceManagementLedgerInternalNotes, txn.internalNotes),
      (l10n.adminFinanceManagementLedgerRejectionReason, txn.rejectionReason),
      (l10n.adminFinanceManagementLedgerCreatedBy, txn.createdByName),
      (l10n.adminFinanceManagementLedgerApprovedBy, _signed(context, txn.approvedByName, txn.approvedAt)),
      (
        l10n.adminFinanceManagementLedgerSecondApprover,
        _signed(context, txn.secondApprovedByName, txn.secondApprovedAt),
      ),
    ];
  }

  String? _signed(BuildContext context, String? name, String? at) =>
      name == null ? null : '$name · ${govDate(context, at)}';
}
