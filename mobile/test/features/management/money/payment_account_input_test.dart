import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/domain/payment_account_admin_entities.dart';
import 'package:kaundia_app/features/management/presentation/payment_account_texts.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';

import 'payment_accounts_fixtures.dart';

ApiException _pydantic(String code, {String field = 'body'}) => ApiException(
      type: ApiExceptionType.validation,
      statusCode: 422,
      fieldErrors: {field: 'Value error, $code'},
      message: 'Value error, $code',
    );

void main() {
  final bn = AppLocalizationsBn();

  group('input rules match the backend', () {
    test('a complete bank or mobile account has no problems', () {
      expect(bankInput.problems, isEmpty);
      expect(mfsInput.problems, isEmpty);
    });

    test('a bank account needs name, bank, branch, account name, number and routing', () {
      const empty = PaymentAccountInput(type: PaymentAccountType.bank, label: '  ');
      expect(empty.problems, {
        PaymentAccountField.label: PaymentAccountProblem.required,
        PaymentAccountField.bankName: PaymentAccountProblem.required,
        PaymentAccountField.branchName: PaymentAccountProblem.required,
        PaymentAccountField.accountName: PaymentAccountProblem.required,
        PaymentAccountField.accountNumber: PaymentAccountProblem.required,
        PaymentAccountField.routingNumber: PaymentAccountProblem.required,
      });
    });

    test('a mobile account needs a name and a valid number only', () {
      const empty = PaymentAccountInput(type: PaymentAccountType.mfs, label: '');
      expect(empty.problems, {
        PaymentAccountField.label: PaymentAccountProblem.required,
        PaymentAccountField.mfsNumber: PaymentAccountProblem.required,
      });
      expect(mfsInput.copyWith(mfsNumber: '0171').problems, {
        PaymentAccountField.mfsNumber: PaymentAccountProblem.invalidMobile,
      });
      expect(mfsInput.copyWith(mfsNumber: '01211111111').problems.values, [PaymentAccountProblem.invalidMobile]);
    });

    test('account number: digits only, 6 to 24 of them, Bangla digits allowed', () {
      Map<PaymentAccountField, PaymentAccountProblem> check(String number) =>
          bankInput.copyWith(accountNumber: number).problems;
      expect(check('১২৩৪৫৬'), isEmpty);
      expect(check('1071 1937-60001'), isEmpty, reason: 'separators are removed');
      expect(check('12A456'), {PaymentAccountField.accountNumber: PaymentAccountProblem.notDigits});
      expect(check('12345'), {PaymentAccountField.accountNumber: PaymentAccountProblem.wrongLength});
      expect(check('1' * 24), isEmpty);
      expect(check('1' * 25), {PaymentAccountField.accountNumber: PaymentAccountProblem.wrongLength});
    });

    test('routing number is exactly nine digits', () {
      expect(bankInput.copyWith(routingNumber: '২০০২৬২৯৮৪').problems, isEmpty);
      expect(bankInput.copyWith(routingNumber: '20026298').problems,
          {PaymentAccountField.routingNumber: PaymentAccountProblem.invalidRouting});
      expect(bankInput.copyWith(routingNumber: '20026298X').problems,
          {PaymentAccountField.routingNumber: PaymentAccountProblem.invalidRouting});
    });
  });

  group('server codes become plain text', () {
    final texts = {
      'PAYMENT_ACCOUNT_TYPE_INVALID': bn.paymentAccountsErrorsTypeInvalid,
      'BANK_NAME_REQUIRED': bn.paymentAccountsErrorsBankNameRequired,
      'ACCOUNT_NUMBER_INVALID': bn.paymentAccountsErrorsAccountNumberInvalid,
      'ROUTING_NUMBER_INVALID': bn.paymentAccountsErrorsRoutingNumberInvalid,
      'MFS_NUMBER_INVALID': bn.paymentAccountsErrorsMfsNumberInvalid,
    };

    test('from the 422 "Value error, CODE" list shape', () {
      texts.forEach((code, text) {
        expect(paymentAccountErrorMessage(bn, _pydantic(code)), text, reason: code);
        expect(paymentAccountErrorMessage(bn, _pydantic(code, field: 'account_number')), text, reason: code);
      });
    });

    test('missing fields name the field', () {
      final missing = {
        'LABEL_REQUIRED': bn.paymentAccountsFormLabel,
        'BRANCH_NAME_REQUIRED': bn.paymentAccountsFormBranchName,
        'ACCOUNT_NAME_REQUIRED': bn.paymentAccountsFormAccountName,
        'ACCOUNT_NUMBER_REQUIRED': bn.paymentAccountsFormAccountNumber,
        'ROUTING_NUMBER_REQUIRED': bn.paymentAccountsFormRoutingNumber,
        'MFS_NUMBER_REQUIRED': bn.paymentAccountsFormMfsNumber,
      };
      missing.forEach((code, label) {
        expect(paymentAccountErrorMessage(bn, _pydantic(code)), '$label: ${bn.validationFieldRequired}', reason: code);
      });
    });

    test('from the bare 404 / 409 detail', () {
      String message(String code, int status) => paymentAccountErrorMessage(
          bn, ApiException(type: ApiExceptionType.server, statusCode: status, errorCode: code, message: code));
      expect(message('DUPLICATE_ACCOUNT', 409), bn.paymentAccountsErrorsDuplicate);
      expect(message('PAYMENT_ACCOUNT_NOT_FOUND', 404), bn.paymentAccountsErrorsNotFound);
      expect(message('PAYMENT_ACCOUNT_TYPE_MISMATCH', 422), bn.paymentAccountsErrorsTypeMismatch);
      expect(message('PAYMENT_ACCOUNT_INACTIVE', 422), bn.paymentAccountsErrorsInactive);
    });

    test('codes without their own text get the neutral "could not save"', () {
      for (final code in ['PAYMENT_ACCOUNT_PROVIDER_INVALID', 'PAYMENT_ACCOUNT_KIND_INVALID', 'PAYMENT_ACCOUNT_STATUS_INVALID']) {
        expect(paymentAccountErrorMessage(bn, _pydantic(code)), bn.paymentAccountsErrorsSaveFailed, reason: code);
      }
    });

    test('raw server text is never shown', () {
      const crash = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback (most recent');
      expect(paymentAccountErrorMessage(bn, crash), bn.apiErrorServer);
      expect(paymentAccountErrorMessage(bn, const ApiException(type: ApiExceptionType.network)), bn.apiErrorOffline);
      expect(paymentAccountErrorMessage(bn, StateError('x')), bn.apiErrorUnknown);
    });
  });
}
