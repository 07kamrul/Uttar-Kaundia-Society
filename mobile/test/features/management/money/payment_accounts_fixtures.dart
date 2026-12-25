import 'package:kaundia_app/features/management/data/payment_accounts_repository.dart';
import 'package:kaundia_app/features/management/domain/payment_account_admin_entities.dart';
import 'package:mocktail/mocktail.dart';

class MockPaymentAccountsRepo extends Mock implements PaymentAccountsRepository {}

/// Rows exactly as the backend's PaymentAccountOut sends them.
const bankJson = <String, dynamic>{
  'id': 1,
  'type': 'bank',
  'status': 'active',
  'display_order': 0,
  'label': 'সোনালী ব্যাংক',
  'bank_name': 'Sonali Bank',
  'branch_name': 'Mirpur',
  'account_name': 'Society Fund',
  'account_number': '0123456789012',
  'routing_number': '200262984',
  'provider': null,
  'mfs_number': null,
  'account_kind': null,
  'account_holder': null,
  'instructions': 'রসিদ রাখুন',
  'qr_image_url': null,
  'created_at': '2026-01-01T00:00:00Z',
  'updated_at': '2026-01-02T00:00:00Z',
};

const bkashJson = <String, dynamic>{
  'id': 3,
  'type': 'mfs',
  'status': 'active',
  'display_order': 2,
  'label': 'বিকাশ সমিতি',
  'bank_name': null,
  'branch_name': null,
  'account_name': null,
  'account_number': null,
  'routing_number': null,
  'provider': 'bkash',
  'mfs_number': '01711111111',
  'account_kind': 'merchant',
  'account_holder': 'কোষাধ্যক্ষ',
  'instructions': null,
  'qr_image_url': 'uploads/payment_accounts/qr/a.png',
  'created_at': '2026-01-01T00:00:00Z',
  'updated_at': '2026-01-02T00:00:00Z',
};

final bankAccount = AdminPaymentAccount.fromApi(bankJson);
final secondBank = AdminPaymentAccount.fromApi(
    {...bankJson, 'id': 2, 'label': 'জনতা ব্যাংক', 'status': 'inactive', 'account_number': '99887766'});
final bkashAccount = AdminPaymentAccount.fromApi(bkashJson);
final nagadAccount = AdminPaymentAccount.fromApi(
    {...bkashJson, 'id': 4, 'label': 'নগদ সমিতি', 'provider': 'nagad', 'mfs_number': '01822222222', 'qr_image_url': null});

/// Backend order: type, display_order, id.
final allAccounts = [bankAccount, secondBank, bkashAccount, nagadAccount];

const bankInput = PaymentAccountInput(
  type: PaymentAccountType.bank,
  label: 'সোনালী ব্যাংক',
  bankName: 'Sonali Bank',
  branchName: 'Mirpur',
  accountName: 'Society Fund',
  accountNumber: '0123456789012',
  routingNumber: '200262984',
);

const mfsInput = PaymentAccountInput(
  type: PaymentAccountType.mfs,
  label: 'বিকাশ',
  provider: MfsProvider.bkash,
  mfsNumber: '01711111111',
);
