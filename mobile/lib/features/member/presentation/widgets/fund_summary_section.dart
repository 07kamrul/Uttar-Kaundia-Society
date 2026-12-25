import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/layout/responsive.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/finance_entities.dart';
import '../../domain/fund_insights.dart';
import 'member_ui.dart';

/// Income, expense and net with their change, then the balance and a
/// plain-language summary.
class FundSummarySection extends StatelessWidget {
  const FundSummarySection({super.key, required this.summary, required this.lang});

  final FinanceSummary summary;
  final String lang;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Gutter(vertical: 6, child: _totals(context)),
          _BalanceCard(summary: summary, lang: lang),
        ],
      );

  Widget _totals(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final tones = AppTones.of(context);
    final scheme = Theme.of(context).colorScheme;
    final totals = summary.totals;
    final before = summary.previous;
    int? change(num now, num? old) => old == null ? null : pctChange(now, old);
    return ResponsiveGrid(
      minItemWidth: 220,
      maxColumns: 3,
      children: [
        _Total(
          label: loc.memberFundTransparencyTotalIncome,
          value: formatTaka(totals.income, lang),
          icon: Icons.south_west,
          accent: tones.success.color,
          change: change(totals.income, before?.income),
          lang: lang,
        ),
        _Total(
          label: loc.memberFundTransparencyTotalExpense,
          value: formatTaka(totals.expense, lang),
          icon: Icons.north_east,
          accent: scheme.error,
          change: change(totals.expense, before?.expense),
          isRiseGood: false,
          lang: lang,
        ),
        _Total(
          label: loc.memberFundTransparencyNetSaved,
          value: formatTaka(totals.net, lang),
          icon: Icons.savings_outlined,
          accent: totals.net < 0 ? scheme.error : scheme.primary,
          change: change(totals.net, before?.net),
          lang: lang,
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.change,
    required this.lang,
    this.isRiseGood = true,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final int? change;
  final String lang;
  final bool isRiseGood;

  @override
  Widget build(BuildContext context) {
    final pct = change;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatTile(label: label, value: value, icon: icon, accent: accent),
        if (pct != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: Text(
              '${_isRise(pct) ? '▲' : '▼'} ${formatPercent(pct.abs(), lang)} '
              '${AppLocalizations.of(context).memberFundTransparencyVsPrevious}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _isGood(pct)
                        ? AppTones.of(context).success.color
                        : Theme.of(context).colorScheme.error,
                  ),
            ),
          ),
      ],
    );
  }

  // "No change" counts as good for all three, like on the web.
  bool _isRise(int pct) => isRiseGood ? pct >= 0 : pct > 0;
  bool _isGood(int pct) => isRiseGood ? pct >= 0 : pct <= 0;
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary, required this.lang});

  final FinanceSummary summary;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final spikes = summary.previous == null
        ? const <ExpenseSpike>[]
        : expenseSpikes(summary.expenseByCategory, summary.previousExpenseByCategory);
    final top = topCategories(summary.expenseByCategory, 2);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loc.memberFundTransparencyCurrentBalance, style: theme.textTheme.bodyMedium),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatTaka(summary.balance, lang),
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            '${loc.memberFundTransparencyLastUpdated}: ${_timestamp(summary.lastUpdated)}',
            style: muted,
          ),
          const SizedBox(height: 10),
          Text(loc.memberFundTransparencySummaryLine(
            formatFinanceAmount(summary.totals.expense, lang),
            formatFinanceAmount(summary.totals.income, lang),
            formatFinanceAmount(summary.totals.net, lang),
          )),
          for (final spike in spikes)
            _Flag(
              icon: Icons.warning_amber_rounded,
              tone: AppTones.of(context).warning,
              text: loc.memberFundTransparencyFlagsSpike(
                spike.category,
                formatPercent(spike.pct, lang),
              ),
            ),
          if (top.length > 1)
            _Flag(
              icon: Icons.bar_chart,
              tone: AppTones.of(context).info,
              text: loc.memberFundTransparencyFlagsTopCategories(
                top.map((r) => r.category).join(', '),
              ),
            ),
        ],
      ),
    );
  }

  String _timestamp(String? iso) {
    final time = DateTime.tryParse(iso ?? '')?.toLocal();
    if (time == null) return '—';
    String two(int n) => '$n'.padLeft(2, '0');
    return '${bnDate(time, locale: lang)}, '
        '${bnNumber('${two(time.hour)}:${two(time.minute)}', locale: lang)}';
  }
}

class _Flag extends StatelessWidget {
  const _Flag({required this.icon, required this.tone, required this.text});

  final IconData icon;
  final AppTone tone;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: tone.container,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: tone.onContainer),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tone.onContainer),
              ),
            ),
          ],
        ),
      );
}
