import 'package:kaundia_app/core/payments/payment_account.dart';

/// Accounts exactly as the backend's PaymentAccountPublicOut sends them.
const bkashAccountJson = <String, dynamic>{
  'id': 11,
  'type': 'mfs',
  'method': 'bkash',
  'display_order': 1,
  'label': 'বিকাশ (পার্সোনাল)',
  'bank_name': null,
  'branch_name': null,
  'account_name': null,
  'account_number': null,
  'routing_number': null,
  'provider': 'bkash',
  'mfs_number': '01711111111',
  'account_kind': 'personal',
  'account_holder': 'Kaundia Society',
  'instructions': 'সেন্ড মানি করুন',
  'qr_image_url': null,
};

const bankAccountJson = <String, dynamic>{
  'id': 21,
  'type': 'bank',
  'method': 'bank',
  'display_order': 2,
  'label': 'সমিতির হিসাব',
  'bank_name': 'Test Bank',
  'branch_name': 'Main',
  'account_name': 'Society',
  'account_number': '1071193760001',
  'routing_number': '060276537',
  'provider': null,
  'mfs_number': null,
  'account_kind': null,
  'account_holder': null,
  'instructions': null,
  'qr_image_url': null,
};

final bkashAccount = PaymentAccount.fromApi(bkashAccountJson);
final secondBkashAccount = PaymentAccount.fromApi({...bkashAccountJson, 'id': 12, 'mfs_number': '01722222222'});
final bankAccount = PaymentAccount.fromApi(bankAccountJson);
