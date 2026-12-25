import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/presentation/widgets/reason_request_dialog.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';

import '../../../support/pump_app.dart';

void main() {
  final bn = AppLocalizationsBn();
  final field = find.byKey(const Key('reasonField'));
  final send = find.byKey(const Key('reasonSend'));

  Future<List<bool>> open(WidgetTester tester, Future<Object?> Function(String) request, {int min = 3}) async {
    final results = <bool>[];
    await pumpBn(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(await showReasonRequestDialog(
            context,
            title: 'শিরোনাম',
            confirmLabel: 'পাঠান',
            requiredMessage: 'কারণ লিখুন',
            minLength: min,
            send: request,
          )),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('a reason that is too short is not sent', (tester) async {
    var sent = 0;
    await open(tester, (_) async {
      sent++;
      return null;
    });
    await tester.enterText(field, '  ab ');
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('কারণ লিখুন'), findsOneWidget);
    expect(sent, 0);
  });

  testWidgets('a failure keeps the dialog and the text; the retry closes it', (tester) async {
    final sent = <String>[];
    final results = await open(tester, (reason) async {
      sent.add(reason);
      return sent.length == 1 ? const ApiException(type: ApiExceptionType.network) : null;
    });
    await tester.enterText(field, ' ভুল আইডি ');
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text(bn.apiErrorOffline), findsOneWidget);
    expect(find.text(' ভুল আইডি '), findsOneWidget);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    expect(sent, ['ভুল আইডি', 'ভুল আইডি']);
    expect(results, [true]);
  });

  testWidgets('while sending, neither a second tap nor back does anything', (tester) async {
    final running = Completer<Object?>();
    var sent = 0;
    await open(tester, (_) {
      sent++;
      return running.future;
    });
    await tester.enterText(field, 'ভুল আইডি');
    await tester.tap(send);
    await tester.pump();
    await tester.tap(send, warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(field, findsOneWidget);
    running.complete(null);
    await tester.pumpAndSettle();
    expect(sent, 1);
  });

  testWidgets('the limit counts like the server: code points, not letters', (tester) async {
    await open(tester, (_) async => null);
    await tester.enterText(field, 'ক' * 500);
    await tester.enterText(field, 'ক্ষি' * 200);
    await tester.pump();
    final text = tester.widget<TextField>(field).controller!.text;
    expect(text.runes.length, 500);
    expect(find.textContaining('৫০০/৫০০'), findsOneWidget);
  });

  testWidgets('going back sends nothing', (tester) async {
    final results = await open(tester, (_) async => null);
    await tester.tap(find.text(bn.adminConsoleBulkConfirmNo));
    await tester.pumpAndSettle();
    expect(results, [false]);
  });
}
