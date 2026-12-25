import 'package:flutter/material.dart';

import '../../../../core/layout/responsive.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/charts/chart_palette.dart';
import '../../../../shared/charts/donut_chart.dart';
import '../../../../shared/charts/trend_chart.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/finance_entities.dart';
import '../../domain/fund_insights.dart';
import 'member_ui.dart';

/// Trend over time, category bars and the expense donut.
class FundChartsSection extends StatelessWidget {
  const FundChartsSection({super.key, required this.summary, required this.lang});

  final FinanceSummary summary;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final palette = ChartPalette.of(context);
    return Gutter(
      vertical: 6,
      child: ResponsiveGrid(
        minItemWidth: 420,
        maxColumns: 2,
        children: [
          _panel(
            title: loc.memberFundTransparencyChartsTrend,
            empty: summary.series.length < 2 ? loc.memberFundTransparencyChartsEmpty : null,
            build: () => _trend(loc, palette),
          ),
          _panel(
            title: loc.memberFundTransparencyExpenseBreakdown,
            empty: summary.expenseByCategory.isEmpty
                ? loc.memberFundTransparencyExpenseBreakdownEmpty
                : null,
            build: () => _Bars(rows: summary.expenseByCategory, color: palette.expense, lang: lang),
          ),
          _panel(
            title: loc.memberFundTransparencyIncomeBreakdown,
            empty: summary.incomeByCategory.isEmpty
                ? loc.memberFundTransparencyIncomeBreakdownEmpty
                : null,
            build: () => _Bars(rows: summary.incomeByCategory, color: palette.income, lang: lang),
          ),
          _panel(
            title: loc.memberFundTransparencyChartsExpenseDonut,
            empty: summary.expenseByCategory.every((r) => r.amount <= 0)
                ? loc.memberFundTransparencyExpenseBreakdownEmpty
                : null,
            build: () => _donut(loc, palette),
          ),
        ],
      ),
    );
  }

  Widget _panel({required String title, String? empty, required Widget Function() build}) =>
      AppCard(
        margin: EdgeInsets.zero,
        title: title,
        child: empty == null ? build() : _Muted(empty),
      );

  Widget _trend(AppLocalizations loc, ChartPalette palette) => TrendChart(
        pointLabels: [for (final p in summary.series) seriesLabel(p.label, lang)],
        series: [
          TrendSeries(
            label: loc.memberFundTransparencyTypeIncome,
            color: palette.income,
            values: [for (final p in summary.series) p.income],
          ),
          TrendSeries(
            label: loc.memberFundTransparencyTypeExpense,
            color: palette.expense,
            values: [for (final p in summary.series) p.expense],
          ),
          TrendSeries(
            label: loc.memberFundTransparencyNetSaved,
            color: palette.net,
            values: [for (final p in summary.series) p.net],
            dashed: true,
          ),
        ],
        formatValue: (v) => formatTakaCompact(v, lang),
      );

  Widget _donut(AppLocalizations loc, ChartPalette palette) {
    final rows = foldCategories(
      summary.expenseByCategory,
      maxSlices: palette.categories.length + 1,
      otherLabel: loc.adminRoleManagementCategoriesOther,
    );
    return DonutChart(
      centerTitle: loc.memberFundTransparencyTotalExpense,
      centerValue: formatTakaCompact(summary.totals.expense, lang),
      slices: [
        for (var i = 0; i < rows.length; i++)
          DonutSlice(
            label: rows[i].category,
            value: rows[i].amount,
            color: i < palette.categories.length ? palette.categories[i] : palette.other,
            valueText: formatTakaCompact(rows[i].amount, lang),
            shareText: formatPercent(rows[i].share, lang),
          ),
      ],
    );
  }
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.rows, required this.color, required this.lang});

  final List<FinanceCategoryBreakdown> rows;
  final Color color;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final top = topCategories(rows, 1).first;
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: _bar(context, row, isTop: identical(row, top)),
          ),
      ],
    );
  }

  Widget _bar(BuildContext context, FinanceCategoryBreakdown row, {required bool isTop}) {
    final theme = Theme.of(context);
    final share = row.share.toDouble().clamp(0.0, 100.0) / 100;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(row.category),
                    if (isTop) _topTag(context),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(formatTaka(row.amount, lang), style: theme.textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: share,
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 2),
          Text(formatPercent(row.share, lang), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _topTag(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        AppLocalizations.of(context).memberFundTransparencyTopTag,
        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSecondaryContainer),
      ),
    );
  }
}
