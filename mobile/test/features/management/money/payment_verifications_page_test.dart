import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/domain/bulk_entities.dart';
import 'package:kaundia_app/features/management/domain/cost_share_verification_entities.dart';
import 'package:kaundia_app/features/management/domain/finance_mappers.dart';
import 'package:kaundia_app/features/management/domain/other_fee_verification_entities.dart';
import 'package:kaundia_app/features/management/pages/payment_verifications_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/narrow.dart';
import '../../../support/pump_app.dart';
import 'verification_fixtures.dart';

const _reviewed = ApiException(type: ApiExceptionType.server, statusCode: 409, errorCode: 'ALREADY_REVIEWED');

void main() {
  final bn = AppLocalizationsBn();
  late MockInstallmentPayments installments;
  late MockCostSharePayments shares;
  late MockOtherFeePayments others;

  final first = installmentJson(1).toAdminPaymentEntity();
  final second = installmentJson(2, amount: '1000.10', method: 'nagad').toAdminPaymentEntity();

  setUpAll(() => registerFallbackValue(OtherFeeKind.fee));

  setUp(() {
    installments = MockInstallmentPayments();
    shares = MockCostSharePayments();
    others = MockOtherFeePayments();
    when(() => installments.listForAdmin(status: any(named: 'status'))).thenAnswer((_) async => [first, second]);
    when(() => shares.list(status: any(named: 'status')))
        .thenAnswer((_) async => [AdminCostSharePayment.fromJson(costShareJson(4))]);
    when(() => others.list(status: any(named: 'status')))
        .thenAnswer((_) async => [AdminOtherFeePayment.fromJson(otherFeeJson(4, 'picnic'))]);
    when(shares.pendingCounts).thenAnswer((_) async => noCounts);
    when(() => installments.approve(any())).thenAnswer((_) async => first);
    when(() => installments.reject(any(), any())).thenAnswer((_) async => first);
  });

  PaymentVerificationsPage page() => PaymentVerificationsPage(
        repository: installments,
        costShareRepository: shares,
        otherFeeRepository: others,
        otherFeesEnabled: true,
        bulkEnabled: true,
      );

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Finder inCard(String key, String text) =>
      find.descendant(of: find.byKey(Key(key)), matching: find.textContaining(text));

  group('list', () {
    testWidgets('a card says what was paid, how, when and into which account', (tester) async {
      await pumpBn(tester, page());
      const card = 'installmentCard_2';
      expect(inCard(card, '৳ ১,০০০.১০'), findsOneWidget, reason: 'never rounded');
      expect(inCard(card, 'Sonali Bank ••••9012'), findsOneWidget);
      expect(inCard(card, 'নগদ'), findsOneWidget);
      expect(inCard(card, 'TRX2'), findsOneWidget);
      expect(inCard(card, '১ অক্টোবর ২০২৬'), findsOneWidget);
      expect(inCard(card, '২ অক্টোবর ২০২৬'), findsOneWidget);
      expect(inCard(card, 'সেপ্টেম্বর ২০২৬'), findsOneWidget);
      expect(inCard(card, bn.adminPaymentVerificationsNoProof), findsOneWidget);
    });

    testWidgets('a cost share shows what is left to pay', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'pvTab_cost_share');
      expect(inCard('costShareCard_4', bn.adminPaymentVerificationsRemaining), findsOneWidget);
      expect(inCard('costShareCard_4', '৳ ৮০০'), findsOneWidget);
    });

    testWidgets('search and method narrow the list; clearing also empties the box', (tester) async {
      await pumpBn(tester, page());
      final box = find.byKey(const Key('verificationSearch'));
      await tester.enterText(box, 'trx2');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('installmentCard_1')), findsNothing);
      await tapText(tester, bn.adminPaymentVerificationsMethodsCash);
      expect(find.text(bn.adminPaymentVerificationsNoMatch), findsOneWidget);
      await tapText(tester, bn.adminPaymentVerificationsClearFilters);
      expect(tester.widget<TextField>(box).controller!.text, isEmpty);
      expect(find.byKey(const Key('installmentCard_1')), findsOneWidget);
    });

    testWidgets('nothing pending and nothing with a status read differently', (tester) async {
      when(() => installments.listForAdmin(status: any(named: 'status'))).thenAnswer((_) async => []);
      await pumpBn(tester, page());
      expect(find.text(bn.adminPaymentVerificationsEmptyQueue), findsOneWidget);
      await tapText(tester, bn.commonStatusApproved);
      expect(find.text(bn.adminPaymentVerificationsEmptyStatus), findsOneWidget);
    });

    testWidgets('a failed load offers a retry', (tester) async {
      var calls = 0;
      when(() => installments.listForAdmin(status: any(named: 'status')))
          .thenAnswer((_) async => ++calls == 1 ? throw _reviewed : [first]);
      await pumpBn(tester, page());
      expect(find.text(bn.adminPaymentVerificationsLoadError), findsOneWidget);
      await tapText(tester, bn.commonRetry);
      expect(find.byKey(const Key('installmentCard_1')), findsOneWidget);
    });

    testWidgets('the TrxID can be copied', (tester) async {
      Object? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'];
        return null;
      });
      await pumpBn(tester, page());
      await tapKey(tester, 'copyTrx_installment:1');
      expect(copied, 'TRX1');
      expect(find.text(bn.adminPaymentVerificationsCopied), findsOneWidget);
    });
  });

  group('decisions on the card', () {
    testWidgets('approve asks first and repeats member and amount', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'installmentApprove_2');
      final dialog = find.byType(AlertDialog);
      expect(find.descendant(of: dialog, matching: find.textContaining('৳ ১,০০০.১০')), findsOneWidget);
      expect(find.descendant(of: dialog, matching: find.textContaining('রহিম উদ্দিন')), findsOneWidget);
      await tapText(tester, bn.adminConsoleBulkConfirmNo);
      verifyNever(() => installments.approve(any()));

      await tapKey(tester, 'installmentApprove_2');
      await tapText(tester, bn.adminConsoleBulkConfirmYes);
      verify(() => installments.approve(2)).called(1);
      expect(find.byKey(const Key('installmentCard_2')), findsNothing);
      verify(shares.pendingCounts).called(2);
    });

    testWidgets('a refused approval says why and reads the list again', (tester) async {
      when(() => installments.approve(any())).thenAnswer((_) async => throw _reviewed);
      await pumpBn(tester, page());
      await tapKey(tester, 'installmentApprove_1');
      await tapText(tester, bn.adminConsoleBulkConfirmYes);
      expect(find.text(bn.apiErrorAlreadyReviewed), findsOneWidget);
      verify(() => installments.listForAdmin(status: 'pending')).called(2);
    });

    testWidgets('a failed rejection keeps the typed reason', (tester) async {
      when(() => installments.reject(any(), any()))
          .thenAnswer((_) async => throw const ApiException(type: ApiExceptionType.network));
      await pumpBn(tester, page());
      await tapKey(tester, 'installmentReject_1');
      await tester.enterText(find.byKey(const Key('reasonField')), 'স্টেটমেন্টে নেই');
      await tapKey(tester, 'reasonSend');
      expect(find.text(bn.apiErrorOffline), findsOneWidget);
      expect(find.text('স্টেটমেন্টে নেই'), findsOneWidget);
      when(() => installments.reject(any(), any())).thenAnswer((_) async => first);
      await tapKey(tester, 'reasonSend');
      verify(() => installments.reject(1, 'স্টেটমেন্টে নেই')).called(2);
      expect(find.byKey(const Key('installmentCard_1')), findsNothing);
    });
  });

  group('review sheet', () {
    testWidgets('shows items, note and a checklist that is never sent; accepting asks and closes', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'installmentReview_1');
      final sheet = find.byKey(const Key('verificationSheet'));
      Finder text(String t) => find.descendant(of: sheet, matching: find.textContaining(t));
      expect(text('৳ ২৫০.২৫'), findsOneWidget);
      expect(text('অক্টোবরের চাঁদা'), findsOneWidget);
      expect(text(bn.adminPaymentVerificationsDrawerNoProof), findsOneWidget);
      expect(text('০/৩'), findsOneWidget);
      await tapText(tester, bn.adminPaymentVerificationsChecklistAmount);
      expect(text('১/৩'), findsOneWidget);

      await tapKey(tester, 'sheetAccept');
      await tapText(tester, bn.adminConsoleBulkConfirmYes);
      verify(() => installments.approve(1)).called(1);
      expect(sheet, findsNothing);
    });

    testWidgets('a failure stays in the sheet', (tester) async {
      when(() => installments.approve(any())).thenAnswer((_) async => throw _reviewed);
      await pumpBn(tester, page());
      await tapKey(tester, 'installmentReview_1');
      await tapKey(tester, 'sheetAccept');
      await tapText(tester, bn.adminConsoleBulkConfirmYes);
      expect(find.byKey(const Key('verificationSheet')), findsOneWidget);
      expect(find.text(bn.apiErrorAlreadyReviewed), findsOneWidget);
    });

    testWidgets('rejecting from the sheet closes it', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'installmentReview_1');
      await tapKey(tester, 'sheetReject');
      await tester.enterText(find.byKey(const Key('reasonField')), 'ভুল আইডি');
      await tapKey(tester, 'reasonSend');
      verify(() => installments.reject(1, 'ভুল আইডি')).called(1);
      expect(find.byKey(const Key('verificationSheet')), findsNothing);
    });

    testWidgets('a reviewed payment has reason and details but nothing to decide', (tester) async {
      when(() => installments.listForAdmin(status: 'rejected')).thenAnswer((_) async => [
            {...installmentJson(1), 'status': 'rejected', 'rejection_reason': 'টাকা আসেনি'}.toAdminPaymentEntity()
          ]);
      await pumpBn(tester, page());
      await tapText(tester, bn.commonStatusRejected);
      expect(find.byKey(const Key('installmentApprove_1')), findsNothing);
      expect(find.byType(Checkbox), findsNothing);
      await tapKey(tester, 'installmentReview_1');
      expect(find.textContaining('টাকা আসেনি'), findsNWidgets(2));
      expect(find.byKey(const Key('sheetAccept')), findsNothing);
      expect(find.text(bn.adminPaymentVerificationsChecklistTitle), findsNothing);
    });

    testWidgets('an image proof can be zoomed and turned; a PDF only opened', (tester) async {
      when(() => installments.listForAdmin(status: any(named: 'status'))).thenAnswer((_) async => [
            installmentJson(1, proof: 'uploads/p/a.jpg').toAdminPaymentEntity(),
            installmentJson(2, proof: 'uploads/p/a.pdf').toAdminPaymentEntity(),
          ]);
      await pumpBn(tester, page());
      await tapKey(tester, 'installmentReview_1');
      IconButton button(String key) => tester.widget(find.byKey(Key(key)));
      expect(button('proofZoomOut').onPressed, isNull);
      for (var i = 0; i < 4; i++) {
        await tapKey(tester, 'proofZoomIn');
      }
      expect(button('proofZoomIn').onPressed, isNull, reason: 'at most three times');
      await tapKey(tester, 'proofRotate');
      expect(tester.widget<RotatedBox>(find.byKey(const Key('proofTurn'))).quarterTurns, 1);
      Navigator.of(tester.element(find.byKey(const Key('verificationSheet')))).pop();
      await tester.pumpAndSettle();

      await tapKey(tester, 'installmentReview_2');
      expect(find.byKey(const Key('proofRotate')), findsNothing);
      await tapKey(tester, 'proofOpen');
      expect(find.text(bn.attachmentViewerDownloadOpen), findsOneWidget);
    });
  });

  group('bulk', () {
    testWidgets('select all over two queues, one request, one total', (tester) async {
      when(() => shares.bulkApprove(any(),
              expectedCount: any(named: 'expectedCount'), expectedTotal: any(named: 'expectedTotal')))
          .thenAnswer((_) async => const BulkApproveResult(batchId: 'b', approvedCount: 3, approvedTotal: '1800.60'));
      await pumpBn(tester, page());
      await tapKey(tester, 'verificationSelectAll');
      await tapKey(tester, 'pvTab_cost_share');
      await tapKey(tester, 'costShareSelect_4');
      expect(find.text(bn.bulkSelectedBar('৩', '৳ ১,৮০০.৬০')), findsOneWidget);
      await tapText(tester, bn.bulkApproveAction);
      await tapText(tester, bn.bulkConfirmYes);
      verify(() => shares.bulkApprove([
            {'kind': 'installment', 'id': 1},
            {'kind': 'installment', 'id': 2},
            {'kind': 'cost_share', 'id': 4},
          ], expectedCount: 3, expectedTotal: '1800.60')).called(1);
      expect(find.text(bn.bulkResultAllOk('৩')), findsOneWidget);
    });

    testWidgets('the ticks can be cleared', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'verificationSelectAll');
      await tapKey(tester, 'verificationClearSelection');
      expect(find.text(bn.bulkApproveAction), findsNothing);
    });
  });

  testWidgets('fits a 320dp phone with 200% text, sheet and bulk bar included', (tester) async {
    await pumpNarrow(tester, page());
    await tapKey(tester, 'bulkSelect_1');
    await tapKey(tester, 'installmentReview_1');
    expect(find.byKey(const Key('verificationSheet')), findsOneWidget);
  });
}
