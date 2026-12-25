import 'dart:async';

import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/domain/payment_account_admin_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/payment_accounts_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'payment_accounts_fixtures.dart';

const _duplicate = ApiException(type: ApiExceptionType.server, statusCode: 409, errorCode: 'DUPLICATE_ACCOUNT');

void main() {
  late MockPaymentAccountsRepo repo;

  setUpAll(() {
    registerFallbackValue(bankInput);
    registerFallbackValue(MultipartFile.fromString(''));
  });

  setUp(() {
    repo = MockPaymentAccountsRepo();
    when(repo.list).thenAnswer((_) async => allAccounts);
  });

  Future<PaymentAccountsCubit> loaded() async {
    final cubit = PaymentAccountsCubit(repo);
    await cubit.load();
    return cubit;
  }

  List<int> visible(PaymentAccountsCubit c) => c.state.data!.visible.map((a) => a.id).toList();

  test('loads once and filters by type and status without another request', () async {
    final cubit = await loaded();
    expect(visible(cubit), [1, 2, 3, 4]);

    cubit.setType(PaymentAccountType.bank);
    expect(visible(cubit), [1, 2]);
    cubit.setActive(true);
    expect(visible(cubit), [1]);
    cubit.setType(null);
    expect(visible(cubit), [1, 3, 4]);
    cubit.setActive(false);
    expect(visible(cubit), [2]);
    verify(repo.list).called(1);
  });

  test('the filters survive a reload', () async {
    final cubit = await loaded();
    cubit
      ..setType(PaymentAccountType.mfs)
      ..setActive(true);
    await cubit.load();
    expect(cubit.state.data!.type, PaymentAccountType.mfs);
    expect(cubit.state.data!.active, isTrue);
    expect(visible(cubit), [3, 4]);
  });

  test('a failed load is reported', () async {
    when(repo.list).thenThrow(_duplicate);
    final cubit = PaymentAccountsCubit(repo);
    await cubit.load();
    expect(cubit.state.data, isNull);
    expect(cubit.state.loadError, _duplicate);
  });

  group('ordering', () {
    setUp(() => when(() => repo.reorder(any())).thenAnswer((_) async => allAccounts));

    test('a move swaps with the neighbour of the same type and sends every id', () async {
      final cubit = await loaded();
      expect(await cubit.move(bkashAccount, 1), isTrue);
      verify(() => repo.reorder([1, 2, 4, 3])).called(1);
      verify(repo.list).called(2);
    });

    test('a move under a filter still keeps the hidden accounts in the list', () async {
      final cubit = await loaded();
      cubit.setType(PaymentAccountType.mfs);
      await cubit.move(nagadAccount, -1);
      verify(() => repo.reorder([1, 2, 4, 3])).called(1);
    });

    test('accounts cannot leave their type block or the ends of the list', () async {
      final cubit = await loaded();
      final data = cubit.state.data!;
      expect(data.canMove(bankAccount, -1), isFalse);
      expect(data.canMove(bankAccount, 1), isTrue);
      expect(data.canMove(secondBank, 1), isFalse, reason: 'the next one is a mobile account');
      expect(data.canMove(nagadAccount, 1), isFalse);
      expect(await cubit.move(secondBank, 1), isFalse);
      verifyNever(() => repo.reorder(any()));
    });

    test('a move past a hidden inactive account jumps over it', () async {
      final third = AdminPaymentAccount.fromApi({...bankJson, 'id': 9});
      when(repo.list).thenAnswer((_) async => [bankAccount, secondBank, third]);
      final cubit = await loaded();
      cubit.setActive(true);
      await cubit.move(third, -1);
      verify(() => repo.reorder([9, 1, 2])).called(1);
    });
  });

  group('activate / deactivate', () {
    test('switches the status and reloads', () async {
      when(() => repo.setActive(any(), active: any(named: 'active'))).thenAnswer((_) async => bkashAccount);
      final cubit = await loaded();
      expect(await cubit.toggle(bkashAccount), isTrue);
      expect(await cubit.toggle(secondBank), isTrue);
      verify(() => repo.setActive(3, active: false)).called(1);
      verify(() => repo.setActive(2, active: true)).called(1);
      verify(repo.list).called(3);
    });

    test('knows the last active account of a type, whatever the filter', () async {
      final cubit = await loaded();
      cubit.setActive(false);
      final data = cubit.state.data!;
      expect(data.isLastActiveOfType(bankAccount), isTrue);
      expect(data.isLastActiveOfType(bkashAccount), isFalse, reason: 'nagad is active too');
      expect(data.isLastActiveOfType(secondBank), isFalse, reason: 'it is not active');
    });

    test('a failure is reported and changes nothing', () async {
      when(() => repo.setActive(any(), active: any(named: 'active'))).thenThrow(_duplicate);
      final cubit = await loaded();
      expect(await cubit.toggle(bkashAccount), isFalse);
      expect(cubit.state.actionError, _duplicate);
      expect(cubit.state.busy, isFalse);
      expect(visible(cubit), [1, 2, 3, 4]);
    });

    test('a second tap while one is running does nothing', () async {
      final gate = Completer<AdminPaymentAccount>();
      when(() => repo.setActive(any(), active: any(named: 'active'))).thenAnswer((_) => gate.future);
      final cubit = await loaded();
      final first = cubit.toggle(bkashAccount);
      expect(cubit.state.busy, isTrue);
      expect(await cubit.toggle(bkashAccount), isFalse);
      gate.complete(bkashAccount);
      expect(await first, isTrue);
      verify(() => repo.setActive(3, active: false)).called(1);
    });
  });

  group('save', () {
    final image = MultipartFile.fromString('x', filename: 'qr.png');

    test('creates a new account', () async {
      when(() => repo.create(any())).thenAnswer((_) async => bankAccount);
      final cubit = await loaded();
      expect(await cubit.save(bankInput), PaymentAccountSaveResult.saved);
      verify(() => repo.create(bankInput)).called(1);
      verifyNever(() => repo.uploadQr(any()));
      verify(repo.list).called(2);
    });

    test('updates when an account is being edited', () async {
      when(() => repo.update(any(), any())).thenAnswer((_) async => bkashAccount);
      final cubit = await loaded();
      expect(await cubit.save(mfsInput, editing: bkashAccount), PaymentAccountSaveResult.saved);
      verify(() => repo.update(3, mfsInput)).called(1);
      verifyNever(() => repo.create(any()));
    });

    test('an incomplete form is never sent', () async {
      final cubit = await loaded();
      expect(await cubit.save(bankInput.copyWith(branchName: '')), PaymentAccountSaveResult.failed);
      verifyNever(() => repo.create(any()));
    });

    test('a failure keeps the error for the form', () async {
      when(() => repo.create(any())).thenThrow(_duplicate);
      final cubit = await loaded();
      expect(await cubit.save(bankInput), PaymentAccountSaveResult.failed);
      expect(cubit.state.actionError, _duplicate);
      verify(repo.list).called(1);
      cubit.clearActionError();
      expect(cubit.state.actionError, isNull);
    });

    test('the QR image is uploaded first, then its path is saved with the account', () async {
      when(() => repo.uploadQr(any())).thenAnswer((_) async => 'uploads/qr/new.png');
      when(() => repo.create(any(), qrImagePath: any(named: 'qrImagePath')))
          .thenAnswer((_) async => AdminPaymentAccount.fromApi({...bankJson, 'qr_image_url': 'uploads/qr/new.png'}));
      final cubit = await loaded();
      expect(await cubit.save(bankInput, qrImage: () => image), PaymentAccountSaveResult.saved);
      verifyInOrder([
        () => repo.uploadQr(image),
        () => repo.create(bankInput, qrImagePath: 'uploads/qr/new.png'),
      ]);
    });

    test('says so when the server did not keep the QR image', () async {
      when(() => repo.uploadQr(any())).thenAnswer((_) async => 'uploads/qr/new.png');
      when(() => repo.update(any(), any(), qrImagePath: any(named: 'qrImagePath')))
          .thenAnswer((_) async => bkashAccount);
      final cubit = await loaded();
      expect(await cubit.save(mfsInput, editing: bkashAccount, qrImage: () => image),
          PaymentAccountSaveResult.savedWithoutQr);
    });

    test('a failed QR upload saves nothing, so a retry cannot create the account twice', () async {
      when(() => repo.uploadQr(any())).thenThrow(const ApiException(type: ApiExceptionType.network));
      final cubit = await loaded();
      expect(await cubit.save(bankInput, qrImage: () => image), PaymentAccountSaveResult.failed);
      verifyNever(() => repo.create(any(), qrImagePath: any(named: 'qrImagePath')));
    });

    test('a second save while one is running is ignored', () async {
      final gate = Completer<AdminPaymentAccount>();
      when(() => repo.create(any())).thenAnswer((_) => gate.future);
      final cubit = await loaded();
      final first = cubit.save(bankInput);
      expect(await cubit.save(bankInput), PaymentAccountSaveResult.failed);
      expect(cubit.state.actionError, isNull, reason: 'an ignored tap is not an error');
      gate.complete(bankAccount);
      expect(await first, PaymentAccountSaveResult.saved);
      verify(() => repo.create(bankInput)).called(1);
    });
  });
}
