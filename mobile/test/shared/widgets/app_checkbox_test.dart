import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/theme/app_theme.dart';
import 'package:kaundia_app/shared/widgets/widgets.dart';

void main() {
  Future<void> pump(WidgetTester tester, {bool value = false, ValueChanged<bool>? onChanged, ThemeData? theme}) =>
      tester.pumpWidget(MaterialApp(
        theme: theme ?? AppTheme.light(),
        home: Scaffold(body: AppCheckbox(label: 'Agree', value: value, onChanged: onChanged)),
      ));

  testWidgets('announces one labelled checkbox with its state', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, value: true, onChanged: (_) {});
    expect(
      tester.getSemantics(find.text('Agree')),
      isSemantics(label: 'Agree', hasCheckedState: true, isChecked: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
    );
    await pump(tester, onChanged: (_) {});
    expect(tester.getSemantics(find.text('Agree')), isSemantics(hasCheckedState: true, isChecked: false));
    handle.dispose();
  });

  testWidgets('is announced as disabled without a callback', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSemantics(find.text('Agree')), isSemantics(hasEnabledState: true, isEnabled: false));
    handle.dispose();
  });

  testWidgets('tapping the label reports the opposite value', (tester) async {
    final seen = <bool>[];
    await pump(tester, value: true, onChanged: seen.add);
    await tester.tap(find.text('Agree'));
    expect(seen, [false]);
  });

  testWidgets('is at least 48 high', (tester) async {
    await pump(tester, onChanged: (_) {});
    expect(tester.getSize(find.byType(InkWell)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('box takes its colours from the theme', (tester) async {
    final theme = AppTheme.dark();
    await pump(tester, value: true, onChanged: (_) {}, theme: theme);
    expect(tester.widget<Icon>(find.byIcon(Icons.check)).color, theme.colorScheme.onPrimary);
  });
}
