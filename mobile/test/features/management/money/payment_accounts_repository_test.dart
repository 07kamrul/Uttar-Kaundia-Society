import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/management/data/payment_accounts_repository.dart';
import 'package:kaundia_app/features/management/domain/payment_account_admin_entities.dart';
import 'package:mocktail/mocktail.dart';

import 'payment_accounts_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late _MockApi api;
  late PaymentAccountsRepository repo;

  setUpAll(() => registerFallbackValue(FormData()));

  setUp(() {
    api = _MockApi();
    repo = PaymentAccountsRepository(apiClient: api);
  });

  test('list reads every admin field of both account types', () async {
    when(() => api.getUri('/admin/payment-accounts')).thenAnswer((_) async => [bankJson, bkashJson]);

    final rows = await repo.list();

    final bank = rows.first;
    expect(bank.id, 1);
    expect(bank.type, PaymentAccountType.bank);
    expect(bank.isActive, isTrue);
    expect(bank.displayOrder, 0);
    expect(bank.label, 'সোনালী ব্যাংক');
    expect(bank.bankName, 'Sonali Bank');
    expect(bank.branchName, 'Mirpur');
    expect(bank.accountName, 'Society Fund');
    expect(bank.accountNumber, '0123456789012', reason: 'leading zeros are kept');
    expect(bank.routingNumber, '200262984');
    expect(bank.instructions, 'রসিদ রাখুন');
    expect(bank.maskedNumber, '••••9012');
    final bkash = rows.last;
    expect(bkash.type, PaymentAccountType.mfs);
    expect(bkash.provider, MfsProvider.bkash);
    expect(bkash.mfsNumber, '01711111111');
    expect(bkash.accountKind, MfsAccountKind.merchant);
    expect(bkash.accountHolder, 'কোষাধ্যক্ষ');
    expect(bkash.qrImagePath, 'uploads/payment_accounts/qr/a.png');
    expect(bkash.maskedNumber, '••••1111');
  });

  test('an unknown provider or kind reads as "other" / null, never throws', () {
    final row = AdminPaymentAccount.fromApi({...bkashJson, 'provider': 'tap', 'account_kind': 'vip', 'status': 'inactive'});
    expect(row.provider, MfsProvider.other);
    expect(row.accountKind, isNull);
    expect(row.isActive, isFalse);
  });

  test('create posts snake_case bank fields and leaves blank optionals null', () async {
    when(() => api.post(any(), any())).thenAnswer((_) async => bankJson);

    final saved = await repo.create(bankInput);

    expect(saved.id, 1);
    verify(() => api.post('/admin/payment-accounts', {
          'type': 'bank',
          'label': 'সোনালী ব্যাংক',
          'bank_name': 'Sonali Bank',
          'branch_name': 'Mirpur',
          'account_name': 'Society Fund',
          'account_number': '0123456789012',
          'routing_number': '200262984',
          'instructions': null,
        })).called(1);
  });

  test('create normalises Bangla digits, separators and the +880 prefix', () async {
    when(() => api.post(any(), any())).thenAnswer((_) async => bkashJson);

    await repo.create(const PaymentAccountInput(
      type: PaymentAccountType.mfs,
      label: ' বিকাশ ',
      provider: MfsProvider.bkash,
      mfsNumber: '+৮৮০ ১৭১১-১১১১১১',
      accountKind: MfsAccountKind.agent,
      accountHolder: ' রহিম ',
      instructions: ' সেন্ড মানি ',
    ));

    verify(() => api.post('/admin/payment-accounts', {
          'type': 'mfs',
          'label': 'বিকাশ',
          'provider': 'bkash',
          'mfs_number': '01711111111',
          'account_kind': 'agent',
          'account_holder': 'রহিম',
          'instructions': 'সেন্ড মানি',
        })).called(1);
  });

  test('update never sends the type and sends null to clear an optional field', () async {
    when(() => api.put(any(), any())).thenAnswer((_) async => bkashJson);

    await repo.update(3, mfsInput);

    verify(() => api.put('/admin/payment-accounts/3', {
          'label': 'বিকাশ',
          'provider': 'bkash',
          'mfs_number': '01711111111',
          'account_kind': 'personal',
          'account_holder': null,
          'instructions': null,
        })).called(1);
  });

  test('bank details typed before switching to mobile banking are not sent', () async {
    when(() => api.post(any(), any())).thenAnswer((_) async => bkashJson);

    await repo.create(const PaymentAccountInput(
      type: PaymentAccountType.mfs,
      label: 'বিকাশ',
      bankName: 'Sonali Bank',
      accountNumber: '123456',
      mfsNumber: '01711111111',
    ));

    final body = verify(() => api.post(any(), captureAny())).captured.single as Map;
    expect(body.keys, isNot(contains('bank_name')));
    expect(body.keys, isNot(contains('account_number')));
  });

  test('a new QR path is only sent when an image was uploaded', () async {
    when(() => api.put(any(), any())).thenAnswer((_) async => bkashJson);

    await repo.update(3, mfsInput, qrImagePath: 'uploads/payment_accounts/qr/new.png');

    final body = verify(() => api.put('/admin/payment-accounts/3', captureAny())).captured.single as Map;
    expect(body['qr_image_url'], 'uploads/payment_accounts/qr/new.png');
  });

  test('status and reorder use PATCH with the documented bodies', () async {
    when(() => api.patch('/admin/payment-accounts/3/status', any()))
        .thenAnswer((_) async => {...bkashJson, 'status': 'inactive'});
    when(() => api.patch('/admin/payment-accounts/reorder', any())).thenAnswer((_) async => [bkashJson, bankJson]);

    final off = await repo.setActive(3, active: false);
    await repo.setActive(3, active: true);
    final rows = await repo.reorder([3, 1]);

    expect(off.isActive, isFalse);
    verify(() => api.patch('/admin/payment-accounts/3/status', {'status': 'inactive'})).called(1);
    verify(() => api.patch('/admin/payment-accounts/3/status', {'status': 'active'})).called(1);
    verify(() => api.patch('/admin/payment-accounts/reorder', {'ids': [3, 1]})).called(1);
    expect(rows.map((r) => r.id), [3, 1]);
  });

  test('uploadQr sends the qr_image part through the authenticated client', () async {
    when(() => api.postMultipart(any(), any())).thenAnswer((_) async => {'url': 'uploads/payment_accounts/qr/new.png'});

    final path = await repo.uploadQr(MultipartFile.fromString('x', filename: 'qr.png'));

    expect(path, 'uploads/payment_accounts/qr/new.png');
    final form = verify(() => api.postMultipart('/admin/payment-accounts/upload-qr', captureAny())).captured.single
        as FormData;
    expect(form.files.single.key, 'qr_image');
    expect(form.files.single.value.filename, 'qr.png');
  });
}
