import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/member_repository.dart';
import 'package:kaundia_app/features/member/data/payment_repository.dart';
import 'package:kaundia_app/features/member/domain/member_entities.dart';
import 'package:kaundia_app/features/member/domain/payment_entities.dart';
import 'package:kaundia_app/features/member/presentation/bloc/installments_bloc.dart';
import 'package:kaundia_app/shared/utils/file_utils.dart';
import 'package:mocktail/mocktail.dart';

class _MockMemberRepo extends Mock implements MemberRepository {}

class _MockPaymentRepo extends Mock implements MemberPaymentRepository {}

class _FakeSubmission extends Fake implements PaymentSubmission {}

const _inst = [
  MemberInstallment(
      id: '1', year: 2025, month: 12, amount: 500, status: 'paid'),
  MemberInstallment(id: '2', year: 2026, month: 1, amount: 500, status: 'due'),
  MemberInstallment(id: '3', year: 2026, month: 2, amount: 700, status: 'due'),
];

PayableSummary _payable({
  List<PaymentAccount> accounts = const [
    PaymentAccount(id: 11, method: 'bkash', label: 'bKash', number: '017')
  ],
  Set<String> pending = const {},
}) =>
    PayableSummary(
      due: const [
        PayableInstallment(id: '2', year: 2026, month: 1, amount: 500),
        PayableInstallment(id: '3', year: 2026, month: 2, amount: 700),
      ],
      pendingInstallmentIds: pending,
      totalDue: 1200,
      accounts: accounts,
      payments: const [],
    );

const _submission = PaymentSubmission(
  installmentIds: ['2'],
  method: 'bkash',
  transactionRef: 'TRX1',
  paidOn: '2026-01-05',
);

