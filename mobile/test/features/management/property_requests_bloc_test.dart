import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/property_requests_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AdminRepository {}

MemberPropertyRequest _request(int id) => MemberPropertyRequest(
      id: id,
      action: PropertyRequestAction.add,
      payload: const PropertyRequestPayload(
          propertyType: ['land'], coOwners: [], docs: []),
      status: PropertyRequestStatus.pending,
      createdAt: 'c',
    );

const _failures = <String, ApiException>{
  'network': ApiException(type: ApiExceptionType.network),
  'validation': ApiException(
      type: ApiExceptionType.validation, fieldErrors: {'reason': 'bad'}),
  'business':
      ApiException(type: ApiExceptionType.business, businessMessage: 'x'),
  'server': ApiException(type: ApiExceptionType.server, statusCode: 500),
};

void main() {
  late _MockRepo repo;

  setUp(() {
    repo = _MockRepo();
    when(() => repo.listPropertyRequests(status: any(named: 'status')))
        .thenAnswer((_) async => [_request(1)]);
  });

  PropertyRequestsBloc build() => PropertyRequestsBloc(repository: repo);

  test('initial state is pending, loading, empty', () {
    final bloc = build();
    expect(bloc.state.statusFilter, PropertyRequestStatus.pending);
    expect(bloc.state.loading, isTrue);
    expect(bloc.state.items, isEmpty);
    bloc.close();
  });

  blocTest<PropertyRequestsBloc, PropertyRequestsState>(
    'load success populates items',
    build: build,
    act: (b) => b.add(const PropertyRequestsLoadRequested()),
    verify: (b) {
      expect(b.state.items.map((r) => r.id), [1]);
      expect(b.state.loading, isFalse);
    },
  );

  for (final entry in _failures.entries) {
    blocTest<PropertyRequestsBloc, PropertyRequestsState>(
      'load failure (${entry.key}) exposes error',
      build: () {
        when(() => repo.listPropertyRequests(status: any(named: 'status')))
            .thenThrow(entry.value);
        return build();
      },
      act: (b) => b.add(const PropertyRequestsLoadRequested()),
      verify: (b) {
        expect(b.state.loading, isFalse);
        expect(b.state.error, same(entry.value));
      },
    );
  }

  blocTest<PropertyRequestsBloc, PropertyRequestsState>(
    'status filter change resets state and reloads with the status',
    build: build,
    act: (b) => b.add(const PropertyRequestsStatusFilterChanged(
        status: PropertyRequestStatus.approved)),
    verify: (b) {
      expect(b.state.statusFilter, PropertyRequestStatus.approved);
      verify(() =>
              repo.listPropertyRequests(status: PropertyRequestStatus.approved))
          .called(1);
    },
  );

  group('PropertyRequestApproved', () {
    test('approves, reloads and completes true', () async {
      when(() => repo.approvePropertyRequest(1))
          .thenAnswer((_) async => _request(1));
      final bloc = build();
      final completer = Completer<bool>();
      bloc.add(
          PropertyRequestApproved(request: _request(1), completer: completer));
      expect(await completer.future, isTrue);
      verify(() => repo.approvePropertyRequest(1)).called(1);
      verify(() => repo.listPropertyRequests(status: any(named: 'status')))
          .called(1);
      expect(bloc.state.busyId, isNull);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets actionError and completes false',
          () async {
        when(() => repo.approvePropertyRequest(1)).thenThrow(entry.value);
        final bloc = build();
        final completer = Completer<bool>();
        bloc.add(PropertyRequestApproved(
            request: _request(1), completer: completer));
        expect(await completer.future, isFalse);
        expect(bloc.state.actionError, same(entry.value));
        expect(bloc.state.busyId, isNull);
        await bloc.close();
      });
    }

    test('works without a completer', () async {
      when(() => repo.approvePropertyRequest(1))
          .thenAnswer((_) async => _request(1));
      final bloc = build()..add(PropertyRequestApproved(request: _request(1)));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      verify(() => repo.approvePropertyRequest(1)).called(1);
      await bloc.close();
    });
  });

  group('PropertyRequestCancelled', () {
    test('blank reason is rejected without calling the repository', () async {
      final bloc = build();
      final completer = Completer<bool>();
      bloc.add(PropertyRequestCancelled(
          request: _request(1), reason: '   ', completer: completer));
      expect(await completer.future, isFalse);
      expect(bloc.state.actionError, 'reasonRequired');
      verifyNever(() => repo.cancelPropertyRequest(any(), any()));
      await bloc.close();
    });

    test('trims the reason, reloads and completes true', () async {
      when(() => repo.cancelPropertyRequest(1, 'কারণ'))
          .thenAnswer((_) async => _request(1));
      final bloc = build();
      final completer = Completer<bool>();
      bloc.add(PropertyRequestCancelled(
          request: _request(1), reason: '  কারণ ', completer: completer));
      expect(await completer.future, isTrue);
      verify(() => repo.cancelPropertyRequest(1, 'কারণ')).called(1);
      expect(bloc.state.busyId, isNull);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets actionError and completes false',
          () async {
        when(() => repo.cancelPropertyRequest(any(), any()))
            .thenThrow(entry.value);
        final bloc = build();
        final completer = Completer<bool>();
        bloc.add(PropertyRequestCancelled(
            request: _request(1), reason: 'r', completer: completer));
        expect(await completer.future, isFalse);
        expect(bloc.state.actionError, same(entry.value));
        await bloc.close();
      });
    }
  });
}
