import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/member/presentation/widgets/member_ui.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('a picked date reads like every other date', (tester) async {
    await pumpBn(tester, DatePickerField(label: 'তারিখ', value: '2026-06-30', onPicked: (_) {}));
    expect(find.text('৩০ জুন ২০২৬'), findsOneWidget);
  });

  testWidgets('an empty date shows only its label', (tester) async {
    await pumpBn(tester, DatePickerField(label: 'তারিখ', value: '', onPicked: (_) {}));
    expect(find.text('তারিখ'), findsOneWidget);
  });

  testWidgets('a picked time has Bangla digits', (tester) async {
    await pumpBn(tester, TimePickerField(label: 'সময়', value: '16:30', onPicked: (_) {}));
    expect(find.text('১৬:৩০'), findsOneWidget);
  });
}
