import 'dart:io';

import 'package:dio/dio.dart' show FormData;
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/finance_entities.dart';
import 'package:mocktail/mocktail.dart';

import 'finance_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

const _base = '/admin/finance/transactions';

FinanceTransactionInput _input(
  FinanceType type, {
  FinanceStatus? status,
  PaymentSourceType? linkType,
  int? linkId,
  String? source,
  bool foreign = false,
}) =>
    FinanceTransactionInput(
      txnDate: '2026-10-01',
      type: type,
      categoryId: 5,
      amount: 1500.75,
      description: 'd',
      status: status,
      linkedPaymentType: linkType,
      linkedPaymentId: linkId,
      incomeSource: source,
      isForeignFunding: foreign,
      governmentApprovalRef: foreign ? 'GOV-1' : null,
    );

void main() {
  late _MockApi api;
  late FinanceRepository repo;

  setUpAll(() => registerFallbackValue(FormData()));

  setUp(() {
    api = _MockApi();
    repo = FinanceRepository(apiClient: api);
    when(() => api.post(any(), any())).thenAnswer((_) async => txnJson(9));
    when(() => api.patch(any(), any())).thenAnswer((_) async => txnJson(9));
  });

  Map<Object?, Object?> sentTo(Future<dynamic> Function() call) => verify(call).captured.single as Map;

  test('a row carries second approval, creator and income policy', () {
    final first = txn(1, {...awaitingSecond, 'second_approved_by_name': 'সম্পাদক', 'second_approved_at': 'x'});
    expect(first.requiresSecondary, isTrue);
    expect(first.secondApprovedByName, 'সম্পাদক');
    final income = txn(2, linkedIncome);
    expect([income.incomeSource, income.incomeJustification], ['other_income', 'মেলার আয়']);
    expect([income.isForeignFunding, income.governmentApprovalRef], [true, 'GOV-1']);
  });

  test('second approval has its own endpoint', () async {
    await repo.secondaryApproveTransaction(7);
    verify(() => api.post('$_base/7/secondary-approve', <String, dynamic>{})).called(1);
  });

  test('a new expense never mentions links or income sources (the server refuses them)', () async {
    await repo.createTransaction(_input(FinanceType.expense, status: FinanceStatus.pending));
    final body = sentTo(() => api.post(_base, captureAny()));
    expect(body.keys, isNot(contains(anyOf(contains('linked'), contains('income'), contains('foreign')))));
    expect(body['status'], 'pending');
    expect(body['amount'], 1500.75);
  });

  test('a new income sends its source and link', () async {
    await repo.createTransaction(_input(FinanceType.income,
        linkType: PaymentSourceType.costShare, linkId: 4, source: 'donation', foreign: true));
    final body = sentTo(() => api.post(_base, captureAny()));
    expect([body['linked_payment_type'], body['linked_payment_id']], ['cost_share', 4]);
    expect([body['income_source'], body['is_foreign_funding'], body['government_approval_ref']],
        ['donation', true, 'GOV-1']);
  });

  test('turning an income into an expense clears its link and income policy', () async {
    await repo.updateTransaction(9, _input(FinanceType.expense));
    final body = sentTo(() => api.patch('$_base/9', captureAny()));
    for (final key in [
      'linked_payment_type',
      'linked_payment_id',
      'income_source',
      'income_justification',
      'government_approval_ref'
    ]) {
      expect(body, containsPair(key, null));
    }
    expect(body['is_foreign_funding'], isFalse);
    expect(body, isNot(contains('status')));
  });

  test('a link of a kind this app does not know is left alone', () async {
    await repo.updateTransaction(9, _input(FinanceType.income, linkType: PaymentSourceType.unknown, linkId: 4));
    final body = sentTo(() => api.patch('$_base/9', captureAny()));
    expect(body.keys, isNot(contains(contains('linked'))));
  });

  test('the receipt goes up as multipart', () async {
    final file = File('${Directory.systemTemp.createTempSync().path}/r.pdf')..writeAsBytesSync([1, 2]);
    addTearDown(() => file.parent.deleteSync(recursive: true));
    when(() => api.putMultipart(any(), any())).thenAnswer((_) async => txnJson(9));
    await repo.uploadAttachment(9, file.path);
    final form = verify(() => api.putMultipart('$_base/9/attachment', captureAny())).captured.single as FormData;
    expect(form.files.single.key, 'file');
    expect(form.files.single.value.filename, 'r.pdf');
    expect('${form.files.single.value.contentType}', 'application/pdf');
  });

  test('income sources and the five highest dues', () async {
    when(() => api.getUri('/governance/constants')).thenAnswer((_) async => {
          'income_sources': [
            {'key': 'donation', 'bn': 'অনুদান', 'en': 'Donation', 'requires_justification': false}
          ]
        });
    when(() => api.getUri('/admin/members-arrears')).thenAnswer((_) async => {
          'base_monthly': 100.0,
          'items': [
            for (var i = 7; i >= 0; i--)
              {'member_id': i, 'full_name': 'm$i', 'arrears_amount': i * 100.5, 'in_arrears': i > 0},
          ]
        });
    expect((await repo.incomeSources()).single.key, 'donation');
    final dues = await repo.topDues();
    expect(dues.map((d) => d.memberId), [7, 6, 5, 4, 3]);
    expect(dues.first.arrearsAmount, 703.5);
  });
}
