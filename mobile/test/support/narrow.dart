import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

/// Pumps [home] on a 320dp phone with 200% text. Any overflow fails the test.
Future<void> pumpNarrow(WidgetTester tester, Widget home, {double height = 6000}) async {
  tester.view.physicalSize = Size(320, height);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(appWith(home));
  await tester.pumpAndSettle();
}
