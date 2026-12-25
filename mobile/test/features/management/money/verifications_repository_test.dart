import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/data/cost_share_payment_repository.dart';
import 'package:kaundia_app/features/management/data/other_fee_verification_repository.dart';
import 'package:kaundia_app/features/management/data/verifications_repository.dart';
import 'package:kaundia_app/features/management/domain/verification_row.dart';
import 'package:mocktail/mocktail.dart';

import 'verification_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

const _bulkPath = '/admin/payment-verifications/bulk-approve';

void main() {
  late _MockApi api;
  late VerificationsRepository repo;

  setUp(() {
    api = _MockApi();
    repo = VerificationsRepository(
      installments: InstallmentPaymentRepository(apiClient: api),
      costShares: CostSharePaymentRepository(apiClient: api),
      otherFees: OtherFeeVerificationRepository(apiClient: api),
    );
  });

  test('each kind reads its own queue with the status filter', () async {
    when(() => api.getUri('/admin/installment-payments', query: {'status': 'pending'}))
        .thenAnswer((_) async => [installmentJson(1)]);
    when(() => api.getUri('/admin/cost-share-payments', query: {'status': 'approved'}))
        .thenAnswer((_) async => [costShareJson(4)]);
    when(() => api.getUri('/admin/other-fee-payments', query: {'status': 'rejected'}))
        .thenAnswer((_) async => [otherFeeJson(4, 'fee'), otherFeeJson(4, 'picnic')]);

    expect(await repo.list(VerificationKind.installment, SubmissionStatus.pending), [installmentRow(1)]);
    expect(await repo.list(VerificationKind.costShare, SubmissionStatus.approved), [costShareRow(4)]);
    expect((await repo.list(VerificationKind.otherFee, SubmissionStatus.rejected)).map((r) => r.key),
        ['other_fee:fee:4', 'other_fee:picnic:4']);
  });

  test('approve and reject go to the table the row came from', () async {
    when(() => api.post(any(that: contains('installment')), any())).thenAnswer((_) async => installmentJson(1));
    when(() => api.post(any(that: contains('cost-share')), any())).thenAnswer((_) async => costShareJson(4));
    when(() => api.post(any(that: contains('other-fee')), any())).thenAnswer((_) async => otherFeeJson(4, 'picnic'));

    await repo.approve(installmentRow(1));
    await repo.approve(costShareRow(4));
    await repo.approve(otherFeeRow(4, 'picnic'));
    await repo.reject(installmentRow(1), 'ভুল আইডি');
    await repo.reject(costShareRow(4), 'ভুল আইডি');
    await repo.reject(otherFeeRow(9, 'fee'), 'ভুল আইডি');

    verify(() => api.post('/admin/installment-payments/1/approve', <String, dynamic>{})).called(1);
    verify(() => api.post('/admin/cost-share-payments/4/approve', <String, dynamic>{})).called(1);
    verify(() => api.post('/admin/other-fee-payments/picnic/4/approve', <String, dynamic>{})).called(1);
    verify(() => api.post('/admin/installment-payments/1/reject', {'reason': 'ভুল আইডি'})).called(1);
    verify(() => api.post('/admin/cost-share-payments/4/reject', {'reason': 'ভুল আইডি'})).called(1);
    verify(() => api.post('/admin/other-fee-payments/fee/9/reject', {'reason': 'ভুল আইডি'})).called(1);
  });

  test('a mixed selection is one request with the count and the exact total', () async {
    when(() => api.post(_bulkPath, any())).thenAnswer((_) async => {
          'batch_id': 'b',
          'approved_count': 2,
          'approved_total': '600.60',
          'approved': [
            {'kind': 'installment', 'id': 1, 'amount': '500.50'},
            {'kind': 'other_fee', 'id': 4, 'id_ref': 'picnic:4', 'amount': '100.10'},
          ],
          'failed': [
            {'kind': 'cost_share', 'id': 4, 'code': 'AMOUNT_EXCEEDS_REMAINING'},
          ],
        });
    final result =
        await repo.bulkApprove([installmentRow(1, amount: '500.50'), costShareRow(4), otherFeeRow(4, 'picnic')]);

    final body = verify(() => api.post(_bulkPath, captureAny())).captured.single;
    expect(body, {
      'items': [
        {'kind': 'installment', 'id': 1},
        {'kind': 'cost_share', 'id': 4},
        {'kind': 'other_fee', 'id': 4, 'id_ref': 'picnic:4'},
      ],
      'expected_count': 3,
      'expected_total': '901.10',
    });
    expect(result.approved.map((a) => a.rowKey), ['installment:1', 'other_fee:picnic:4']);
    expect(result.failed.single.rowKey, 'cost_share:4');
  });

  test('installments alone use the same endpoint and body', () async {
    when(() => api.post(_bulkPath, any()))
        .thenAnswer((_) async => {'batch_id': 'b', 'approved_count': 1, 'approved_total': '500.00'});
    await repo.bulkApprove([installmentRow(1)]);
    verify(() => api.post(_bulkPath, {
          'items': [
            {'kind': 'installment', 'id': 1}
          ],
          'expected_count': 1,
          'expected_total': '500.00',
        })).called(1);
  });

  test('counts come from the combined endpoint', () async {
    when(() => api.getUri('/admin/payment-verifications/pending-count'))
        .thenAnswer((_) async => {'installment': 2, 'cost_share': 3, 'other_fee': 1, 'total': 6});
    final counts = await repo.counts();
    expect([counts.of(VerificationKind.installment), counts.of(VerificationKind.costShare)], [2, 3]);
    expect(counts.of(VerificationKind.otherFee), 1);
  });
}
