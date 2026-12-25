import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/domain/fee_payment_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/fees_management_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'fees_fixtures.dart';

const _offline = ApiException(type: ApiExceptionType.network);
const _forbidden = ApiException(type: ApiExceptionType.server, statusCode: 403);
const _picnic = FeePaymentsFilter(feeType: 'picnic');

void main() {
  late MockFeePaymentsRepo payments;
  late MockFeeTypesRepo types;

  setUpAll(() => registerFallbackValue(const FeePaymentsFilter()));

  setUp(() {
    payments = MockFeePaymentsRepo();
    types = MockFeeTypesRepo();
    when(() => payments.list(any())).thenAnswer((_) async => ledger);
    when(types.list).thenAnswer((_) async => allFeeTypes);
  });

  FeesManagementCubit make({String feeType = ''}) =>
      FeesManagementCubit(payments: payments, feeTypes: types, initialFeeType: feeType);

  test('start loads the ledger for the linked fee type and the fee catalogue', () async {
    final cubit = make(feeType: 'picnic');
    await cubit.start();
    verify(() => payments.list(_picnic)).called(1);
    expect(cubit.state.ledger, ledger);
    expect(cubit.state.catalog, allFeeTypes);
    expect(cubit.state.loading, isFalse);
  });

  test('without the catalogue (needs another permission) the ledger still works', () async {
    when(types.list).thenThrow(_forbidden);
    final cubit = make();
    await cubit.start();
    expect(cubit.state.ledger, ledger);
    expect(cubit.state.catalog, isEmpty);
    expect(cubit.state.error, isNull);
  });

  test('a new filter hides the old rows and totals until its own answer arrives', () async {
    final cubit = make();
    await cubit.start();
    final answer = Completer<FeePaymentsLedger>();
    when(() => payments.list(_picnic)).thenAnswer((_) => answer.future);

    final applying = cubit.apply(_picnic);
    expect(cubit.state.loading, isTrue);
    expect(cubit.state.ledger, isNull);
    answer.complete(emptyLedger);
    await applying;
    expect(cubit.state.filter, _picnic);
    expect(cubit.state.ledger, emptyLedger);
  });

  test('a failed filter shows the error, no rows of another filter, and can be retried', () async {
    final cubit = make();
    await cubit.start();
    when(() => payments.list(_picnic)).thenThrow(_offline);

    await cubit.apply(_picnic);
    expect(cubit.state.error, _offline);
    expect(cubit.state.ledger, isNull);

    when(() => payments.list(_picnic)).thenAnswer((_) async => emptyLedger);
    await cubit.reload();
    expect(cubit.state.error, isNull);
    expect(cubit.state.ledger, emptyLedger);
  });

  test('refreshing the same filter keeps the rows, also when it fails', () async {
    final cubit = make();
    await cubit.start();
    when(() => payments.list(any())).thenAnswer((_) async => throw _offline);
    final refreshing = cubit.reload();
    expect(cubit.state.loading, isTrue);
    expect(cubit.state.ledger, ledger);
    await refreshing;
    expect(cubit.state.ledger, ledger);
    expect(cubit.state.error, _offline);
  });

  test('a slow answer to an older filter never replaces the newer one', () async {
    final slow = Completer<FeePaymentsLedger>();
    when(() => payments.list(const FeePaymentsFilter())).thenAnswer((_) => slow.future);
    when(() => payments.list(_picnic)).thenAnswer((_) async => emptyLedger);
    final cubit = make();
    final first = cubit.start();
    await cubit.apply(_picnic);
    slow.complete(ledger);
    await first;
    expect(cubit.state.filter, _picnic);
    expect(cubit.state.ledger, emptyLedger);
    expect(cubit.state.catalog, allFeeTypes, reason: 'the catalogue answer still counts');
  });

  test('leaving the page while loading is harmless', () async {
    final slow = Completer<FeePaymentsLedger>();
    when(() => payments.list(any())).thenAnswer((_) => slow.future);
    final cubit = make();
    final loading = cubit.start();
    await cubit.close();
    slow.complete(ledger);
    await loading;
    expect(cubit.isClosed, isTrue);
  });
}
