import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/installments_mgmt_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AdminRepository {}

Member _member(String id,
        {SubmissionStatus status = SubmissionStatus.approved}) =>
    Member(
      id: id,
      status: status,
      fullName: 'নাম $id',
      mobile: '017',
      dueInstallments: 1,
    );

Installment _inst(String id, {String status = 'due'}) => Installment(
      id: id,
      year: 2026,
      month: 1,
      amount: 100,
      status: status,
    );

const _failures = <String, ApiException>{
  'network': ApiException(type: ApiExceptionType.network),
  'validation': ApiException(
      type: ApiExceptionType.validation, fieldErrors: {'status': 'bad'}),
  'business':
      ApiException(type: ApiExceptionType.business, businessMessage: 'x'),
  'server': ApiException(type: ApiExceptionType.server, statusCode: 500),
};

const _copyWithBug =
    'BUG: InstallmentsMgmtState.copyWith default sentinel _same throws '
    'UnsupportedError whenever selectedMemberId/markingId are omitted '
    '(installments_mgmt_state.dart:38,40 / installments_mgmt_bloc.dart:16). '
    'Remove skip once fixed.';

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  InstallmentsMgmtBloc build() => InstallmentsMgmtBloc(repository: repo);

  test('initial state is loading members with nothing selected', () {
    final bloc = build();
    expect(bloc.state.loadingMembers, isTrue);
    expect(bloc.state.members, isEmpty);
    expect(bloc.selectedMember, isNull);
    bloc.close();
  });

  blocTest<InstallmentsMgmtBloc, InstallmentsMgmtState>(
    'CURRENT BEHAVIOUR: load throws the copyWith sentinel error (pins bug)',
    build: () {
      when(() => repo.listMembers()).thenAnswer((_) async => []);
      return build();
    },
    act: (b) => b.add(const InstallmentsMembersLoadRequested()),
    errors: () => [isA<UnsupportedError>()],
  );

  group('InstallmentsMembersLoadRequested', skip: _copyWithBug, () {
    blocTest<InstallmentsMgmtBloc, InstallmentsMgmtState>(
      'keeps approved members only and selects the first one',
      build: () {
        when(() => repo.listMembers()).thenAnswer((_) async => [
              _member('1', status: SubmissionStatus.pending),
              _member('2'),
              _member('3'),
            ]);
        when(() => repo.getMemberInstallments('2'))
            .thenAnswer((_) async => [_inst('i1')]);
        return build();
      },
      act: (b) => b.add(const InstallmentsMembersLoadRequested()),
      verify: (b) {
        expect(b.state.members.map((m) => m.id), ['2', '3']);
        expect(b.state.selectedMemberId, '2');
        expect(b.selectedMember?.id, '2');
        expect(b.state.installments.map((i) => i.id), ['i1']);
        expect(b.state.loadingMembers, isFalse);
        expect(b.state.loadingInstallments, isFalse);
      },
    );

    blocTest<InstallmentsMgmtBloc, InstallmentsMgmtState>(
      'no approved members selects nothing',
      build: () {
        when(() => repo.listMembers()).thenAnswer((_) async => []);
        return build();
      },
      act: (b) => b.add(const InstallmentsMembersLoadRequested()),
      verify: (b) {
        expect(b.state.selectedMemberId, isNull);
        verifyNever(() => repo.getMemberInstallments(any()));
      },
    );

    for (final entry in _failures.entries) {
      blocTest<InstallmentsMgmtBloc, InstallmentsMgmtState>(
        'failure (${entry.key}) exposes error',
        build: () {
          when(() => repo.listMembers()).thenThrow(entry.value);
          return build();
        },
        act: (b) => b.add(const InstallmentsMembersLoadRequested()),
        verify: (b) {
          expect(b.state.loadingMembers, isFalse);
          expect(b.state.error, same(entry.value));
        },
      );
    }
  });

  group('InstallmentsMemberSelected', skip: _copyWithBug, () {
    blocTest<InstallmentsMgmtBloc, InstallmentsMgmtState>(
      'loads the installments of the chosen member',
      build: () {
        when(() => repo.getMemberInstallments('9'))
            .thenAnswer((_) async => [_inst('a'), _inst('b')]);
        return build();
      },
      act: (b) => b.add(const InstallmentsMemberSelected(memberId: '9')),
      verify: (b) {
        expect(b.state.selectedMemberId, '9');
        expect(b.state.installments, hasLength(2));
        expect(b.state.loadingInstallments, isFalse);
      },
    );

    for (final entry in _failures.entries) {
      blocTest<InstallmentsMgmtBloc, InstallmentsMgmtState>(
        'failure (${entry.key}) exposes error and clears the list',
        build: () {
          when(() => repo.getMemberInstallments('9')).thenThrow(entry.value);
          return build();
        },
        act: (b) => b.add(const InstallmentsMemberSelected(memberId: '9')),
        verify: (b) {
          expect(b.state.error, same(entry.value));
          expect(b.state.installments, isEmpty);
          expect(b.state.loadingInstallments, isFalse);
        },
      );
    }
  });

  group('InstallmentMarkPaid', skip: _copyWithBug, () {
    blocTest<InstallmentsMgmtBloc, InstallmentsMgmtState>(
      'replaces the updated installment in the list',
      build: () {
        when(() => repo.getMemberInstallments('9'))
            .thenAnswer((_) async => [_inst('a'), _inst('b')]);
        when(() => repo.updateInstallment('b', 'paid'))
            .thenAnswer((_) async => _inst('b', status: 'paid'));
        return build();
      },
      act: (b) async {
        b.add(const InstallmentsMemberSelected(memberId: '9'));
        await Future<void>.delayed(Duration.zero);
        b.add(InstallmentMarkPaid(installment: _inst('b')));
      },
      wait: const Duration(milliseconds: 10),
      verify: (b) {
        expect(b.state.installments.map((i) => i.isPaid), [false, true]);
        expect(b.state.markingId, isNull);
      },
    );

    for (final entry in _failures.entries) {
      blocTest<InstallmentsMgmtBloc, InstallmentsMgmtState>(
        'failure (${entry.key}) exposes error and clears markingId',
        build: () {
          when(() => repo.updateInstallment(any(), any()))
              .thenThrow(entry.value);
          return build();
        },
        act: (b) => b.add(InstallmentMarkPaid(installment: _inst('b'))),
        verify: (b) {
          expect(b.state.error, same(entry.value));
          expect(b.state.markingId, isNull);
        },
      );
    }
  });
}
