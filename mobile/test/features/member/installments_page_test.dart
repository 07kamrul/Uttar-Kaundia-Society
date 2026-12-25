import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/format/bn_format.dart';
import 'package:kaundia_app/features/member/pages/installments_page.dart';

import '../../support/json_api.dart';

const _payment = {
  'id': 9,
  'amount': 500,
  'method': 'bkash',
  'transaction_ref': 'TRX9',
  'paid_on': '2026-01-05',
  'status': 'rejected',
  'rejection_reason': 'নম্বর মেলেনি',
  'installments': [
    {'id': 2, 'year': 2026, 'month': 1, 'amount': 500},
  ],
};

void main() {
  late JsonApi api;
  setUp(() => api = JsonApi({
        '/member/installments': const [
          {'id': 1, 'year': 2025, 'month': 12, 'amount': 500, 'status': 'paid', 'paid_at': '2025-12-10'},
          {'id': 2, 'year': 2026, 'month': 1, 'amount': 500, 'status': 'due'},
          {'id': 3, 'year': 2026, 'month': 2, 'amount': 700, 'status': 'due'},
        ],
        '/member/installment-payments/payable': const {
          'due': [
            {'id': 2, 'year': 2026, 'month': 1, 'amount': 500},
            {'id': 3, 'year': 2026, 'month': 2, 'amount': 700},
          ],
          'pending_installment_ids': <int>[],
          'total_due': 1200,
          'accounts': [
            {'id': 11, 'method': 'bkash', 'label': 'বিকাশ', 'number': '01700000000'},
          ],
          'payments': [_payment],
        },
      }));
  Future<void> open(WidgetTester tester) => pumpPage(tester, const InstallmentsPage(), api);

  testWidgets('years, dates and counts are in Bangla', (tester) async {
    await open(tester);
    expect(find.text('${bnTexts.commonMonthsJanuary} ২০২৬'), findsWidgets);
    expect(find.text('${bnTexts.memberInstallmentsPaidAtColumn}: ১০ ডিসেম্বর ২০২৫'), findsOneWidget);
    expect(find.text('১ / ৩'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, '২০২৫'), findsOneWidget);
    expect(find.textContaining('TRX9 · ৫ জানুয়ারি ২০২৬'), findsOneWidget);
    expect(find.textContaining('নম্বর মেলেনি'), findsOneWidget);
  });

  testWidgets('a recent payment names its method in Bangla', (tester) async {
    await open(tester);
    expect(find.textContaining('বিকাশ · TRX9'), findsOneWidget);
    expect(find.textContaining('bkash'), findsNothing);
  });

  testWidgets('the year chip narrows the list', (tester) async {
    await open(tester);
    await tapOn(tester, find.byType(ChoiceChip).last);
    expect(find.text('${bnTexts.commonMonthsDecember} ২০২৫'), findsOneWidget);
    expect(find.text('${bnTexts.commonMonthsFebruary} ২০২৬'), findsNothing);
  });

  testWidgets('paying goes from months to account to transaction number', (tester) async {
    await open(tester);
    await tapOn(tester, find.text(bnTexts.memberPayDuesPayNow));
    expect(find.text('${bnTexts.commonMonthsFebruary} ২০২৬'), findsWidgets);
    await tapOn(tester, find.widgetWithText(CheckboxListTile, bnTexts.memberPayDuesSelectAll));
    expect(find.text(taka(0)), findsOneWidget);
    await tapOn(tester, find.widgetWithText(CheckboxListTile, bnTexts.memberPayDuesSelectAll));
    await tapOn(tester, find.text(bnTexts.memberPayDuesContinue));
    expect(find.text(bnTexts.memberPayDuesSendTo), findsOneWidget);
    await tapOn(tester, find.text(bnTexts.memberPayDuesContinue));
    expect(find.widgetWithText(TextField, bnTexts.memberPayDuesTransactionRef), findsOneWidget);
    await tapOn(tester, find.text(bnTexts.memberPayDuesSubmit));
    expect(find.text(bnTexts.memberPayDuesTransactionRefError), findsOneWidget);
    await tapOn(tester, find.byTooltip(bnTexts.memberPayDuesClose));
    expect(find.text(bnTexts.memberPayDuesTitle), findsNothing);
  });

  testWidgets('dues that cannot be read offer to try again', (tester) async {
    api.answers.clear();
    await open(tester);
    expect(find.text(bnTexts.memberInstallmentsLoadError), findsOneWidget);
  });
}
