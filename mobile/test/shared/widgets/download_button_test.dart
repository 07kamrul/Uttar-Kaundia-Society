import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/shared/widgets/download_button.dart';

import '../../support/pump_app.dart';

void main() {
  late List<String> opened;

  setUp(() => opened = []);

  DownloadButton button(Future<List<int>> Function() fetch) => DownloadButton(
        label: 'পিডিএফ',
        fileName: 'letter.pdf',
        failedMessage: 'ডাউনলোড হয়নি',
        fetch: fetch,
        openFile: (bytes, name) async => opened.add('$name:${bytes.length}'),
      );

  testWidgets('fetches the file and opens it under its own name', (tester) async {
    await pumpBn(tester, button(() async => [1, 2, 3]));
    await tester.tap(find.text('পিডিএফ'));
    await tester.pumpAndSettle();
    expect(opened, ['letter.pdf:3']);
  });

  testWidgets('ignores a second tap while the file is loading', (tester) async {
    final loading = Completer<List<int>>();
    var calls = 0;
    await pumpBn(tester, button(() {
      calls++;
      return loading.future;
    }));
    await tester.tap(find.text('পিডিএফ'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('পিডিএফ'), warnIfMissed: false);
    loading.complete([1]);
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a failed download says so and can be tried again', (tester) async {
    var fail = true;
    await pumpBn(tester, button(() async => fail ? throw Exception('Traceback') : [1]));
    await tester.tap(find.text('পিডিএফ'));
    await tester.pumpAndSettle();
    expect(find.text('ডাউনলোড হয়নি'), findsOneWidget);
    expect(find.textContaining('Traceback'), findsNothing);
    expect(opened, isEmpty);

    fail = false;
    await tester.tap(find.text('পিডিএফ'));
    await tester.pumpAndSettle();
    expect(opened, ['letter.pdf:1']);
  });

  testWidgets('leaving the page during a download is harmless', (tester) async {
    final loading = Completer<List<int>>();
    await pumpBn(tester, button(() => loading.future));
    await tester.tap(find.text('পিডিএফ'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    loading.completeError(Exception('gone'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
