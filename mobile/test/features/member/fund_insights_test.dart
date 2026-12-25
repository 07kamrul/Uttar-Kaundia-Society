import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/member/domain/finance_entities.dart';
import 'package:kaundia_app/features/member/domain/fund_insights.dart';

FinanceCategoryBreakdown _row(String name, num amount, {num share = 10}) =>
    FinanceCategoryBreakdown(categoryId: name, category: name, amount: amount, share: share);

void main() {
  group('pctChange', () {
    test('rounds the change against the previous amount', () {
      expect(pctChange(150, 100), 50);
      expect(pctChange(200, 300), -33);
    });

    test('has no percentage when there was nothing before', () {
      expect(pctChange(10, 0), isNull);
      expect(pctChange(0, 0), 0);
      expect(pctChange(-5, -10), 0);
    });
  });

  group('expenseSpikes', () {
    test('needs 25% and 500 taka more than a non-empty previous amount', () {
      final spikes = expenseSpikes(
        [_row('a', 2000), _row('small', 200), _row('flat', 10100), _row('new', 9000), _row('edge', 2500)],
        [_row('a', 1000), _row('small', 100), _row('flat', 9000), _row('edge', 2000)],
      );
      expect(spikes.map((s) => (s.category, s.pct)), [('a', 100), ('edge', 25)]);
    });

    test('shows three at most', () {
      final now = [for (var i = 0; i < 5; i++) _row('$i', 5000)];
      final before = [for (var i = 0; i < 5; i++) _row('$i', 1000)];
      expect(expenseSpikes(now, before), hasLength(3));
    });
  });

  test('topCategories sorts by amount', () {
    expect(
      topCategories([_row('a', 1), _row('b', 9), _row('c', 5)], 2).map((r) => r.category),
      ['b', 'c'],
    );
  });

  test('foldCategories keeps the biggest and joins the rest', () {
    final folded = foldCategories(
      [for (var i = 1; i <= 9; i++) _row('$i', i, share: i)],
      maxSlices: 7,
      otherLabel: 'Other',
    );
    expect(folded.map((r) => r.category), ['9', '8', '7', '6', '5', '4', 'Other']);
    expect(folded.last.amount, 6);
    expect(folded.last.share, 6);
  });

  test('foldCategories drops empty amounts and does not fold what fits', () {
    final folded = foldCategories([_row('a', 5), _row('zero', 0)], maxSlices: 7, otherLabel: 'Other');
    expect(folded.map((r) => r.category), ['a']);
  });

  test('seriesLabel reads months and years', () {
    expect(seriesLabel('2026-03', 'bn'), 'মার্চ ২০২৬');
    expect(seriesLabel('2026-03', 'en'), 'Mar 2026');
    expect(seriesLabel('2026', 'bn'), '২০২৬');
    expect(seriesLabel('2026-99', 'en'), '2026-99');
  });
}
