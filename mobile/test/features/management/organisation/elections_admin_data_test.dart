import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/domain/election_admin_entities.dart';
import 'package:kaundia_app/features/management/data/elections_admin_repository.dart';
import 'package:kaundia_app/features/management/presentation/bloc/elections_admin_cubits.dart';
import 'package:mocktail/mocktail.dart';

import 'election_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

const _offline = ApiException(type: ApiExceptionType.network);
const _draft = ElectionDraft(
  title: 'কমিটি',
  nominationStart: '2026-10-01',
  nominationEnd: '2026-10-05',
  votingStart: '2026-10-10',
  votingEnd: '2026-10-12',
);

void main() {
  late _MockApi api;
  late ElectionsAdminRepository repo;

  setUp(() {
    api = _MockApi();
    repo = ElectionsAdminRepository(apiClient: api);
    when(() => api.getUri('/elections')).thenAnswer((_) async => {
          'items': [electionJson(), electionJson(id: 2, status: 'cancelled')],
          'today': '2026-10-01',
        });
    when(() => api.getUri('/elections/3/admin')).thenAnswer((_) async => electionAdminJson(eligibleVoters: 120));
    when(() => api.post(any(), any())).thenAnswer((_) async => electionJson(id: 9));
  });
  void sent(String path, Map<String, dynamic> body) => verify(() => api.post(path, body)).called(1);

  group('repository', () {
    test('admins see drafts and cancelled elections too', () async {
      expect((await repo.elections()).map((e) => e.status), ['draft', 'cancelled']);
    });

    test('creates with the backend field names', () async {
      expect((await repo.create(_draft)).id, 9);
      sent('/elections', {
        'title': 'কমিটি',
        'nomination_start': '2026-10-01',
        'nomination_end': '2026-10-05',
        'voting_start': '2026-10-10',
        'voting_end': '2026-10-12',
      });
    });

    test('reads the whole admin detail', () async {
      final d = await repo.detail(3);
      expect((d.election.id, d.eligibleVoters, d.confirmedAt), (3, 120, null));
      final n = d.nominations.first;
      expect((n.id, n.postKey, n.memberId, n.memberName, n.status, n.statement),
          (5, 'president', 41, 'রহিম', 'pending', 'সেবা করতে চাই'));
      expect((d.counts.single.postKey, d.counts.single.votesTotal), ('president', 9));
      final c = d.complaints.first;
      expect((c.id, c.subject, c.details, c.against, c.status), (5, 'প্রচারণা', 'সময়ের পরে প্রচারণা', 'করিম', 'submitted'));
      expect(d.complaints.last.resolution, 'নাম যোগ হয়েছে');
      expect((d.nameOf(41), d.nameOf(42), d.nameOf(99)), ('রহিম', null, null));
    });

    test('every step has its own address', () async {
      for (final (step, path) in [
        (ElectionStep.openNominations, 'open-nominations'),
        (ElectionStep.closeNominations, 'close-nominations'),
        (ElectionStep.openVoting, 'open-voting'),
        (ElectionStep.tabulate, 'tabulate'),
        (ElectionStep.confirm, 'confirm'),
        (ElectionStep.cancel, 'cancel'),
      ]) {
        await repo.take(3, step);
        sent('/elections/3/$path', {});
      }
    });

    test('decisions and the result sheet', () async {
      await repo.decideNomination(5, approve: true);
      sent('/elections/nominations/5/decide', {'approved': true});
      await repo.decideComplaint(5, uphold: true, resolution: 'ঠিক');
      sent('/elections/complaints/5/decide', {'status': 'resolved', 'resolution': 'ঠিক'});
      await repo.decideComplaint(5, uphold: false, resolution: 'না');
      sent('/elections/complaints/5/decide', {'status': 'rejected', 'resolution': 'না'});
      when(() => api.downloadBytes('/elections/3/result-sheet.pdf')).thenAnswer((_) async => [1]);
      expect(await repo.resultSheet(3), [1]);
    });
  });

  group('rules', () {
    Future<ElectionAdminDetail> detail(String status, {List<String> nominations = const []}) {
      when(() => api.getUri('/elections/3/admin'))
          .thenAnswer((_) async => electionAdminJson(status: status, nominations: nominations));
      return repo.detail(3);
    }

    test('each status leads to one next step; the last two to none', () async {
      for (final (status, step) in [
        ('draft', ElectionStep.openNominations),
        ('nominations_open', ElectionStep.closeNominations),
        ('nominations_closed', ElectionStep.openVoting),
        ('voting', ElectionStep.tabulate),
        ('tabulated', ElectionStep.confirm),
        ('confirmed', null),
        ('cancelled', null),
      ]) {
        final d = await detail(status);
        expect(d.nextStep, step, reason: status);
        expect(d.canCancel, step != null, reason: status);
        expect(d.canDecideNominations, status == 'nominations_open', reason: status);
        expect(d.hasResultSheet, status == 'tabulated' || status == 'confirmed', reason: status);
      }
    });

    test('voting needs an approved candidate', () async {
      expect((await detail('nominations_closed', nominations: ['rejected'])).isNextStepReady, isFalse);
      expect((await detail('nominations_closed', nominations: ['approved'])).isNextStepReady, isTrue);
      expect((await detail('draft')).isNextStepReady, isTrue);
    });

    test('the voter number means something only once the list is frozen', () async {
      expect((await detail('nominations_open')).isVoterListFrozen, isFalse);
      expect((await detail('voting')).isVoterListFrozen, isTrue);
    });

    test('the dates must follow each other; the same day is fine', () {
      expect(_draft.isInOrder, isTrue);
      const day = '2026-10-05';
      expect(
          const ElectionDraft(
                  title: '', nominationStart: day, nominationEnd: day, votingStart: day, votingEnd: day)
              .isInOrder,
          isTrue);
      expect(
          const ElectionDraft(
                  title: '', nominationStart: day, nominationEnd: day, votingStart: '2026-10-04', votingEnd: day)
              .isInOrder,
          isFalse);
    });
  });

  group('cubits', () {
    test('creating returns the election and reads the list again', () async {
      final cubit = ElectionsListCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      clearInteractions(api);
      expect((await cubit.create(_draft))?.id, 9);
      verify(() => api.getUri('/elections')).called(1);

      when(() => api.post(any(), any())).thenThrow(_offline);
      expect(await cubit.create(_draft), isNull);
      expect(cubit.state.actionError, _offline);
      expect(cubit.state.data, hasLength(2));
    });

    test('a nomination and a complaint with the same number keep their own errors', () async {
      final cubit = ElectionDetailCubit(repo, 3);
      addTearDown(cubit.close);
      await cubit.load();
      when(() => api.post(any(), any())).thenThrow(_offline);
      expect(await cubit.decideNomination(5, approve: false), isFalse);
      expect(cubit.errorOf(ElectionDetailCubit.nominationRow(5)), _offline);
      expect(cubit.errorOf(ElectionDetailCubit.stageRow), isNull);
      expect(await cubit.decideComplaint(5, uphold: true, resolution: 'ক'), _offline);
      expect(cubit.state.actionError, isNull);
      expect(await cubit.take(ElectionStep.cancel), isFalse);
      expect(cubit.errorOf(ElectionDetailCubit.stageRow), _offline);
    });
  });
}
