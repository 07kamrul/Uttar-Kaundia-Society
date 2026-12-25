import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/shared/charts/donut_chart.dart';
import 'package:kaundia_app/shared/charts/trend_chart.dart';

import '../../support/pump_app.dart';

void main() {
  group('axisTicks', () {
    test('uses round steps that cover the data and include zero', () {
      expect(axisTicks(0, 930), [0, 500, 1000]);
      expect(axisTicks(-200, 900), [-500, 0, 500, 1000]);
    });

    test('still gives an axis when every value is zero', () {
      expect(axisTicks(0, 0), [0, 1]);
    });
  });

  group('TrendChart', () {
    Widget chart() => TrendChart(
          pointLabels: const ['Jan', 'Feb', 'Mar'],
          series: const [
            TrendSeries(label: 'Income', color: Colors.green, values: [100, 200, 300]),
            TrendSeries(label: 'Net', color: Colors.purple, values: [-10, 20, 30], dashed: true),
          ],
          formatValue: (v) => 'Tk $v',
        );

    testWidgets('reads out every series at the latest point first', (tester) async {
      await pumpBn(tester, chart());
      expect(find.text('Mar'), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Tk 300'), findsOneWidget);
      expect(find.text('Tk 30'), findsOneWidget);
    });

    testWidgets('tapping a point moves the readout', (tester) async {
      await pumpBn(tester, chart());
      final plot = tester.getRect(find.byKey(const Key('trendPlot')));
      await tester.tapAt(Offset(plot.left + plot.width * 0.6, plot.center.dy));
      await tester.pump();
      expect(find.text('Tk 200'), findsOneWidget);
      expect(find.text('Tk 20'), findsOneWidget);
    });

    testWidgets('describes all points to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBn(tester, chart());
      expect(find.bySemanticsLabel(RegExp('Jan: Income Tk 100, Net Tk -10')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('survives fewer points after an update', (tester) async {
      await pumpBn(tester, chart());
      await tester.pumpWidget(appWith(TrendChart(
        pointLabels: const ['Jan', 'Feb'],
        series: const [
          TrendSeries(label: 'Income', color: Colors.green, values: [1, 2]),
        ],
        formatValue: (v) => 'Tk $v',
      )));
      await tester.pump();
      expect(find.text('Tk 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('DonutChart names every slice with its value and share', (tester) async {
    await pumpBn(
      tester,
      const DonutChart(
        centerTitle: 'Total',
        centerValue: 'Tk 100',
        slices: [
          DonutSlice(label: 'Road', value: 70, color: Colors.blue, valueText: 'Tk 70', shareText: '70%'),
          DonutSlice(label: 'Light', value: 30, color: Colors.orange, valueText: 'Tk 30', shareText: '30%'),
        ],
      ),
    );
    for (final text in ['Total', 'Tk 100', 'Road', 'Tk 70', '70%', 'Light', 'Tk 30', '30%']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });
}
