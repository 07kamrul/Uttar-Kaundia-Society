import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/layout/responsive.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attachment_viewer.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/finance_entities.dart';
import '../../domain/payment_entities.dart';
import '../bloc/fund_transparency_bloc.dart';
import 'fund_ledger_filters.dart';
import 'member_ui.dart';

const _pageSizes = [10, 25, 50];

/// The full list of entries with filters, filtered totals and paging.
class FundLedgerSection extends StatelessWidget {
  const FundLedgerSection({super.key, required this.state, required this.lang});

  final FundTransparencyState state;
  final String lang;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FundLedgerFilterCard(state: state, lang: lang),
          if (state.ledger != null) _totals(context, state.ledger!),
          _list(context),
          if ((state.ledger?.total ?? 0) > 0) ..._paging(context),
        ],
      );

  Widget _totals(BuildContext context, FinanceLedgerPage ledger) {
    final loc = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme;
    Widget total(String label, num amount) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$label: ', style: style.bodySmall),
            Flexible(child: Text(formatTaka(amount, lang), style: style.labelLarge)),
          ],
        );
    return Gutter(
      vertical: 8,
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          total(loc.memberFundTransparencyTotalIncome, ledger.totals.income),
          total(loc.memberFundTransparencyTotalExpense, ledger.totals.expense),
          total(loc.memberFundTransparencyNetSaved, ledger.totals.net),
          Text(
            loc.memberFundTransparencyLedgerCount(bnNumber(ledger.total, locale: lang)),
            style: style.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = state.ledger?.items ?? const <FinanceTransaction>[];
    if (state.ledgerError) {
      return InlineError(
        message: loc.memberFundTransparencyErrorsLoadFailed,
        onRetry: () =>
            context.read<FundTransparencyBloc>().add(const FundLedgerPageChanged(0)),
      );
    }
    if (state.ledgerLoading) return const SkeletonLoader(lines: 4, height: 72);
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        message: '${loc.memberFundTransparencyLedgerEmpty}\n${loc.memberFundTransparencyLedgerEmptyHint}',
      );
    }
    return Gutter(
      child: ResponsiveGrid(
        minItemWidth: 340,
        maxColumns: 2,
        children: [
          for (final txn in items) _EntryCard(key: ValueKey(txn.id), txn: txn, lang: lang),
        ],
      ),
    );
  }

  List<Widget> _paging(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final bloc = context.read<FundTransparencyBloc>();
    return [
      if (state.totalPages > 1)
        PagerBar(
          label: loc.memberFundTransparencyLedgerPage(
            bnNumber(state.page, locale: lang),
            bnNumber(state.totalPages, locale: lang),
          ),
          previousTooltip: loc.adminAuditLogPaginationPrev,
          nextTooltip: loc.adminAuditLogPaginationNext,
          onPrevious:
              state.page > 1 ? () => bloc.add(const FundLedgerPageChanged(-1)) : null,
          onNext: state.page < state.totalPages
              ? () => bloc.add(const FundLedgerPageChanged(1))
              : null,
        ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(loc.adminAuditLogPaginationPageSize, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: state.pageSize,
            items: [
              for (final size in _pageSizes)
                DropdownMenuItem(value: size, child: Text(bnNumber(size, locale: lang))),
            ],
            onChanged: (size) {
              if (size != null) bloc.add(FundLedgerPageSizeChanged(size));
            },
          ),
        ],
      ),
    ];
  }
}

/// One entry; tap to see category, approver, reference and attachment.
class _EntryCard extends StatefulWidget {
  const _EntryCard({super.key, required this.txn, required this.lang});

  final FinanceTransaction txn;
  final String lang;

  @override
  State<_EntryCard> createState() => _EntryCardState();
}

class _EntryCardState extends State<_EntryCard> {
  bool _open = false;

  FinanceTransaction get _txn => widget.txn;

  String get _date {
    final date = DateTime.tryParse(_txn.txnDate);
    return date == null ? _txn.txnDate : bnDate(date, locale: widget.lang);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        expanded: _open,
        child: AppCard(
          margin: EdgeInsets.zero,
          onTap: () => setState(() => _open = !_open),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_headline(context), if (_open) ..._details(context)],
          ),
        ),
      );

  Widget _headline(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = _txn.type == FinanceType.income;
    final color = isIncome ? AppTones.of(context).success.color : theme.colorScheme.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LeadingIcon(icon: isIncome ? Icons.south_west : Icons.north_east, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _txn.description,
                maxLines: _open ? null : 2,
                overflow: _open ? null : TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(_date, style: theme.textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(
                '${isIncome ? '+' : '−'} ${formatTaka(_txn.amount, widget.lang)}',
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        Icon(_open ? Icons.expand_less : Icons.expand_more),
      ],
    );
  }

  List<Widget> _details(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final reversalOf = _txn.reversalOfId;
    final attachment = _txn.attachmentUrl;
    return [
      const Divider(height: 20),
      DetailRow(
        label: loc.memberFundTransparencyLedgerType,
        value: _txn.type == FinanceType.income
            ? loc.memberFundTransparencyTypeIncome
            : loc.memberFundTransparencyTypeExpense,
      ),
      DetailRow(label: loc.memberFundTransparencyLedgerCategory, value: _txn.categoryLabel ?? ''),
      DetailRow(label: loc.memberFundTransparencyLedgerReference, value: _txn.referenceNo ?? ''),
      DetailRow(label: loc.memberFundTransparencyLedgerApprovedBy, value: _txn.approvedByName ?? ''),
      if (reversalOf != null)
        DetailRow(
          label: loc.memberFundTransparencyLedgerReversalOf,
          value: '#${bnNumber(reversalOf, locale: widget.lang)}',
        ),
      if (attachment != null)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => showAttachmentViewer(
              context,
              rawPathOrUrl: attachment,
              title: _txn.description,
            ),
            icon: const Icon(Icons.attach_file),
            label: Text(loc.memberFundTransparencyLedgerViewAttachment),
          ),
        ),
    ];
  }
}