void main() {
  late _MockMemberRepo members;
  late _MockPaymentRepo payments;
  late Directory tmp;

  setUpAll(() {
    registerFallbackValue(_FakeSubmission());
    tmp = Directory.systemTemp.createTempSync('installments_bloc_test');
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  setUp(() {
    members = _MockMemberRepo();
    payments = _MockPaymentRepo();
  });

  InstallmentsBloc build() =>
      InstallmentsBloc(memberRepository: members, paymentRepository: payments);

  test('initial state and derived getters', () {
    final bloc = build();
    expect(bloc.state.status, InstallmentsStatus.loading);
    expect(bloc.state.installments, isEmpty);
    bloc.close();

    const s = InstallmentsState(installments: _inst);
    expect(s.years, [2026, 2025]);
    expect(s.paidTotal, 500);
    expect(s.dueTotal, 1200);
    expect(s.paidCount, 1);
    expect(s.sorted.first.id, '3');
    expect(
        const InstallmentsState(installments: _inst, selectedYear: 2026)
            .filtered,
        hasLength(2));
  });

  group('load', () {
    blocTest<InstallmentsBloc, InstallmentsState>(
      'loads installments then payable data',
      build: () {
        when(() => members.getInstallments()).thenAnswer((_) async => _inst);
        when(() => payments.getPayable()).thenAnswer((_) async => _payable());
        return build();
      },
      act: (b) => b.add(const InstallmentsLoaded()),
      expect: () => [
        predicate<InstallmentsState>(
            (s) => s.status == InstallmentsStatus.loading),
        predicate<InstallmentsState>((s) =>
            s.status == InstallmentsStatus.loaded &&
            s.installments.length == 3),
        predicate<InstallmentsState>((s) =>
            s.payable != null && !s.payDialogOpen && s.payableCount == 2),
      ],
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'opens the pay dialog when requested and something is payable',
      build: () {
        when(() => members.getInstallments()).thenAnswer((_) async => _inst);
        when(() => payments.getPayable()).thenAnswer((_) async => _payable());
        return build();
      },
      act: (b) => b.add(const InstallmentsLoaded(openPayDialog: true)),
      verify: (b) => expect(b.state.payDialogOpen, isTrue),
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'does not open the dialog when everything is pending or no accounts',
      build: () {
        when(() => members.getInstallments()).thenAnswer((_) async => _inst);
        when(() => payments.getPayable())
            .thenAnswer((_) async => _payable(pending: {'2', '3'}));
        return build();
      },
      act: (b) => b.add(const InstallmentsLoaded(openPayDialog: true)),
      verify: (b) {
        expect(b.state.payDialogOpen, isFalse);
        expect(b.state.canPay, isFalse);
        expect(b.state.isPending('2'), isTrue);
      },
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'keeps history when the payable call fails',
      build: () {
        when(() => members.getInstallments()).thenAnswer((_) async => _inst);
        when(() => payments.getPayable())
            .thenThrow(const ApiException(type: ApiExceptionType.server));
        return build();
      },
      act: (b) => b.add(const InstallmentsLoaded(openPayDialog: true)),
      verify: (b) {
        expect(b.state.status, InstallmentsStatus.loaded);
        expect(b.state.payable, isNull);
        expect(b.state.payDialogOpen, isFalse);
      },
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'emits failure when installments fail',
      build: () {
        when(() => members.getInstallments())
            .thenThrow(const ApiException(type: ApiExceptionType.network));
        return build();
      },
      act: (b) => b.add(const InstallmentsLoaded()),
      expect: () => [
        predicate<InstallmentsState>(
            (s) => s.status == InstallmentsStatus.loading),
        predicate<InstallmentsState>(
            (s) => s.status == InstallmentsStatus.failure && s.error),
      ],
    );
  });

  group('filter and dialog', () {
    blocTest<InstallmentsBloc, InstallmentsState>(
      'sets and clears the year filter',
      build: build,
      act: (b) {
        b.add(const InstallmentsYearFilterChanged(2026));
        b.add(const InstallmentsYearFilterChanged(null));
      },
      expect: () => [
        predicate<InstallmentsState>((s) => s.selectedYear == 2026),
        predicate<InstallmentsState>((s) => s.selectedYear == null),
      ],
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'opens and closes the dialog clearing submit errors',
      build: build,
      seed: () => const InstallmentsState(submitError: 'submitError'),
      act: (b) {
        b.add(const PayDuesDialogOpened());
        b.add(const PayDuesDialogClosed());
      },
      expect: () => [
        predicate<InstallmentsState>(
            (s) => s.payDialogOpen && s.submitError == null),
        predicate<InstallmentsState>((s) => !s.payDialogOpen),
      ],
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'clears the success message',
      build: build,
      seed: () => const InstallmentsState(successMessage: true),
      act: (b) => b.add(const InstallmentsMessageCleared()),
      expect: () => [
        predicate<InstallmentsState>((s) => !s.successMessage),
      ],
    );
  });

  group('submit', () {
    blocTest<InstallmentsBloc, InstallmentsState>(
      'submits without proof, shows success and reloads payable',
      build: () {
        when(() => payments.submit(any()))
            .thenAnswer((_) async => _installmentPayment());
        when(() => payments.getPayable()).thenAnswer((_) async => _payable());
        return build();
      },
      act: (b) =>
          b.add(const InstallmentPaymentSubmitted(submission: _submission)),
      expect: () => [
        predicate<InstallmentsState>((s) => s.submitting),
        predicate<InstallmentsState>(
            (s) => !s.submitting && s.successMessage && !s.payDialogOpen),
        predicate<InstallmentsState>((s) => s.payable != null),
      ],
      verify: (_) {
        final p = verify(() => payments.submit(captureAny())).captured.single
            as PaymentSubmission;
        expect(p.proof, isNull);
        expect(p.installmentIds, ['2']);
      },
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'submit with a proof file attaches its bytes',
      build: () {
        when(() => payments.submit(any())).thenAnswer((i) async {
          final p = i.positionalArguments.first as PaymentSubmission;
          expect(p.proof!.bytes, [1, 2, 3]);
          expect(p.proof!.fileName, 'proof.png');
          expect(p.proof!.mimeType, 'image/png');
          return _installmentPayment();
        });
        when(() => payments.getPayable()).thenAnswer((_) async => _payable());
        return build();
      },
      act: (b) async {
        final f = File('${tmp.path}${Platform.pathSeparator}proof.png')
          ..writeAsBytesSync([1, 2, 3]);
        b.add(InstallmentPaymentSubmitted(
            submission: _submission, proofPath: f.path));
        await b.stream.firstWhere((s) => s.payable != null);
      },
      expect: () => [
        predicate<InstallmentsState>((s) => s.submitting),
        predicate<InstallmentsState>(
            (s) => !s.submitting && s.successMessage && !s.payDialogOpen),
        predicate<InstallmentsState>((s) => s.payable != null),
      ],
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'surfaces a business message',
      build: () {
        when(() => payments.submit(any())).thenThrow(const ApiException(
            type: ApiExceptionType.business, businessMessage: 'duplicate ref'));
        return build();
      },
      act: (b) =>
          b.add(const InstallmentPaymentSubmitted(submission: _submission)),
      expect: () => [
        predicate<InstallmentsState>((s) => s.submitting),
        predicate<InstallmentsState>(
            (s) => !s.submitting && s.submitError == 'duplicate ref'),
      ],
    );

    blocTest<InstallmentsBloc, InstallmentsState>(
      'surfaces the first validation field error',
      build: () {
        when(() => payments.submit(any())).thenThrow(const ApiException(
            type: ApiExceptionType.validation,
            fieldErrors: {'transaction_ref': 'too short'}));
        return build();
      },
      act: (b) =>
          b.add(const InstallmentPaymentSubmitted(submission: _submission)),
      expect: () => [
        predicate<InstallmentsState>((s) => s.submitting),
        predicate<InstallmentsState>((s) => s.submitError == 'too short'),
      ],
    );

    for (final e in const [
      ApiException(type: ApiExceptionType.network),
      ApiException(type: ApiExceptionType.server),
      ApiException(type: ApiExceptionType.validation),
      ApiException(type: ApiExceptionType.business),
    ]) {
      blocTest<InstallmentsBloc, InstallmentsState>(
        'falls back to the generic submitError for ${e.type}',
        build: () {
          when(() => payments.submit(any())).thenThrow(e);
          return build();
        },
        act: (b) =>
            b.add(const InstallmentPaymentSubmitted(submission: _submission)),
        expect: () => [
          predicate<InstallmentsState>((s) => s.submitting),
          predicate<InstallmentsState>(
              (s) => !s.submitting && s.submitError == 'submitError'),
        ],
      );
    }

    blocTest<InstallmentsBloc, InstallmentsState>(
      'rejects an oversized proof with proofSizeError',
      build: build,
      act: (b) async {
        final f = File('${tmp.path}${Platform.pathSeparator}big.pdf')
          ..writeAsBytesSync(List.filled(maxUploadBytes + 1, 0));
        b.add(InstallmentPaymentSubmitted(
            submission: _submission, proofPath: f.path));
        await b.stream.firstWhere((s) => s.submitError != null);
      },
      expect: () => [
        predicate<InstallmentsState>((s) => s.submitting),
        predicate<InstallmentsState>(
            (s) => !s.submitting && s.submitError == 'proofSizeError'),
      ],
      verify: (_) => verifyNever(() => payments.submit(any())),
    );
  });
}

InstallmentPayment _installmentPayment() => const InstallmentPayment(
      id: '9',
      method: 'bkash',
      transactionRef: 'TRX1',
      amount: 500,
      paidOn: '2026-01-05',
      proofUrl: null,
      status: SubmissionStatus.pending,
      rejectionReason: null,
      reviewedAt: null,
      createdAt: '2026-01-05',
      installments: [],
    );
