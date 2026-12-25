import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/domain/fee_payment_entities.dart';
import 'package:kaundia_app/features/management/pages/fees_management_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:kaundia_app/shared/widgets/widgets.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/narrow.dart';
import '../../../support/pump_app.dart';
import 'fees_fixtures.dart';

void main() {
  final bn = AppLocalizationsBn();
  late MockFeePaymentsRepo payments;
  late MockFeeTypesRepo types;

  setUpAll(() => registerFallbackValue(const FeePaymentsFilter()));

  setUp(() {
    payments = MockFeePaymentsRepo();
    types = MockFeeTypesRepo();
    when(() => payments.list(any())).thenAnswer((_) async => ledger);
    when(types.list).thenAnswer((_) async => allFeeTypes);
  });

  Widget page({String? feeType}) =>
      FeesManagementPage(initialFeeType: feeType, payments: payments, feeTypes: types);

  Finder card(int id) => find.byKey(ValueKey('feePayment_$id'));
  Finder inCard(int id, String text) => find.descendant(of: card(id), matching: find.text(text));

  FeePaymentsFilter lastFilter() => verify(() => payments.list(captureAny())).captured.last as FeePaymentsFilter;

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.byKey(const Key('feeTypeFilter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  group('ledger', () {
    testWidgets('shows exact amounts, Bangla dates, translated method and fee', (tester) async {
      await pumpBn(tester, page());
      expect(find.text(bn.adminFeesManagementTitle), findsOneWidget);
      expect(inCard(12, 'রহিম উদ্দিন'), findsOneWidget);
      expect(inCard(12, bn.memberFeesTypesMaintenanceLabel), findsOneWidget);
      expect(inCard(12, '৳ ১,২৩৪.৫০'), findsOneWidget);
      expect(inCard(12, '৫ অক্টোবর ২০২৬'), findsOneWidget);
      expect(inCard(12, bn.adminPaymentVerificationsMethodsBkash), findsOneWidget);
      expect(inCard(12, 'RC-9'), findsOneWidget);
      expect(inCard(12, 'অক্টোবর মাসের'), findsOneWidget);
      expect(inCard(12, bn.commonStatusApproved), findsOneWidget);
    });

    testWidgets('a picnic row without a name shows the member number, heads and its status', (tester) async {
      await pumpBn(tester, page());
      expect(inCard(-4, '#৯'), findsOneWidget);
      expect(inCard(-4, bn.memberFeesTypesPicnicLabel), findsOneWidget);
      expect(inCard(-4, '৳ ৯০০'), findsOneWidget);
      expect(inCard(-4, bn.adminPicnicPaymentsHeadsColumn), findsOneWidget);
      expect(inCard(-4, '২'), findsOneWidget);
      expect(inCard(-4, bn.commonStatusPending), findsOneWidget,
          reason: 'the total counts approved rows only, so an open row must say so');
    });

    testWidgets('a rejected row shows why', (tester) async {
      when(() => payments.list(any())).thenAnswer((_) async => FeePaymentsLedger.fromApi({
            'items': [
              {...feeRowJson, 'status': 'rejected', 'rejection_reason': 'রসিদ মেলেনি'}
            ],
            'total_collected': 0,
            'count': 1,
          }));
      await pumpBn(tester, page());
      expect(inCard(12, bn.commonStatusRejected), findsOneWidget);
      expect(inCard(12, 'রসিদ মেলেনি'), findsOneWidget);
    });

    testWidgets('totals come from the server, never rounded', (tester) async {
      await pumpBn(tester, page());
      final totals = find.byKey(const Key('feeTotals'));
      expect(find.descendant(of: totals, matching: find.text('৳ ১,২৩৪.৫০')), findsOneWidget);
      expect(find.descendant(of: totals, matching: find.text('২')), findsOneWidget);
    });

    testWidgets('no rows shows the empty text', (tester) async {
      when(() => payments.list(any())).thenAnswer((_) async => emptyLedger);
      await pumpBn(tester, page());
      expect(find.text(bn.adminFeesManagementEmptyState), findsOneWidget);
    });

    testWidgets('a failure shows a retry and neither totals nor server text', (tester) async {
      var calls = 0;
      when(() => payments.list(any())).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback');
        return ledger;
      });
      await pumpBn(tester, page());
      expect(find.text(bn.adminFeesManagementLoadError), findsOneWidget);
      expect(find.byKey(const Key('feeTotals')), findsNothing);
      expect(find.textContaining('Traceback'), findsNothing);
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(card(12), findsOneWidget);
    });
  });

  group('filters', () {
    testWidgets('are sent only on Apply, with Bangla digits accepted', (tester) async {
      await pumpBn(tester, page());
      clearInteractions(payments);
      await choose(tester, 'গেট ফি');
      await tester.enterText(find.byKey(const Key('feeMemberFilter')), '১২');
      await tester.pumpAndSettle();
      verifyNever(() => payments.list(any()));
      await tapKey(tester, 'feeFiltersApply');
      expect(lastFilter(), const FeePaymentsFilter(feeType: 'gate_fee', memberId: 12));
    });

    testWidgets('offer the known fees, the catalogue and fees only found in the rows', (tester) async {
      when(() => payments.list(any())).thenAnswer((_) async => FeePaymentsLedger.fromApi({
            'items': [
              {...feeRowJson, 'fee_type': 'old_gate_money'}
            ],
            'total_collected': 0,
            'count': 1,
          }));
      await pumpBn(tester, page());
      expect(inCard(12, 'Old Gate Money'), findsOneWidget);
      await tester.tap(find.byKey(const Key('feeTypeFilter')));
      await tester.pumpAndSettle();
      for (final label in [
        bn.adminFeesManagementAllTypes,
        bn.memberFeesTypesInstallmentLabel,
        bn.memberFeesTypesDonationLabel,
        'মাসিক চাঁদা',
        'ত্রাণ তহবিল',
        'Old Gate Money',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
    });

    testWidgets('Reset empties every field and loads everything', (tester) async {
      await pumpBn(tester, page(feeType: 'picnic'));
      expect(lastFilter(), const FeePaymentsFilter(feeType: 'picnic'));
      await tester.enterText(find.byKey(const Key('feeMemberFilter')), '7');
      await tapKey(tester, 'feeFiltersReset');
      expect(lastFilter(), const FeePaymentsFilter());
      expect(tester.widget<TextField>(find.byKey(const Key('feeMemberFilter'))).controller!.text, isEmpty);
      expect(
          find.descendant(
              of: find.byKey(const Key('feeTypeFilter')), matching: find.text(bn.adminFeesManagementAllTypes)),
          findsOneWidget);
    });

    testWidgets('a chosen date shows in Bangla, goes out as ISO and can be cleared', (tester) async {
      await pumpBn(tester, page());
      clearInteractions(payments);
      await tapKey(tester, 'feeDateFrom');
      await tester.tap(find.text(MaterialLocalizations.of(tester.element(find.byType(Dialog))).okButtonLabel));
      await tester.pumpAndSettle();
      await tapKey(tester, 'feeFiltersApply');
      final now = DateTime.now();
      final iso = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      expect(lastFilter(), FeePaymentsFilter(dateFrom: iso));
      await tester.tap(find.descendant(
          of: find.byKey(const Key('feeDateFrom')), matching: find.byIcon(Icons.close)));
      await tester.pumpAndSettle();
      await tapKey(tester, 'feeFiltersApply');
      expect(lastFilter(), const FeePaymentsFilter());
    });

    testWidgets('an unknown linked fee type does not break the filter', (tester) async {
      await pumpBn(tester, page(feeType: 'some_thing'));
      expect(lastFilter(), const FeePaymentsFilter(feeType: 'some_thing'));
      expect(find.descendant(of: find.byKey(const Key('feeTypeFilter')), matching: find.text('Some Thing')),
          findsOneWidget);
    });

    testWidgets('both buttons wait while a request is running', (tester) async {
      final slow = Completer<FeePaymentsLedger>();
      await pumpBn(tester, page());
      when(() => payments.list(any())).thenAnswer((_) => slow.future);
      await choose(tester, 'গেট ফি');
      await tester.tap(find.byKey(const Key('feeFiltersApply')));
      await tester.pump();
      AppButton button(String key) => tester.widget<AppButton>(find.byKey(Key(key)));
      expect(button('feeFiltersApply').loading, isTrue);
      expect(button('feeFiltersReset').onPressed, isNull);
      expect(find.byKey(const Key('feeTotals')), findsNothing, reason: 'old totals must not pass for new ones');
      slow.complete(ledger);
      await tester.pumpAndSettle();
      expect(card(12), findsOneWidget);
    });
  });

  testWidgets('fits a 320dp phone with 200% text', (tester) async {
    await pumpNarrow(tester, page());
    expect(card(-4), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
