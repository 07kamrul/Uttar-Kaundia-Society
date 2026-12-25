import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/data/governance_mappers.dart';
import 'package:kaundia_app/features/management/data/complaints_admin_repository.dart';
import 'package:kaundia_app/features/management/presentation/bloc/complaints_admin_cubit.dart';
import 'package:kaundia_app/features/management/presentation/bloc/row_decision_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'complaint_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

const _offline = ApiException(type: ApiExceptionType.network);
const _conflict = ApiException(type: ApiExceptionType.server, statusCode: 409);

void main() {
  late _MockApi api;
  late ComplaintsAdminRepository repo;

  setUp(() {
    api = _MockApi();
    repo = ComplaintsAdminRepository(apiClient: api);
    when(() => api.getUri('/admin/complaints')).thenAnswer((_) async => [complaintJson()]);
    when(() => api.getUri('/complaints/constants')).thenAnswer((_) async => constantsJson);
    when(() => api.post(any(), any())).thenAnswer((_) async => complaintJson());
  });
  void sent(String path, Map<String, dynamic> body) => verify(() => api.post(path, body)).called(1);

  group('repository', () {
    test('reads every field the admin sees', () async {
      final c = (await repo.complaints()).single;
      expect((c.id, c.complaintNo, c.complainantName), (7, 'KRMF-AB-2026-0007', 'রহিম'));
      expect((c.assignedAdminName, c.hasEvidence, c.category), ('হাসান', false, 'service'));
      expect((c.submittedAt, c.acknowledgedAt, c.firstUpdateAt), ('2026-10-01T04:00:00Z', null, null));
      expect(c.timeline[1].actor, 'হাসান');
      expect(c.timeline.first.note, 'বিষয়ের নোট');
      expect((await repo.categories()).single.label, 'সেবা সংক্রান্ত');
    });

    test('sends each action the way the backend takes it', () async {
      await repo.acknowledge(7);
      sent('/admin/complaints/7/acknowledge', {});
      await repo.assign(7, 5);
      sent('/admin/complaints/7/assign', {'admin_id': 5});
      await repo.sendUpdate(7, 'দেখছি');
      sent('/admin/complaints/7/update', {'note': 'দেখছি'});
      await repo.resolve(7, 'বাতি লাগানো হয়েছে');
      sent('/admin/complaints/7/resolve', {'resolution_note': 'বাতি লাগানো হয়েছে'});
      await repo.close(7);
      sent('/admin/complaints/7/close', {});
    });

    test('downloads the letter and the evidence', () async {
      when(() => api.downloadBytes('/admin/complaints/7/letter.pdf')).thenAnswer((_) async => [1]);
      when(() => api.downloadBytes('/member/complaints/7/evidence/download')).thenAnswer((_) async => [2]);
      expect(await repo.letter(7), [1]);
      expect(await repo.evidence(7), [2]);
    });
  });

  group('allowed actions', () {
    List<bool> actions(String status, {String? acknowledgedAt}) {
      final c = complaintFromApi(complaintJson(status: status, acknowledgedAt: acknowledgedAt));
      return [c.canAcknowledge, c.canUpdate, c.canResolve, c.canClose];
    }

    test('follow the status rules of the backend', () {
      const at = '2026-10-02T04:00:00Z';
      expect(actions('submitted'), [true, true, true, false]);
      expect(actions('investigating'), [true, true, true, false]);
      expect(actions('acknowledged', acknowledgedAt: at), [false, true, true, false]);
      expect(actions('resolved', acknowledgedAt: at), [false, false, false, true]);
      expect(actions('closed', acknowledgedAt: at), [false, false, false, false]);
      expect(actions('rejected', acknowledgedAt: at), [false, false, true, false]);
    });

    test('a finished complaint never acknowledged does not offer it: that would reopen it', () {
      for (final status in ['resolved', 'closed', 'rejected']) {
        expect(actions(status).first, isFalse, reason: status);
      }
    });

    test('overdue counts a late first update only while there is none', () {
      final late = {
        ...complaintJson(),
        'sla_update': {'state': 'overdue', 'days_remaining': -1},
      };
      expect(complaintFromApi(late).isOverdue, isTrue);
      expect(complaintFromApi({...late, 'first_update_at': '2026-10-30T04:00:00Z'}).isOverdue, isFalse);
      expect(complaintFromApi(complaintJson(ackState: 'overdue')).isOverdue, isTrue);
    });
  });

  group('cubit', () {
    late ComplaintsAdminCubit cubit;
    setUp(() => cubit = ComplaintsAdminCubit(repo));
    tearDown(() => cubit.close());

    test('the list shows without the category names too', () async {
      when(() => api.getUri('/complaints/constants')).thenThrow(_offline);
      await cubit.load();
      expect(cubit.state.data!.complaints, hasLength(1));
      expect(cubit.state.data!.categoryName('service'), isNull);
    });

    test('a list that cannot be read is an error', () async {
      when(() => api.getUri('/admin/complaints')).thenThrow(_offline);
      await cubit.load();
      expect(cubit.state.loadError, _offline);
    });

    test('a saved action reads the list again', () async {
      await cubit.load();
      clearInteractions(api);
      expect(await cubit.acknowledge(7), isTrue);
      verify(() => api.getUri('/admin/complaints')).called(1);
    });

    test('a failed action keeps the list and tells the row', () async {
      when(() => api.post(any(), any())).thenThrow(_offline);
      await cubit.load();
      expect(await cubit.closeComplaint(7), isFalse);
      expect(cubit.errorOf(7), _offline);
      expect(cubit.errorOf(8), isNull);
      expect(cubit.state.data!.complaints, hasLength(1));
    });

    test('a failure in a dialog is returned and not left on the row', () async {
      when(() => api.post(any(), any())).thenThrow(_conflict);
      await cubit.load();
      clearInteractions(api);
      expect(await cubit.resolve(7, 'ক'), _conflict);
      expect(cubit.errorOf(7), isNull);
      verify(() => api.getUri('/admin/complaints')).called(1);
      when(() => api.post(any(), any())).thenAnswer((_) async => complaintJson());
      expect(await cubit.sendUpdate(7, 'খ'), isNull);
    });

    test('one action at a time', () async {
      final saving = Completer<Object>();
      when(() => api.post(any(), any())).thenAnswer((_) => saving.future);
      await cubit.load();
      final first = cubit.acknowledge(7);
      expect(cubit.isSaving(7), isTrue);
      expect(await cubit.assign(7, 5), isFalse);
      expect(await cubit.sendUpdate(7, 'খ'), isA<RowDecisionRefused>());
      saving.complete(complaintJson());
      expect(await first, isTrue);
      verify(() => api.post(any(), any())).called(1);
    });
  });
}
