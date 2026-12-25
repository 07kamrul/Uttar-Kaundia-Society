import 'package:kaundia_app/features/management/data/fee_payments_repository.dart';
import 'package:kaundia_app/features/management/data/fee_types_repository.dart';
import 'package:kaundia_app/features/management/domain/fee_payment_entities.dart';
import 'package:kaundia_app/features/management/domain/fee_type_entities.dart';
import 'package:mocktail/mocktail.dart';

class MockFeePaymentsRepo extends Mock implements FeePaymentsRepository {}

class MockFeeTypesRepo extends Mock implements FeeTypesRepository {}

/// GET /admin/fee-payments row from the fee ledger (amount is a string).
const Map<String, dynamic> feeRowJson = {
  'id': 12,
  'member_id': 7,
  'fee_type': 'maintenance',
  'amount': '1234.50',
  'payment_date': '2026-10-05',
  'receipt_no': 'RC-9',
  'payment_method': 'bKash',
  'payment_account_snapshot': 'বিকাশ সমিতি ••••1111',
  'note': 'অক্টোবর মাসের',
  'created_at': '2026-10-05T10:00:00Z',
  'status': 'approved',
  'rejection_reason': null,
  'proof_url': null,
  'member_name': 'রহিম উদ্দিন',
  'source': 'fee_payment',
};

/// Same endpoint, row merged in from the picnic ledger (amount is a number).
const Map<String, dynamic> picnicRowJson = {
  'id': -4,
  'member_id': 9,
  'fee_type': 'picnic',
  'amount': 900.0,
  'payment_date': '2026-10-01',
  'receipt_no': null,
  'payment_method': null,
  'note': 'Head ৳500 + 2 additional × ৳200',
  'created_at': '2026-10-01T10:00:00Z',
  'status': 'pending',
  'rejection_reason': null,
  'proof_url': null,
  'member_name': null,
  'additional_heads': 2,
  'source': 'picnic_payment',
};

const Map<String, dynamic> ledgerJson = {
  'items': [feeRowJson, picnicRowJson],
  'total_collected': 1234.5,
  'count': 2,
};

final ledger = FeePaymentsLedger.fromApi(ledgerJson);
const emptyLedger = FeePaymentsLedger(items: [], totalCollected: 0, count: 0);

Map<String, dynamic> feeTypeJson(
  String key, {
  String calculation = 'fixed',
  String labelBn = '',
  String labelEn = '',
  String category = 'other',
  String unit = 'taka',
  bool active = true,
  int payments = 0,
  Map<String, Object>? values,
  String start = '2026-01-01',
}) =>
    {
      'key': key,
      'label_bn': labelBn.isEmpty ? key : labelBn,
      'label_en': labelEn.isEmpty ? key : labelEn,
      'calculation_type': calculation,
      'unit': unit,
      'is_recurring': false,
      'is_pay_once': false,
      'fee_category': category,
      'is_active': active,
      'sort_order': 0,
      'created_at': '2026-01-01T00:00:00Z',
      'current_version': values == null ? null : {'values': values, 'unit': unit, 'start_date': start},
      'payment_count': payments,
    };

final gateFee = AdminFeeType.fromApi(
    feeTypeJson('gate_fee', labelBn: 'গেট ফি', labelEn: 'Gate fee', values: {'gate_fee': 150.0}, payments: 3));
final monthlyFee = AdminFeeType.fromApi(feeTypeJson(
  'monthly_subscription',
  labelBn: 'মাসিক চাঁদা',
  labelEn: 'Monthly subscription',
  calculation: 'tiered',
  category: 'installment',
  values: {
    'monthly_subscription_base_amount': 100.0,
    'monthly_subscription_additional_rate': 20.5,
    'monthly_subscription_base_threshold': 5.0,
  },
));
final picnicFee = AdminFeeType.fromApi(feeTypeJson(
  'picnic_fee',
  labelBn: 'পিকনিক ফি',
  labelEn: 'Picnic fee',
  calculation: 'head_additional',
  values: {'picnic_head_fee': 500.0, 'picnic_additional_head_fee': 200.0},
));
final donationFee = AdminFeeType.fromApi(feeTypeJson(
  'relief',
  labelBn: 'ত্রাণ তহবিল',
  labelEn: 'Relief fund',
  calculation: 'variable',
  values: {'relief_min': 50.0},
));
final unusedFee =
    AdminFeeType.fromApi(feeTypeJson('road_repair', labelBn: 'রাস্তা মেরামত', labelEn: 'Road repair', active: false));

final allFeeTypes = [monthlyFee, gateFee, picnicFee, donationFee, unusedFee];
