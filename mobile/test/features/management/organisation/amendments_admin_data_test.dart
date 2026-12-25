import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/amendments_admin_repository.dart';
import 'package:kaundia_app/features/management/presentation/bloc/amendments_admin_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'amendment_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

const _offline = ApiException(type: ApiExceptionType.network);
const _root = '/admin/amendments/proposals';

void main() {
  late _MockApi api;
  late AmendmentsAdminRepository repo;

  setUp(() {
    api = _MockApi();
    repo = AmendmentsAdminRepository(apiClient: api);
    when(() => api.getUri(_root)).thenAnswer((_) async => [proposalJson(), proposalJson(id: 2, status: 'adopted')]);
    when(() => api.getUri('/amendments/versions')).thenAnswer((_) async => [versionJson()]);
    when(() => api.getUri('/resolution-book/meetings', query: any(named: 'query')))
        .thenAnswer((_) async => meetingsJson());
    when(() => api.post(any(), any())).thenAnswer((_) async => proposalJson());
  });
  void sent(String path, Map<String, dynamic> body) => verify(() => api.post(path, body)).called(1);

  group('repository', () {
    test('reads proposals, versions and the last 50 meetings', () async {
      expect((await repo.proposals()).map((p) => p.status), ['submitted', 'adopted']);
      expect((await repo.versions()).single.isCurrent, isTrue);
      final meetings = await repo.meetings();
      expect([for (final m in meetings) (m.id, m.meetingNo, m.date, m.isNoticed)],
          [(7, 'M-2026-07', '2026-10-13', true), (8, 'M-2026-08', '2026-11-13', false)]);
      verify(() => api.getUri('/resolution-book/meetings', query: {'limit': 50})).called(1);
    });

    test('writes use the backend addresses and field names', () async {
      await repo.create(title: 'ক', rationale: 'খ', proposedText: 'গ', isDissolution: true);
      sent(_root, {'title': 'ক', 'rationale': 'খ', 'proposed_text': 'গ', 'is_dissolution': true});
      await repo.attachMeeting(1, 7);
      sent('$_root/1/attach-meeting', {'meeting_id': 7});
      await repo.decide(1, const VoteTally(votesFor: 5, against: 2, abstain: 1));
      sent('$_root/1/decide', {'votes_for': 5, 'votes_against': 2, 'votes_abstain': 1});
      await repo.reject(1, 'কারণ');
      sent('$_root/1/reject', {'reason': 'কারণ'});
      await repo.seed('মূল');
      sent('/admin/amendments/versions/seed', {'full_text': 'মূল', 'changes_summary': null});
      when(() => api.downloadBytes('$_root/2/certificate.pdf')).thenAnswer((_) async => [1]);
      expect(await repo.certificate(2), [1]);
    });
  });

  group('cubit', () {
    late AmendmentsAdminCubit cubit;
    setUp(() => cubit = AmendmentsAdminCubit(repo));
    tearDown(() => cubit.close());

    test('without versions or meetings the proposals still show, and it is known why', () async {
      when(() => api.getUri('/amendments/versions')).thenThrow(_offline);
      when(() => api.getUri('/resolution-book/meetings', query: any(named: 'query'))).thenThrow(_offline);
      await cubit.load();
      expect(cubit.state.loadError, isNull);
      expect(cubit.state.data!.proposals, hasLength(2));
      expect(cubit.state.data!.versions, isNull);
      expect(cubit.state.data!.meetings, isEmpty);
    });

    test('without proposals there is an error', () async {
      when(() => api.getUri(_root)).thenThrow(_offline);
      await cubit.load();
      expect(cubit.state.loadError, _offline);
    });

    test('a saved vote reads proposals and versions again', () async {
      await cubit.load();
      clearInteractions(api);
      expect(await cubit.decideVotes(1, const VoteTally(votesFor: 5, against: 2, abstain: 1)), isNull);
      verify(() => api.getUri(_root)).called(1);
      verify(() => api.getUri('/amendments/versions')).called(1);
    });

    test('failures stay with their own row or dialog', () async {
      await cubit.load();
      when(() => api.post(any(), any())).thenThrow(_offline);
      expect(await cubit.attachMeeting(1, 7), isFalse);
      expect(cubit.errorOf(1), _offline);
      expect(cubit.errorOf(2), isNull);
      expect(await cubit.reject(1, 'ক'), _offline);
      expect(cubit.state.actionError, isNull);
      expect(await cubit.create(title: '', rationale: '', proposedText: '', isDissolution: false), isFalse);
      expect(cubit.errorOf(AmendmentsAdminCubit.createRow), _offline);
      expect(await cubit.seed('ক'), isFalse);
      expect(cubit.errorOf(AmendmentsAdminCubit.seedRow), _offline);
    });
  });
}
