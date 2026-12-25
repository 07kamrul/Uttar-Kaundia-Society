import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/management/presentation/widgets/management_page_kit.dart';
import 'package:kaundia_app/features/management/presentation/widgets/reason_dialog.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';

import '../../support/pump_app.dart';

void main() {
  final bn = AppLocalizationsBn();

  Future<void> pumpButton(WidgetTester tester, void Function(BuildContext) onPressed) => pumpBn(
      tester,
      Builder(
        builder: (context) => TextButton(onPressed: () => onPressed(context), child: const Text('open')),
      ));

  testWidgets('a form sheet is not lost by a swipe', (tester) async {
    await pumpButton(
        tester,
        (context) => showFormSheet<void>(context,
            builder: (_) => const FormSheet(title: 'form', children: [SizedBox(height: 200)])));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.fling(find.text('form'), const Offset(0, 900), 3000);
    await tester.pumpAndSettle();
    expect(find.text('form'), findsOneWidget);
  });

  testWidgets('the reason dialog opens at once and adds the usual reasons when they arrive', (tester) async {
    final reasons = Completer<List<String>>();
    await pumpButton(tester,
        (context) => showReasonDialog(context, title: 'why', confirmLabel: 'ok', suggestions: reasons.future));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('why'), findsOneWidget);
    expect(find.text(bn.reasonPickerLabel), findsNothing);
    reasons.complete(['late']);
    await tester.pumpAndSettle();
    await tester.tap(find.text('late'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'late');
  });

  testWidgets('without the usual reasons the dialog still works', (tester) async {
    await pumpButton(
        tester,
        (context) => showReasonDialog(context,
            title: 'why', confirmLabel: 'ok', suggestions: Future<List<String>>.error(StateError('offline'))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
