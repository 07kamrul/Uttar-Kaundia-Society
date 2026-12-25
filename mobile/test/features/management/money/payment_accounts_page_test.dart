import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/config/app_config.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/domain/payment_account_admin_entities.dart';
import 'package:kaundia_app/features/management/pages/payment_accounts_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/narrow.dart';
import '../../../support/pump_app.dart';
import 'payment_accounts_fixtures.dart';

const _duplicate = ApiException(
    type: ApiExceptionType.server, statusCode: 409, errorCode: 'DUPLICATE_ACCOUNT', message: 'DUPLICATE_ACCOUNT');

Finder _field(String name) => find.descendant(of: find.byKey(Key('accountField_$name')), matching: find.byType(TextFormField));

void main() {
  final bn = AppLocalizationsBn();
  late MockPaymentAccountsRepo repo;

  setUpAll(() {
    registerFallbackValue(bankInput);
    registerFallbackValue(MultipartFile.fromString(''));
  });

  setUp(() {
    repo = MockPaymentAccountsRepo();
    when(repo.list).thenAnswer((_) async => allAccounts);
    when(() => repo.setActive(any(), active: any(named: 'active'))).thenAnswer((_) async => bkashAccount);
  });

  Finder card(int id) => find.byKey(ValueKey('paymentAccount_$id'));

  Future<void> open(WidgetTester tester, {QrImagePicker? pickImage}) =>
      pumpBn(tester, PaymentAccountsPage(repository: repo, pickImage: pickImage));

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  group('list', () {
    testWidgets('shows name, masked number and status of every account', (tester) async {
      await open(tester);
      expect(find.text(bn.paymentAccountsTitle), findsOneWidget);
      expect(find.text('Sonali Bank ••••9012'), findsOneWidget);
      expect(find.text('${bn.paymentAccountsProvidersBkash} ••••1111'), findsOneWidget);
      expect(find.text('0123456789012'), findsNothing, reason: 'full numbers stay in the form');
      expect(find.descendant(of: card(1), matching: find.text(bn.paymentAccountsStatusActive)), findsOneWidget);
      expect(find.descendant(of: card(2), matching: find.text(bn.paymentAccountsStatusInactive)), findsOneWidget);
    });

    testWidgets('type and status chips narrow the list', (tester) async {
      await open(tester);
      await tapKey(tester, 'accountType_bank');
      expect(card(1), findsOneWidget);
      expect(card(3), findsNothing);
      await tapKey(tester, 'accountStatus_inactive');
      expect(card(1), findsNothing);
      expect(card(2), findsOneWidget);
      await tapKey(tester, 'accountType_mfs');
      expect(find.text(bn.commonNoData), findsOneWidget, reason: 'filters hide everything, the list is not empty');
      expect(find.text(bn.paymentAccountsEmpty), findsNothing);
    });

    testWidgets('no accounts at all shows the hint to add one', (tester) async {
      when(repo.list).thenAnswer((_) async => []);
      await open(tester);
      expect(find.text(bn.paymentAccountsEmpty), findsOneWidget);
    });

    testWidgets('a failed load shows a retry, never the server text', (tester) async {
      var calls = 0;
      when(repo.list).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback');
        return allAccounts;
      });
      await open(tester);
      expect(find.textContaining('Traceback'), findsNothing);
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(card(1), findsOneWidget);
    });

    testWidgets('up and down reorder within the type; the ends are disabled', (tester) async {
      when(() => repo.reorder(any())).thenAnswer((_) async => allAccounts);
      await open(tester);
      bool enabled(String key) => tester.widget<IconButton>(find.byKey(Key(key))).onPressed != null;
      expect(enabled('accountUp_1'), isFalse);
      expect(enabled('accountDown_2'), isFalse);
      await tapKey(tester, 'accountDown_3');
      verify(() => repo.reorder([1, 2, 4, 3])).called(1);
    });
  });

  group('activate / deactivate', () {
    testWidgets('asks first; cancelling sends nothing', (tester) async {
      await open(tester);
      await tapKey(tester, 'accountToggle_3');
      expect(find.text(bn.paymentAccountsConfirmDeactivateMessage('বিকাশ সমিতি')), findsOneWidget);
      await tester.tap(find.text(bn.commonCancel));
      await tester.pumpAndSettle();
      verifyNever(() => repo.setActive(any(), active: any(named: 'active')));
    });

    testWidgets('confirming deactivates', (tester) async {
      await open(tester);
      await tapKey(tester, 'accountToggle_3');
      await tester.tap(find.widgetWithText(FilledButton, bn.paymentAccountsActionsDeactivate).last);
      await tester.pumpAndSettle();
      verify(() => repo.setActive(3, active: false)).called(1);
    });

    testWidgets('the last active account of its type gets the stronger warning', (tester) async {
      await open(tester);
      await tapKey(tester, 'accountToggle_1');
      expect(find.text(bn.paymentAccountsConfirmDeactivateLastWarning('সোনালী ব্যাংক')), findsOneWidget);
    });

    testWidgets('an inactive account can be switched back on', (tester) async {
      await open(tester);
      await tapKey(tester, 'accountToggle_2');
      expect(find.text(bn.paymentAccountsConfirmActivateMessage('জনতা ব্যাংক')), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, bn.paymentAccountsActionsActivate).last);
      await tester.pumpAndSettle();
      verify(() => repo.setActive(2, active: true)).called(1);
    });

    testWidgets('a failure is told in plain words', (tester) async {
      when(() => repo.setActive(any(), active: any(named: 'active'))).thenThrow(const ApiException(
          type: ApiExceptionType.server, statusCode: 404, errorCode: 'PAYMENT_ACCOUNT_NOT_FOUND', message: 'x'));
      await open(tester);
      await tapKey(tester, 'accountToggle_3');
      await tester.tap(find.widgetWithText(FilledButton, bn.paymentAccountsActionsDeactivate).last);
      await tester.pumpAndSettle();
      expect(find.text(bn.paymentAccountsErrorsNotFound), findsOneWidget);
    });
  });

  group('form', () {
    Future<void> fillBank(WidgetTester tester) async {
      await tester.enterText(_field('label'), 'সোনালী ব্যাংক');
      await tester.enterText(_field('bankName'), 'Sonali Bank');
      await tester.enterText(_field('branchName'), 'Mirpur');
      await tester.enterText(_field('accountName'), 'Society Fund');
      await tester.enterText(_field('accountNumber'), '0123456789012');
      await tester.enterText(_field('routingNumber'), '200262984');
      await tester.pumpAndSettle();
    }

    testWidgets('a new bank account is checked, saved and closes the form', (tester) async {
      when(() => repo.create(any())).thenAnswer((_) async => bankAccount);
      await open(tester);
      await tapKey(tester, 'newPaymentAccount');
      expect(find.text(bn.paymentAccountsFormCreateTitle), findsOneWidget);
      await tapKey(tester, 'saveAccount');
      expect(find.text(bn.validationFieldRequired), findsNWidgets(5));
      expect(find.text(bn.paymentAccountsErrorsBankNameRequired), findsOneWidget);
      verifyNever(() => repo.create(any()));

      await fillBank(tester);
      await tapKey(tester, 'saveAccount');
      verify(() => repo.create(bankInput)).called(1);
      expect(find.text(bn.paymentAccountsFormCreateTitle), findsNothing);
      expect(find.text(bn.adminHelplineSaved), findsOneWidget);
    });

    testWidgets('mobile banking shows its own fields and keeps what was typed for the bank', (tester) async {
      when(() => repo.create(any())).thenAnswer((_) async => bkashAccount);
      await open(tester);
      await tapKey(tester, 'newPaymentAccount');
      await tester.enterText(_field('bankName'), 'Sonali Bank');
      await tapKey(tester, 'accountFormType_mfs');
      expect(_field('bankName'), findsNothing);
      expect(find.text(bn.paymentAccountsFormMfsNumberHint), findsOneWidget);

      await tester.enterText(_field('label'), 'বিকাশ');
      await tester.enterText(_field('mfsNumber'), '0171');
      await tapKey(tester, 'saveAccount');
      expect(find.text(bn.paymentAccountsErrorsMfsNumberInvalid), findsOneWidget);
      await tapKey(tester, 'accountFormType_bank');
      expect(tester.widget<TextFormField>(_field('bankName')).controller!.text, 'Sonali Bank');
      await tapKey(tester, 'accountFormType_mfs');
      await tester.enterText(_field('mfsNumber'), '01711111111');
      await tapKey(tester, 'saveAccount');
      final sent = verify(() => repo.create(captureAny())).captured.single as PaymentAccountInput;
      expect((sent.type, sent.label, sent.provider, sent.mfsNumber),
          (PaymentAccountType.mfs, 'বিকাশ', MfsProvider.bkash, '01711111111'));
    });

    testWidgets('edit is prefilled, cannot change the type and sends the new values', (tester) async {
      when(() => repo.update(any(), any())).thenAnswer((_) async => bkashAccount);
      await open(tester);
      await tapKey(tester, 'accountEdit_3');
      expect(find.text(bn.paymentAccountsFormEditTitle), findsOneWidget);
      expect(find.byKey(const Key('accountFormType_bank')), findsNothing);
      expect(tester.widget<TextFormField>(_field('mfsNumber')).controller!.text, '01711111111');
      await tester.enterText(_field('accountHolder'), '');
      await tapKey(tester, 'saveAccount');
      final sent = verify(() => repo.update(3, captureAny())).captured.single as PaymentAccountInput;
      expect(sent.accountHolder, '');
      expect(sent.accountKind, MfsAccountKind.merchant);
      expect(sent.provider, MfsProvider.bkash);
    });

    testWidgets('a refused save keeps the form and everything typed', (tester) async {
      when(() => repo.create(any())).thenThrow(_duplicate);
      await open(tester);
      await tapKey(tester, 'newPaymentAccount');
      await fillBank(tester);
      await tapKey(tester, 'saveAccount');
      expect(find.text(bn.paymentAccountsErrorsDuplicate), findsOneWidget);
      expect(find.text('DUPLICATE_ACCOUNT'), findsNothing);
      expect(tester.widget<TextFormField>(_field('accountNumber')).controller!.text, '0123456789012');
    });

    testWidgets('an old row error does not show up in a freshly opened form', (tester) async {
      when(() => repo.setActive(any(), active: any(named: 'active'))).thenThrow(_duplicate);
      await open(tester);
      await tapKey(tester, 'accountToggle_3');
      await tester.tap(find.widgetWithText(FilledButton, bn.paymentAccountsActionsDeactivate).last);
      await tester.pumpAndSettle();
      await tapKey(tester, 'newPaymentAccount');
      expect(find.descendant(of: find.byType(Form), matching: find.text(bn.paymentAccountsErrorsDuplicate)),
          findsNothing);
    });

    testWidgets('two quick taps send one request and the form cannot be closed meanwhile', (tester) async {
      final gate = Completer<AdminPaymentAccount>();
      when(() => repo.create(any())).thenAnswer((_) => gate.future);
      await open(tester);
      await tapKey(tester, 'newPaymentAccount');
      await fillBank(tester);
      final save = find.byKey(const Key('saveAccount'));
      await tester.tap(save);
      await tester.pump();
      await tester.tap(save, warnIfMissed: false);
      await tester.tap(find.byIcon(Icons.close), warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(bn.paymentAccountsFormCreateTitle), findsOneWidget);
      gate.complete(bankAccount);
      await tester.pumpAndSettle();
      verify(() => repo.create(any())).called(1);
      expect(find.text(bn.paymentAccountsFormCreateTitle), findsNothing);
    });
  });

  group('QR image', () {
    testWidgets('a saved picture is shown from the private uploads address', (tester) async {
      await open(tester);
      await tapKey(tester, 'accountEdit_3');
      final shown = tester.widget<Image>(find.byType(Image)).image as NetworkImage;
      expect(shown.url, AppConfig.fileUrl('uploads/payment_accounts/qr/a.png'));
    });

    testWidgets('an account without a picture shows none', (tester) async {
      await open(tester);
      await tapKey(tester, 'accountEdit_1');
      expect(find.byType(Image), findsNothing);
    });

    late File image;
    setUp(() {
      image = File('${Directory.systemTemp.createTempSync('qr_').path}/qr.png')..writeAsBytesSync([1, 2, 3]);
      addTearDown(() => image.parent.deleteSync(recursive: true));
    });

    testWidgets('the picked file is uploaded and a dropped image is admitted', (tester) async {
      when(() => repo.uploadQr(any())).thenAnswer((_) async => 'uploads/qr/new.png');
      when(() => repo.update(any(), any(), qrImagePath: any(named: 'qrImagePath')))
          .thenAnswer((_) async => bkashAccount);
      await open(tester, pickImage: () async => (path: image.path, name: 'qr.png'));
      await tapKey(tester, 'accountEdit_3');
      await tapKey(tester, 'pickQr');
      expect(find.text('qr.png'), findsOneWidget);
      await tapKey(tester, 'saveAccount');
      final file = verify(() => repo.uploadQr(captureAny())).captured.single as MultipartFile;
      expect(file.filename, 'qr.png');
      expect(find.text(bn.paymentAccountsFormQrNotKept), findsOneWidget);
    });

    testWidgets('a file over the limit is refused before anything is sent', (tester) async {
      image.writeAsBytesSync(List.filled(5 * 1024 * 1024 + 1, 0));
      await open(tester, pickImage: () async => (path: image.path, name: 'qr.png'));
      await tapKey(tester, 'accountEdit_3');
      await tapKey(tester, 'pickQr');
      expect(find.text(bn.apiErrorFileTooLarge), findsOneWidget);
      expect(find.text('qr.png'), findsNothing);
    });
  });

  group('small phone, 200% text', () {
    testWidgets('list and forms do not overflow', (tester) async {
      await pumpNarrow(tester, PaymentAccountsPage(repository: repo));
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'accountEdit_1');
      expect(find.text(bn.paymentAccountsFormEditTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tapKey(tester, 'accountEdit_3');
      expect(tester.takeException(), isNull);
    });
  });
}
