import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/management/data/fee_payments_repository.dart';
import 'package:kaundia_app/features/management/domain/fee_payment_entities.dart';
import 'package:mocktail/mocktail.dart';

import 'fees_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late _MockApi api;
  late FeePaymentsRepository repo;

  setUp(() {
    api = _MockApi();
    repo = FeePaymentsRepository(apiClient: api);
    when(() => api.getUri(any(), query: any(named: 'query'))).thenAnswer((_) async => ledgerJson);
  });

  test('without filters no query is sent', () async {
    await repo.list(const FeePaymentsFilter());
    verify(() => api.getUri('/admin/fee-payments', query: const {})).called(1);
  });

  test('every set filter goes out under its backend name', () async {
    await repo.list(const FeePaymentsFilter(
        feeType: 'picnic', memberId: 7, dateFrom: '2026-01-01', dateTo: '2026-10-31'));
    verify(() => api.getUri('/admin/fee-payments', query: {
          'fee_type': 'picnic',
          'member_id': 7,
          'date_from': '2026-01-01',
          'date_to': '2026-10-31',
        })).called(1);
  });

  test('reads rows of both ledgers, string and number amounts alike', () async {
    final page = await repo.list(const FeePaymentsFilter());

    expect(page.count, 2);
    expect(page.totalCollected, 1234.5);
    final fee = page.items.first;
    expect(fee.id, 12);
    expect(fee.memberId, 7);
    expect(fee.memberName, 'রহিম উদ্দিন');
    expect(fee.feeType, 'maintenance');
    expect(fee.amount, 1234.5);
    expect(fee.paymentDate, '2026-10-05');
    expect(fee.receiptNo, 'RC-9');
    expect(fee.method, 'bKash');
    expect(fee.note, 'অক্টোবর মাসের');
    expect(fee.status, SubmissionStatus.approved);
    expect(fee.additionalHeads, isNull);
    final picnic = page.items.last;
    expect(picnic.id, -4, reason: 'negative ids keep the two ledgers apart');
    expect(picnic.amount, 900);
    expect(picnic.status, SubmissionStatus.pending);
    expect(picnic.additionalHeads, 2);
    expect(picnic.memberName, isNull);
  });

  test('rejected rows keep their reason; a missing status counts as approved, as on the server', () {
    final rejected = AdminFeePayment.fromApi(
        {...feeRowJson, 'status': 'rejected', 'rejection_reason': 'রসিদ মেলেনি'});
    expect(rejected.status, SubmissionStatus.rejected);
    expect(rejected.rejectionReason, 'রসিদ মেলেনি');
    expect(AdminFeePayment.fromApi({...feeRowJson}..remove('status')).status, SubmissionStatus.approved);
    expect(AdminFeePayment.fromApi({...feeRowJson, 'status': 'on_hold'}).status, SubmissionStatus.unknown);
  });

  test('an answer without rows is an empty ledger, not a crash', () async {
    when(() => api.getUri(any(), query: any(named: 'query'))).thenAnswer((_) async => null);
    final page = await repo.list(const FeePaymentsFilter());
    expect(page.items, isEmpty);
    expect(page.count, 0);
    expect(page.totalCollected, 0);
  });
}
