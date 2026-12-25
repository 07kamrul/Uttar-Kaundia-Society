import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/console_repository.dart';
import 'package:kaundia_app/features/management/domain/console_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/console_cubits.dart';
import 'package:mocktail/mocktail.dart';

import '../membership/membership_fixtures.dart';

class _MockRepo extends Mock implements MembershipApplicationRepository {}

const _offline = ApiException(type: ApiExceptionType.network);
const _conflict = ApiException(type: ApiExceptionType.server, statusCode: 409);

MembershipApplication _app(int id, {String status = 'under_review'}) =>
    MembershipApplication.fromJson(applicationJson(id: id, status: status));

void main() {
  late _MockRepo repo;
  late MembershipApplicationsCubit cubit;

  void answerList(Future<List<MembershipApplication>> Function() answer) => when(
      () => repo.list(status: any(named: 'status'), search: any(named: 'search'))).thenAnswer((_) => answer());
  VerificationResult listCalls() =>
      verify(() => repo.list(status: any(named: 'status'), search: any(named: 'search')));

  setUp(() async {
    repo = _MockRepo();
    answerList(() async => [_app(1), _app(2)]);
    when(() => repo.approve(any())).thenAnswer((_) async {});
    when(() => repo.reject(any(), any())).thenAnswer((_) async {});
    when(() => repo.letter(any())).thenAnswer((_) async => [1, 2]);
    cubit = MembershipApplicationsCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.load();
    listCalls().called(1);
  });

  test('a decision that worked says so and refreshes the list', () async {
    answerList(() async => [_app(1, status: 'approved'), _app(2)]);

    expect(await cubit.approve(_app(1)), isTrue);
    await pumpEventQueue();

    verify(() => repo.approve(1)).called(1);
    expect(cubit.state.items.first.status, 'approved');
    expect(cubit.state.busyId, isNull);
  });

  test('a failed decision says so and keeps the rows on screen', () async {
    when(() => repo.reject(any(), any())).thenThrow(_offline);

    expect(await cubit.reject(_app(1), 'কাগজ অস্পষ্ট'), isFalse);
    await pumpEventQueue();

    expect(cubit.state.actionError, _offline);
    expect(cubit.state.items, hasLength(2));
    expect(cubit.state.loadFailed, isFalse);
    verifyNever(() => repo.list(status: any(named: 'status'), search: any(named: 'search')));
  });

  test('when somebody else decided first the list is read again', () async {
    when(() => repo.approve(any())).thenThrow(_conflict);

    expect(await cubit.approve(_app(1)), isFalse);
    await pumpEventQueue();

    expect(cubit.state.actionError, _conflict);
    listCalls().called(1);
  });

  test('a second decision is ignored while the first one runs', () async {
    final running = Completer<void>();
    when(() => repo.approve(1)).thenAnswer((_) => running.future);

    final first = cubit.approve(_app(1));
    expect(cubit.state.busyId, 1);
    expect(await cubit.approve(_app(1)), isFalse);
    expect(await cubit.reject(_app(2), 'কারণ'), isFalse);
    running.complete();

    expect(await first, isTrue);
    verify(() => repo.approve(1)).called(1);
    verifyNever(() => repo.reject(any(), any()));
  });

  test('a slow older answer never replaces the newer one', () async {
    final slow = Completer<List<MembershipApplication>>();
    when(() => repo.list(status: 'received', search: any(named: 'search'))).thenAnswer((_) => slow.future);
    when(() => repo.list(status: 'approved', search: any(named: 'search')))
        .thenAnswer((_) async => [_app(9, status: 'approved')]);

    final older = cubit.setStatus('received');
    await cubit.setStatus('approved');
    slow.complete([_app(3, status: 'received')]);
    await older;

    expect(cubit.state.items.single.id, 9);
    expect(cubit.state.loading, isFalse);
  });

  test('another filter clears the rows of the previous one at once', () async {
    final waiting = Completer<List<MembershipApplication>>();
    answerList(() => waiting.future);

    final load = cubit.setStatus('rejected');

    expect(cubit.state.items, isEmpty);
    expect(cubit.state.loading, isTrue);
    waiting.complete(const []);
    await load;
  });

  test('leaving the page while requests run raises nothing', () async {
    final list = Completer<List<MembershipApplication>>();
    final decision = Completer<void>();
    answerList(() => list.future);
    when(() => repo.approve(1)).thenAnswer((_) => decision.future);
    final load = cubit.load();
    final approve = cubit.approve(_app(1));

    await cubit.close();
    list.complete(const []);
    decision.complete();

    await expectLater(Future.wait([load, approve]), completes);
  });

  test('the letter is returned; a failure gives null and the reason', () async {
    expect(await cubit.letter(_app(1)), [1, 2]);
    verifyNever(() => repo.list(status: any(named: 'status'), search: any(named: 'search')));

    when(() => repo.letter(any())).thenThrow(_offline);
    expect(await cubit.letter(_app(1)), isNull);
    expect(cubit.state.actionError, _offline);
  });
}
