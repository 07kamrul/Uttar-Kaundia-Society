import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/domain/membership_entities.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/domain/finance_entities.dart';
import 'package:kaundia_app/features/management/pages/finance_management_page.dart';
import 'package:kaundia_app/features/registers/domain/fund_controls_entities.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/narrow.dart';
import '../../../support/pump_app.dart';
import 'finance_fixtures.dart';

const _offline = ApiException(type: ApiExceptionType.network);
ApiException _status(int code) => ApiException(type: ApiExceptionType.server, statusCode: code);

const _input = FinanceTransactionInput(
    txnDate: '2026-10-01', type: FinanceType.expense, categoryId: 5, amount: 10, description: 'd');

void main() {
  final bn = AppLocalizationsBn();
  late MockAdminRepo admin;
  late MockFinanceRepo finance;
  late List<FinanceTransaction> rows;

  setUpAll(() {
    registerFallbackValue(_input);
    registerFallbackValue(FinancePeriod.month);
  });

  setUp(() {
    admin = MockAdminRepo();
    finance = MockFinanceRepo();
    rows = [txn(1)];
    when(() => finance.adminTransactions(
          status: any(named: 'status'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          search: any(named: 'search'),
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        )).thenAnswer((_) async => FinanceLedgerPage(
          items: rows,
          total: rows.length,
          totals: const FinanceTotals(income: 0, expense: 0, net: 0),
        ));
    when(finance.overview).thenAnswer((_) async => overviewFixture);
    when(finance.categories).thenAnswer((_) async => financeCategories);
    when(finance.incomeSources).thenAnswer((_) async => const [
          IncomeSource(key: 'donation', bn: 'অনুদান', en: 'Donation', requiresJustification: false),
          IncomeSource(key: 'other_income', bn: 'অন্যান্য আয়', en: 'Other', requiresJustification: true),
        ]);
    when(finance.topDues).thenAnswer((_) async => const [
          ArrearItem(
              memberId: 4,
              fullName: 'করিম',
              monthsExpected: 3,
              expectedAmount: 300,
              paidAmount: 0,
              arrearsAmount: 300.5,
              inArrears: true),
        ]);
    when(() => finance.approveTransaction(any())).thenAnswer((_) async => txn(1));
    when(() => finance.secondaryApproveTransaction(any())).thenAnswer((_) async => txn(1));
    when(() => finance.createTransaction(any())).thenAnswer((_) async => txn(9));
    when(() => finance.updateTransaction(any(), any())).thenAnswer((_) async => txn(9));
  });

  FinanceManagementPage page({Set<String> permissions = const {}}) => FinanceManagementPage(
        adminRepository: admin,
        financeRepository: finance,
        permissions: permissions,
        pickReceipt: () async => (path: '/tmp/r.pdf', name: 'r.pdf'),
        now: () => DateTime.utc(2026, 10, 10),
      );

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) => tap(tester, find.byKey(Key(key)));

  Future<void> open(WidgetTester tester, {Set<String> permissions = const {}, int row = 1}) async {
    await pumpBn(tester, page(permissions: permissions));
    await tapKey(tester, 'financeRow_$row');
  }

  Future<void> pick(WidgetTester tester, String field, String option) async {
    await tapKey(tester, field);
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  group('overview', () {
    testWidgets('shows income, expense, net and balance to the last poisha', (tester) async {
      await pumpBn(tester, page());
      for (final amount in ['৳ ১,০০০.৫০', '৳ ১,৫০০.৭৫', '৳ ৯৯,৯৯৯.৯৯']) {
        expect(find.textContaining(amount), findsWidgets, reason: amount);
      }
      expect(find.textContaining('৫০০.২৫'), findsOneWidget);
      expect(find.text(bn.adminFinanceManagementOverviewDeficit), findsOneWidget);
    });

    testWidgets('the pending card filters the ledger', (tester) async {
      await pumpBn(tester, page());
      await tapKey(tester, 'financeViewPending');
      verify(() => finance.adminTransactions(
          status: FinanceStatus.pending,
          categoryId: null,
          dateFrom: '',
          dateTo: '',
          search: '',
          limit: 25,
          offset: 0)).called(1);
    });

    testWidgets('a failed summary says so and can be tried again', (tester) async {
      when(finance.overview).thenAnswer((_) async => throw _offline);
      await pumpBn(tester, page());
      expect(find.text(bn.adminFinanceManagementOverviewLoadFailed), findsOneWidget);
      when(finance.overview).thenAnswer((_) async => overviewFixture);
      await tapKey(tester, 'financeOverviewRetry');
      expect(find.text(bn.adminFinanceManagementOverviewLoadFailed), findsNothing);
    });

    testWidgets('dues are named only for who may see all members', (tester) async {
      await pumpBn(tester, page());
      expect(find.text('করিম'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await pumpBn(tester, page(permissions: {'member.view_all'}));
      expect(find.text('করিম'), findsOneWidget);
      expect(find.text('৳ ৩০০.৫০'), findsOneWidget);
    });
  });

  group('approval', () {
    testWidgets('is asked for first and names the amount', (tester) async {
      await open(tester);
      await tapKey(tester, 'financeApprove_1');
      expect(find.textContaining('৳ ১,৫০০.৭৫'), findsWidgets);
      expect(find.textContaining(bn.adminFinanceManagementModalsApproveTwoPerson), findsOneWidget);
      verifyNever(() => finance.approveTransaction(any()));
      await tap(tester, find.text(bn.adminFinanceManagementModalsApproveConfirm).last);
      verify(() => finance.approveTransaction(1)).called(1);
    });

    testWidgets('an expense without a receipt cannot be approved', (tester) async {
      rows = [txn(1, {'attachment_url': null})];
      await open(tester);
      expect(find.text(bn.adminFinanceManagementModalsApproveReceiptRequired), findsOneWidget);
      expect(find.byKey(const Key('financeApprove_1')), findsNothing);
    });

    testWidgets('the creator is told why somebody else must approve', (tester) async {
      when(() => finance.approveTransaction(any())).thenAnswer((_) async => throw _status(403));
      await open(tester);
      await tapKey(tester, 'financeApprove_1');
      await tap(tester, find.text(bn.adminFinanceManagementModalsApproveConfirm).last);
      expect(find.text(bn.adminFinanceManagementModalsApproveTwoPerson), findsOneWidget);
    });

    testWidgets('over the limit it waits for a second person', (tester) async {
      rows = [txn(1, awaitingSecond)];
      await open(tester);
      expect(find.text(bn.adminFinanceManagementActionsAwaitingSecondary), findsWidgets);
      expect(find.textContaining('সভাপতি'), findsOneWidget);
      expect(find.byKey(const Key('financeApprove_1')), findsNothing);
      expect(find.byKey(const Key('financeSecondApprove_1')), findsNothing, reason: 'no permission');
      expect(find.byKey(const Key('financeReject_1')), findsOneWidget);
    });

    testWidgets('the second approval needs its permission and a confirmation', (tester) async {
      rows = [txn(1, awaitingSecond)];
      await open(tester, permissions: {'fund.approve_secondary'});
      await tapKey(tester, 'financeSecondApprove_1');
      expect(find.textContaining(bn.adminFinanceManagementErrorsSecondApproverSame), findsOneWidget);
      verifyNever(() => finance.secondaryApproveTransaction(any()));
      await tap(tester, find.text(bn.adminFinanceManagementActionsSecondaryApprove).last);
      verify(() => finance.secondaryApproveTransaction(1)).called(1);
    });

    testWidgets('the first approver is told why the second approval was refused', (tester) async {
      rows = [txn(1, awaitingSecond)];
      when(() => finance.secondaryApproveTransaction(any())).thenAnswer((_) async => throw _status(409));
      await open(tester, permissions: {'fund.approve_secondary'});
      await tapKey(tester, 'financeSecondApprove_1');
      await tap(tester, find.text(bn.adminFinanceManagementActionsSecondaryApprove).last);
      expect(find.text(bn.adminFinanceManagementErrorsSecondApproverSame), findsOneWidget);
    });
  });

  group('other steps', () {
    testWidgets('a draft can be submitted, approved or rejected', (tester) async {
      rows = [txn(1, {'status': 'draft'})];
      when(() => finance.submitTransaction(any())).thenAnswer((_) async => txn(1));
      await open(tester);
      expect(find.byKey(const Key('financeApprove_1')), findsOneWidget);
      expect(find.byKey(const Key('financeReject_1')), findsOneWidget);
      await tapKey(tester, 'financeSubmit_1');
      verify(() => finance.submitTransaction(1)).called(1);
    });

    testWidgets('an approved row can be reversed, not rejected; after a week not edited', (tester) async {
      rows = [txn(1, {'status': 'approved', 'approved_at': '2026-10-01T00:00:00Z'})];
      await open(tester);
      expect(find.byKey(const Key('financeReverse_1')), findsOneWidget);
      expect(find.byKey(const Key('financeReject_1')), findsNothing);
      expect(find.byKey(const Key('financeEdit_1')), findsNothing);
      expect(find.text(bn.adminFinanceManagementLedgerEditWindowClosed), findsOneWidget);
    });

    for (final (name, status) in [('Reject', 'pending'), ('Reverse', 'approved'), ('Delete', 'pending')]) {
      testWidgets('$name needs a reason and keeps it after a failure', (tester) async {
        rows = [txn(1, {'status': status, 'approved_at': '2026-10-09T00:00:00Z'})];
        final reasons = <String>[];
        Future<FinanceTransaction> answer(Invocation call) async {
          reasons.add(call.positionalArguments[1] as String);
          if (reasons.length == 1) throw _offline;
          return txn(1);
        }

        when(() => finance.rejectTransaction(any(), any())).thenAnswer(answer);
        when(() => finance.reverseTransaction(any(), any())).thenAnswer(answer);
        when(() => finance.deleteTransaction(any(), any())).thenAnswer(answer);
        await open(tester);
        await tapKey(tester, 'finance${name}_1');
        await tapKey(tester, 'reasonSend');
        expect(find.text(bn.adminFinanceManagementErrorsReasonRequired), findsOneWidget);
        await tester.enterText(find.byKey(const Key('reasonField')), 'ভুল খাত');
        await tapKey(tester, 'reasonSend');
        expect(find.text(bn.apiErrorOffline), findsOneWidget);
        expect(find.text('ভুল খাত'), findsOneWidget);
        await tapKey(tester, 'reasonSend');
        expect(reasons, ['ভুল খাত', 'ভুল খাত']);
        expect(find.byKey(const Key('reasonField')), findsNothing);
      });
    }

    testWidgets('a report notice asks for its period before it is published', (tester) async {
      when(() => finance.publishReportNotice(any())).thenAnswer((_) async {});
      await pumpBn(tester, page());
      await tapKey(tester, 'financeNotice');
      verifyNever(() => finance.publishReportNotice(any()));
      await tap(tester, find.text(bn.adminFinanceManagementNoticeYear));
      await tapKey(tester, 'financeNoticeSend');
      verify(() => finance.publishReportNotice(FinancePeriod.year)).called(1);
    });

    testWidgets('details name the source, the foreign funding and both approvers', (tester) async {
      rows = [
        txn(1, {
          ...linkedIncome,
          'status': 'approved',
          'approved_by_name': 'সভাপতি',
          'approved_at': '2026-10-09T00:00:00Z',
          'second_approved_by_name': 'সম্পাদক',
          'second_approved_at': '2026-10-09T00:00:00Z',
        })
      ];
      await open(tester);
      for (final text in ['অন্যান্য আয়', 'GOV-1', 'সম্পাদক', 'মেলার আয়']) {
        expect(find.textContaining(text), findsWidgets, reason: text);
      }
    });
  });

  group('form', () {
    Future<void> openNew(WidgetTester tester, {Set<String> permissions = const {}}) async {
      await pumpBn(tester, page(permissions: permissions));
      await tap(tester, find.byType(FloatingActionButton));
    }

    FinanceTransactionInput created() =>
        verify(() => finance.createTransaction(captureAny())).captured.single as FinanceTransactionInput;

    testWidgets('says what is missing at each field', (tester) async {
      await openNew(tester);
      await tapKey(tester, 'financeSavePending');
      for (final text in [
        bn.adminFinanceManagementErrorsAmountRequired,
        bn.adminFinanceManagementErrorsDescriptionRequired,
        bn.adminFinanceManagementErrorsCategoryRequired,
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      verifyNever(() => finance.createTransaction(any()));
    });

    testWidgets('saves an expense as a draft, amount exactly as typed', (tester) async {
      await openNew(tester);
      await tap(tester, find.text(bn.adminFinanceManagementTypeExpense).last);
      await tester.enterText(find.byKey(const Key('financeAmount')), '১,২৫০.৫৫');
      await tester.enterText(find.byKey(const Key('financeDescription')), 'বালু');
      await pick(tester, 'financeCategory', 'মেরামত');
      expect(find.byKey(const Key('financeIncomeSource')), findsNothing);
      await tapKey(tester, 'financeSaveDraft');
      final input = created();
      expect([input.amount, input.status, input.categoryId, input.type],
          [1250.55, FinanceStatus.draft, 5, FinanceType.expense]);
      expect(find.byKey(const Key('financeAmount')), findsNothing);
    });

    testWidgets('some income sources and foreign money need more', (tester) async {
      await openNew(tester);
      await tester.enterText(find.byKey(const Key('financeAmount')), '100');
      await tester.enterText(find.byKey(const Key('financeDescription')), 'মেলা');
      await pick(tester, 'financeCategory', 'চাঁদা');
      await pick(tester, 'financeIncomeSource', 'অন্যান্য আয়');
      await tapKey(tester, 'financeForeign');
      await tapKey(tester, 'financeSavePending');
      expect(find.text(bn.adminFinanceManagementErrorsJustificationRequired), findsOneWidget);
      expect(find.text(bn.adminFinanceManagementErrorsGovRefRequired), findsOneWidget);
      await tester.enterText(find.byKey(const Key('financeJustification')), 'টিকিট');
      await tester.enterText(find.byKey(const Key('financeGovRef')), 'NGO-7');
      await tapKey(tester, 'financeSavePending');
      final input = created();
      expect([input.incomeSource, input.incomeJustification, input.isForeignFunding, input.governmentApprovalRef],
          ['other_income', 'টিকিট', true, 'NGO-7']);
    });

    testWidgets('a failed save keeps everything and a second tap is not sent', (tester) async {
      final running = Completer<FinanceTransaction>();
      when(() => finance.createTransaction(any())).thenAnswer((_) => running.future);
      await openNew(tester);
      await tester.enterText(find.byKey(const Key('financeAmount')), '100');
      await tester.enterText(find.byKey(const Key('financeDescription')), 'মেলা');
      await pick(tester, 'financeCategory', 'চাঁদা');
      final save = find.byKey(const Key('financeSavePending'));
      await tester.tap(save);
      await tester.pump();
      await tester.tap(save, warnIfMissed: false);
      await tester.pump();
      running.completeError(_offline);
      await tester.pumpAndSettle();
      verify(() => finance.createTransaction(any())).called(1);
      expect(find.text(bn.apiErrorOffline), findsOneWidget);
      expect(find.text('মেলা'), findsOneWidget);
    });

    testWidgets('when only the receipt failed, saving again does not enter the money twice', (tester) async {
      when(() => finance.uploadAttachment(any(), any())).thenAnswer((_) async => throw _offline);
      await openNew(tester);
      await tester.enterText(find.byKey(const Key('financeAmount')), '100');
      await tester.enterText(find.byKey(const Key('financeDescription')), 'মেলা');
      await pick(tester, 'financeCategory', 'চাঁদা');
      await tapKey(tester, 'financeReceipt');
      expect(find.text('r.pdf'), findsOneWidget);
      await tapKey(tester, 'financeSavePending');
      expect(find.textContaining(bn.adminFinanceManagementErrorsAttachmentFailed), findsOneWidget);
      when(() => finance.uploadAttachment(any(), any())).thenAnswer((_) async => txn(9));
      await tapKey(tester, 'financeSave');
      verify(() => finance.createTransaction(any())).called(1);
      verify(() => finance.updateTransaction(9, any())).called(1);
      expect(find.byKey(const Key('financeAmount')), findsNothing);
    });

    testWidgets('editing keeps an existing link; turning it into an expense drops it', (tester) async {
      rows = [txn(1, linkedIncome)];
      await open(tester);
      await tapKey(tester, 'financeEdit_1');
      expect(find.text(bn.adminFinanceManagementPaymentLinkAlreadyLinked('১২', bn.adminFinanceManagementSourceInstallment)),
          findsOneWidget);
      await tapKey(tester, 'financeSave');
      var input = verify(() => finance.updateTransaction(1, captureAny())).captured.single as FinanceTransactionInput;
      expect([input.linkedPaymentType, input.linkedPaymentId], [PaymentSourceType.installment, 12]);

      await tapKey(tester, 'financeEdit_1');
      await tap(tester, find.text(bn.adminFinanceManagementTypeExpense).last);
      await pick(tester, 'financeCategory', 'মেরামত');
      await tapKey(tester, 'financeSave');
      input = verify(() => finance.updateTransaction(1, captureAny())).captured.single as FinanceTransactionInput;
      expect([input.linkedPaymentType, input.linkedPaymentId, input.incomeSource], [null, null, null]);
    });

    testWidgets('a row in a retired category can still be edited', (tester) async {
      rows = [txn(1, {'category_id': 6, 'category_label': 'পুরোনো খাত'})];
      await open(tester);
      await tapKey(tester, 'financeEdit_1');
      await tapKey(tester, 'financeSave');
      final input = verify(() => finance.updateTransaction(1, captureAny())).captured.single as FinanceTransactionInput;
      expect(input.categoryId, 6);
    });

    testWidgets('picking a payment fills the form and links it; unticking removes the link', (tester) async {
      when(() => finance.unlinkedPayments(sourceType: any(named: 'sourceType'), search: any(named: 'search')))
          .thenAnswer((_) async => const [
                UnlinkedPayment(
                    sourceType: PaymentSourceType.costShare,
                    sourceId: 44,
                    memberName: 'রহিম',
                    amount: 750.25,
                    paidOn: '2026-09-15T00:00:00',
                    detail: 'রাস্তা')
              ]);
      await openNew(tester);
      await tapKey(tester, 'financeLink');
      await tester.enterText(find.byKey(const Key('financeLinkSearch')), 'রহিম');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      verify(() => finance.unlinkedPayments(sourceType: null, search: 'রহিম')).called(1);
      await tapKey(tester, 'financePayment_cost_share_44');
      expect(find.text('750.25'), findsOneWidget);
      expect(find.text('রাস্তা — রহিম'), findsOneWidget);
      await pick(tester, 'financeCategory', 'চাঁদা');
      await tapKey(tester, 'financeSavePending');
      final input = created();
      expect([input.linkedPaymentType, input.linkedPaymentId, input.txnDate, input.amount],
          [PaymentSourceType.costShare, 44, '2026-09-15', 750.25]);

      await tap(tester, find.byType(FloatingActionButton));
      await tapKey(tester, 'financeLink');
      await tapKey(tester, 'financePayment_cost_share_44');
      await tapKey(tester, 'financeLink');
      await pick(tester, 'financeCategory', 'চাঁদা');
      await tapKey(tester, 'financeSavePending');
      expect(created().linkedPaymentId, isNull);
    });

    testWidgets('a new category needs the settings permission and is picked at once', (tester) async {
      await openNew(tester);
      expect(find.byKey(const Key('financeNewCategory')), findsNothing);
      await tester.pumpWidget(const SizedBox());

      when(() => admin.createConfigListItem(
          category: any(named: 'category'),
          value: any(named: 'value'),
          label: any(named: 'label'))).thenAnswer((_) async => throw _offline);
      await openNew(tester, permissions: {'manage_system_config'});
      await tester.enterText(find.byKey(const Key('financeNewCategory')), 'মেলা খাত');
      await tapKey(tester, 'financeNewCategoryAdd');
      expect(find.text(bn.adminFinanceManagementErrorsCategoryAddFailed), findsOneWidget);
      expect(find.text('মেলা খাত'), findsOneWidget);

      when(() => admin.createConfigListItem(
          category: any(named: 'category'),
          value: any(named: 'value'),
          label: any(named: 'label'))).thenAnswer((_) async => const ConfigListItem(
          id: '12', category: 'c', value: 'v', label: 'মেলা খাত', sortOrder: 1, isActive: true));
      await tapKey(tester, 'financeNewCategoryAdd');
      verify(() => admin.createConfigListItem(
          category: 'finance_income_category', value: 'মেলা খাত', label: 'মেলা খাত')).called(2);
      await tester.enterText(find.byKey(const Key('financeAmount')), '100');
      await tester.enterText(find.byKey(const Key('financeDescription')), 'x');
      await tapKey(tester, 'financeSavePending');
      expect(created().categoryId, 12);
    });
  });

  group('small phone with large text', () {
    testWidgets('the page and an open row fit', (tester) async {
      rows = [txn(1, awaitingSecond), txn(2, linkedIncome)];
      await pumpNarrow(tester, page(permissions: {'fund.approve_secondary', 'member.view_all'}), height: 9000);
      await tapKey(tester, 'financeRow_1');
      await tapKey(tester, 'financeRow_2');
      expect(tester.takeException(), isNull);
    });

    testWidgets('the form fits', (tester) async {
      await pumpNarrow(tester, page(permissions: {'manage_system_config'}));
      await tap(tester, find.byType(FloatingActionButton));
      await tapKey(tester, 'financeForeign');
      expect(tester.takeException(), isNull);
    });
  });
}
