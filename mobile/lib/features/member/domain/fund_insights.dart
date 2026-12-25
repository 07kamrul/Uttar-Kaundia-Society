/// Pure calculations behind the fund transparency page (mirrors the getters of
/// Angular's FundTransparencyComponent).
library;

import '../../../core/format/bn_format.dart';
import 'finance_entities.dart';

const _spikeMinPercent = 25;
const _spikeMinTaka = 500;
const _spikeLimit = 3;

/// Whole-percent change; null when there was no previous amount to compare to.
int? pctChange(num current, num previous) {
  if (previous <= 0) return current > 0 ? null : 0;
  return ((current - previous) / previous * 100).round();
}

class ExpenseSpike {
  const ExpenseSpike({required this.category, required this.pct});

  final String category;
  final int pct;
}

/// Categories that cost clearly more than in the previous period.
List<ExpenseSpike> expenseSpikes(
  List<FinanceCategoryBreakdown> current,
  List<FinanceCategoryBreakdown> previous,
) {
  final before = {for (final row in previous) row.category: row.amount};
  final spikes = <ExpenseSpike>[];
  for (final row in current) {
    final old = before[row.category] ?? 0;
    if (old <= 0) continue;
    final pct = pctChange(row.amount, old) ?? 0;
    if (pct >= _spikeMinPercent && row.amount - old >= _spikeMinTaka) {
      spikes.add(ExpenseSpike(category: row.category, pct: pct));
    }
  }
  return spikes.take(_spikeLimit).toList();
}

List<FinanceCategoryBreakdown> topCategories(List<FinanceCategoryBreakdown> rows, int count) =>
    ([...rows]..sort((a, b) => b.amount.compareTo(a.amount))).take(count).toList();

/// At most [maxSlices] rows, biggest first; what does not fit becomes one
/// [otherLabel] row.
List<FinanceCategoryBreakdown> foldCategories(
  List<FinanceCategoryBreakdown> rows, {
  required int maxSlices,
  required String otherLabel,
}) {
  final sorted = topCategories(rows, rows.length).where((r) => r.amount > 0).toList();
  if (sorted.length <= maxSlices) return sorted;
  final rest = sorted.skip(maxSlices - 1);
  return [
    ...sorted.take(maxSlices - 1),
    FinanceCategoryBreakdown(
      categoryId: null,
      category: otherLabel,
      amount: rest.fold<num>(0, (sum, r) => sum + r.amount),
      share: rest.fold<num>(0, (sum, r) => sum + r.share),
    ),
  ];
}

/// "2026-03" -> "মার্চ ২০২৬"; "2026" -> "২০২৬".
String seriesLabel(String label, String lang) {
  final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(label);
  final month = int.tryParse(match?.group(2) ?? '') ?? 0;
  if (match == null || month < 1 || month > 12) return bnNumber(label, locale: lang);
  return '${bnMonthName(month, locale: lang)} ${bnNumber(match.group(1)!, locale: lang)}';
}
