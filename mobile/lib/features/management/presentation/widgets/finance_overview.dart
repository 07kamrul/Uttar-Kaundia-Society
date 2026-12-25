import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/layout/responsive.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/domain/membership_entities.dart' show ArrearItem;
import '../../../governance/pages/governance_widgets.dart';
import '../../../member/presentation/widgets/member_ui.dart';
import '../../domain/finance_entities.dart';
import 'finance_txn_card.dart' show FinanceAmount;
import 'management_page_kit.dart';
import 'management_widgets.dart';

/// This month's money at a glance (Angular finance-overview): totals, what
/// waits for approval, the latest entries and who owes most.
class FinanceOverviewSection extends StatelessWidget {
  const FinanceOverviewSection({
    super.key,
    required this.overview,
    required this.failed,
    required this.topDues,
    required this.onViewPending,
    required this.onRetry,
  });

  final FinanceOverview? overview;
  final bool failed;

  /// Null hides the list.
  final List<ArrearItem>? topDues;
  final VoidCallback onViewPending;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = overview;
    final dues = topDues;
    if (data == null && !failed) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.adminFinanceManagementOverviewTitle),
        if (data == null) _failed(l10n) else ...[_tiles(context, data), if (data.pendingCount > 0) _pending(context, data)],
        CardGrid(
          minItemWidth: 380,
          maxColumns: 2,
          children: [
            if (data != null) _ListCard(title: l10n.adminFinanceManagementOverviewRecent, children: _recent(context, data)),
            if (dues != null) _ListCard(title: l10n.adminFinanceManagementTopDuesTitle, children: _dues(context, dues)),
          ],
        ),
      ],
    );
  }

  Widget _failed(AppLocalizations l10n) => Gutter(
        vertical: 6,
        child: ManagementCallout(
          message: l10n.adminFinanceManagementOverviewLoadFailed,
          icon: Icons.error_outline,
          error: true,
          action: AppButton(
            key: const Key('financeOverviewRetry'),
            label: l10n.commonRetry,
            icon: Icons.refresh,
            variant: AppButtonVariant.ghost,
            onPressed: onRetry,
          ),
        ),
      );

  Widget _tiles(BuildContext context, FinanceOverview data) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    String money(num amount) => taka(amount, locale: govLang(context));
    final isDeficit = data.monthNet < 0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 6),
      child: ResponsiveGrid(
        minItemWidth: 200,
        maxColumns: 4,
        children: [
          StatTile(
            label: l10n.adminFinanceManagementOverviewMonthIncome,
            value: money(data.monthIncome),
            icon: Icons.south_west_rounded,
          ),
          StatTile(
            label: l10n.adminFinanceManagementOverviewMonthExpense,
            value: money(data.monthExpense),
            icon: Icons.north_east_rounded,
            accent: scheme.error,
          ),
          StatTile(
            label: isDeficit
                ? l10n.adminFinanceManagementOverviewDeficit
                : l10n.adminFinanceManagementOverviewMonthNet,
            value: money(data.monthNet),
            icon: isDeficit ? Icons.trending_down_rounded : Icons.trending_up_rounded,
            accent: isDeficit ? scheme.error : scheme.primary,
          ),
          StatTile(
            label: l10n.adminFinanceManagementOverviewBalance,
            value: money(data.balance),
            icon: Icons.account_balance_wallet_outlined,
          ),
        ],
      ),
    );
  }

  Widget _pending(BuildContext context, FinanceOverview data) {
    final l10n = AppLocalizations.of(context);
    return Gutter(
      vertical: 6,
      child: ManagementCallout(
        message: '${l10n.adminFinanceManagementOverviewPending}: ${govNumber(context, data.pendingCount)}',
        icon: Icons.hourglass_top_rounded,
        action: AppButton(
          key: const Key('financeViewPending'),
          label: l10n.adminFinanceManagementOverviewViewPending,
          variant: AppButtonVariant.ghost,
          onPressed: onViewPending,
        ),
      ),
    );
  }

  List<Widget> _recent(BuildContext context, FinanceOverview data) => [
        if (data.recent.isEmpty) Text(AppLocalizations.of(context).adminFinanceManagementOverviewNoRecent),
        for (final txn in data.recent)
          _MoneyLine(
            title: txn.description,
            subtitle: govDate(context, txn.txnDate),
            amount: FinanceAmount(txn: txn),
          ),
      ];

  List<Widget> _dues(BuildContext context, List<ArrearItem> dues) => [
        if (dues.isEmpty) Text(AppLocalizations.of(context).adminFinanceManagementTopDuesNone),
        for (final item in dues)
          _MoneyLine(
            title: item.fullName,
            amount: Text(
              taka(item.arrearsAmount, locale: govLang(context)),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
      ];
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [Text(title, style: Theme.of(context).textTheme.titleSmall), ...children],
          ),
        ),
      );
}

/// Name on the left, amount on the right; the amount moves below when there is
/// no room for both.
class _MoneyLine extends StatelessWidget {
  const _MoneyLine({required this.title, required this.amount, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget amount;

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (subtitle case final text?) Text(text, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          amount,
        ],
      );
}
