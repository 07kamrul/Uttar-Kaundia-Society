import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/member/data/payment_repository.dart';
import 'package:kaundia_app/features/member/data/payments_repository.dart';
import 'package:kaundia_app/features/member/domain/merged_payment_entities.dart';
import 'package:kaundia_app/features/member/domain/payment_entities.dart';
import 'package:kaundia_app/features/member/presentation/bloc/pay_flow_cubit.dart';
import 'package:kaundia_app/features/registration/domain/registration_form.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/society_accounts.dart';

class _MockApiClient extends Mock implements ApiClient {}

/// The server refuses a bank or mobile-banking payment that does not name the
/// account it was paid into (PAYMENT_ACCOUNT_REQUIRED).
void main() {
  late _MockApiClient api;

  setUpAll(() => registerFallbackValue(FormData()));
  setUp(() {
    api = _MockApiClient();
    when(() => api.postMultipart(any(), any())).thenAnswer((_) async => <String, dynamic>{});
    when(() => api.post(any(), any())).thenAnswer((_) async => {'id': 5});
  });

  test('the payable and summary endpoints map the structured accounts', () async {
    when(() => api.getUri('/member/installment-payments/payable')).thenAnswer((_) async => {
          'due': <dynamic>[],
          'total_due': '0',
          'accounts': [bkashAccountJson],
        });
    when(() => api.getUri('/member/payments/summary')).thenAnswer((_) async => {
          'accounts': [bkashAccountJson, bankAccountJson],
        });
    expect((await MemberPaymentRepository(apiClient: api).getPayable()).accounts, [bkashAccount]);
    expect((await PaymentsRepository(apiClient: api).summary()).accounts, [bkashAccount, bankAccount]);
  });

  test('an installment payment names its account', () async {
    await MemberPaymentRepository(apiClient: api).submit(const PaymentSubmission(
      installmentIds: ['1'],
      method: 'bkash',
      paymentAccountId: 11,
      transactionRef: 'TRX1',
      paidOn: '2026-12-01',
    ));
    final form = verify(() => api.postMultipart(any(), captureAny())).captured.single as FormData;
    expect(Map.fromEntries(form.fields)['payment_account_id'], '11');
  });

  PaymentSummary summary() => PaymentSummary(
        currency: 'BDT',
        totalDue: 500,
        totalPaid: 0,
        pendingCount: 0,
        pendingAmount: 0,
        dues: const [
          PaymentDue(kind: PaymentKind.installment, refId: '41', title: 'x', amount: 500, dueDate: null, pending: false),
        ],
        payableFeeTypes: const [OtherFeeType(key: 'id_card', label: 'ID', calculation: 'fixed', amount: 100)],
        accounts: [bankAccount, bkashAccount, secondBkashAccount],
      );

  PayFlowCubit cubit() {
    final c = PayFlowCubit(summary: summary(), repository: PaymentsRepository(apiClient: api), verifyOtherFees: false);
    addTearDown(c.close);
    return c;
  }

  test('the pay flow sends the chosen account with dues and with fees', () async {
    final c = cubit()
      ..toggleFee('id_card')
      ..next()
      ..selectMethod(PaymentMethod.bkash);
    expect(c.state.accountId, 11);
    c
      ..selectAccount(12)
      ..setReference('TRX12345');
    await c.submit();

    final form = verify(() => api.postMultipart(any(), captureAny())).captured.single as FormData;
    expect(Map.fromEntries(form.fields)['payment_account_id'], '12');
    final fee = verify(() => api.post('/member/other-fees/payments', captureAny())).captured.single as Map;
    expect(fee['payment_account_id'], 12);
  });

  test('switching to cash forgets the account', () {
    final c = cubit()
      ..next()
      ..selectMethod(PaymentMethod.bank);
    expect(c.state.accountId, 21);
    c.selectMethod(PaymentMethod.cash);
    expect(c.state.accountId, isNull);
  });

  test('cash is not offered for installments, which the server only takes into an account', () {
    final c = cubit()..next();
    expect(c.state.cashAllowed, isFalse);
    c
      ..selectMethod(PaymentMethod.cash)
      ..setReference('RCPT1234');
    expect(c.state.canSubmit, isFalse);

    final feesOnly = cubit()
      ..toggleDue(summary().dues.single)
      ..toggleFee('id_card')
      ..next()
      ..selectMethod(PaymentMethod.cash)
      ..setReference('RCPT1234');
    expect(feesOnly.state.tickedDues, isEmpty);
    expect(feesOnly.state.cashAllowed, isTrue);
    expect(feesOnly.state.canSubmit, isTrue);
  });
}
