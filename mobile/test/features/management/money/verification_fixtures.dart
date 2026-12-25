import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/data/cost_share_payment_repository.dart';
import 'package:kaundia_app/features/management/data/other_fee_verification_repository.dart';
import 'package:kaundia_app/features/management/domain/cost_share_verification_entities.dart';
import 'package:kaundia_app/features/management/domain/finance_mappers.dart';
import 'package:kaundia_app/features/management/domain/other_fee_verification_entities.dart';
import 'package:kaundia_app/features/management/domain/verification_row.dart';
import 'package:mocktail/mocktail.dart';

class MockInstallmentPayments extends Mock implements InstallmentPaymentRepository {}

class MockCostSharePayments extends Mock implements CostSharePaymentRepository {}

class MockOtherFeePayments extends Mock implements OtherFeeVerificationRepository {}

/// Rows exactly as the backend sends them (amounts are decimal strings).
Map<String, dynamic> installmentJson(int id, {String amount = '500.00', String method = 'bkash', String? proof}) => {
      'id': id,
      'member_id': 3,
      'member_name': 'রহিম উদ্দিন',
      'member_display_id': 'M-3',
      'method': method,
      'transaction_ref': 'TRX$id',
      'sender_account': '01711000000',
      'payment_account_id': 7,
      'payment_account_snapshot': 'Sonali Bank ••••9012',
      'amount': amount,
      'paid_on': '2026-10-01',
      'proof_url': proof,
      'note': 'অক্টোবরের চাঁদা',
      'status': 'pending',
      'rejection_reason': null,
      'reviewed_at': null,
      'created_at': '2026-10-02T06:30:00Z',
      'installments': [
        {'id': 1, 'year': 2026, 'month': 9, 'amount': '250.25'},
        {'id': 2, 'year': 2026, 'month': 10, 'amount': '249.75'},
      ],
    };

Map<String, dynamic> costShareJson(int id, {String amount = '300.50'}) => {
      'id': id,
      'member_id': 4,
      'member_name': 'করিম',
      'member_display_id': 'M-4',
      'share_id': 8,
      'cost_title': 'রাস্তা মেরামত',
      'amount_due': '1000.00',
      'amount_paid': '200.00',
      'remaining': '800.00',
      'method': 'nagad',
      'transaction_ref': 'CS$id',
      'sender_account': null,
      'amount': amount,
      'paid_on': '2026-10-03',
      'proof_url': null,
      'note': null,
      'status': 'pending',
      'rejection_reason': null,
      'reviewed_at': null,
      'created_at': '2026-10-03T00:00:00Z',
    };

Map<String, dynamic> otherFeeJson(int id, String kind, {String amount = '100.10', String method = 'Bank Transfer'}) => {
      'kind': kind,
      'id': id,
      'id_ref': '$kind:$id',
      'member_id': 5,
      'member_name': 'সালমা',
      'member_display_id': 'M-5',
      'fee_type': 'picnic_fee',
      'fee_label': 'পিকনিক',
      'amount': amount,
      'payment_method': method,
      'receipt_no': 'OF$id',
      'payment_date': '2026-10-04',
      'proof_url': null,
      'status': 'pending',
      'rejection_reason': null,
      'reviewed_at': null,
      'created_at': '2026-10-05T00:00:00Z',
    };

VerificationRow installmentRow(int id, {String amount = '500.00', String method = 'bkash', String? proof}) =>
    VerificationRow.fromInstallment(
        installmentJson(id, amount: amount, method: method, proof: proof).toAdminPaymentEntity());

VerificationRow costShareRow(int id, {String amount = '300.50'}) =>
    VerificationRow.fromCostShare(AdminCostSharePayment.fromJson(costShareJson(id, amount: amount)));

VerificationRow otherFeeRow(int id, String kind, {String amount = '100.10'}) =>
    VerificationRow.fromOtherFee(AdminOtherFeePayment.fromJson(otherFeeJson(id, kind, amount: amount)));

const noCounts = PendingVerificationCounts(installment: 0, costShare: 0, otherFee: 0, total: 0);
