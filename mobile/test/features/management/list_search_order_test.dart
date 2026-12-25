import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/members_bloc.dart';
import 'package:kaundia_app/features/management/presentation/bloc/submissions_bloc.dart';

class _Repo extends Mock implements AdminRepository {}

/// Two searches run at once and the older one answers last.
void main() {
  late _Repo repo;
  setUp(() => repo = _Repo());

  test('members: an older search that answers late is ignored', () async {
    final slow = Completer<List<Member>>();
    final fast = Completer<List<Member>>();
    when(() => repo.listMembers(search: 'old')).thenAnswer((_) => slow.future);
    when(() => repo.listMembers(search: 'new')).thenAnswer((_) => fast.future);
    final bloc = MembersBloc(repository: repo);

    bloc.add(const MembersSearchChanged('old'));
    await pumpEventQueue();
    bloc.add(const MembersSearchChanged('new'));
    await pumpEventQueue();
    fast.complete(const []);
    await pumpEventQueue();
    slow.completeError(StateError('late'));
    await pumpEventQueue();

    expect(bloc.state.search, 'new');
    expect(bloc.state.loading, isFalse);
    expect(bloc.state.error, isNull);
    await bloc.close();
  });

  test('submissions: an older search that answers late is ignored', () async {
    final slow = Completer<List<SubmissionSummary>>();
    final fast = Completer<List<SubmissionSummary>>();
    when(() => repo.listSubmissions(status: any(named: 'status'), search: 'old')).thenAnswer((_) => slow.future);
    when(() => repo.listSubmissions(status: any(named: 'status'), search: 'new')).thenAnswer((_) => fast.future);
    final bloc = SubmissionsBloc(repository: repo);

    bloc.add(const SubmissionsSearchChanged('old'));
    await pumpEventQueue();
    bloc.add(const SubmissionsSearchChanged('new'));
    await pumpEventQueue();
    slow.complete(const []);
    await pumpEventQueue();
    expect(bloc.state.loading, isTrue, reason: 'the newer search is still running');
    fast.complete(const []);
    await pumpEventQueue();
    expect(bloc.state.loading, isFalse);
    await bloc.close();
  });
}
