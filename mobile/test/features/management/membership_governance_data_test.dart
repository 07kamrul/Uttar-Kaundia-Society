import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/data/membership_repository.dart';
import 'package:kaundia_app/features/management/data/membership_governance_repository.dart';
import 'package:kaundia_app/features/management/presentation/bloc/membership_governance_cubits.dart';
import 'package:mocktail/mocktail.dart';

import '../membership/membership_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

class _MockRepo extends Mock implements MembershipGovernanceRepository {}

const _offline = ApiException(type: ApiExceptionType.network);
const _conflict = ApiException(type: ApiExceptionType.server, statusCode: 409);

/// Row of GET /admin/members-arrears, spelled like the backend.
Map<String, dynamic> arrearJson({int id = 41, num due = 600}) => {
      'member_id': id,
      'full_name': 'রহিম',
      'months_expected': 12,
      'expected_amount': 1200.0,
      'paid_amount': 1200 - due,
      'arrears_amount': due,
      'in_arrears': due > 0,
    };

void main() {
  group('MembershipGovernanceRepository', () {
    late _MockApi api;
    late MembershipGovernanceRepository repo;

    setUp(() {
      api = _MockApi();
      repo = MembershipGovernanceRepository(apiClient: api);
      when(() => api.post(any(), any())).thenAnswer((_) async => <String, dynamic>{});
    });
    void answer(String path, Object body) => when(() => api.getUri(path)).thenAnswer((_) async => body);
    void sent(String path, Map<String, dynamic> body) => verify(() => api.post(path, body)).called(1);

    test('reads each list from its own admin endpoint', () async {
      answer('/admin/fee-waivers', [
        {...waiverJson(), 'member_name': 'রহিম'},
      ]);
      answer('/admin/membership-actions', [
        {...actionJson(), 'member_name': 'করিম'},
      ]);
      answer('/admin/appeals', [
        {...appealJson(), 'reviewer_name': 'এডমিন'},
      ]);
      answer('/admin/data-correction-requests', [
        {...correctionJson(), 'member_name': 'রহিম'},
      ]);

      final waiver = (await repo.waivers()).single;
      expect((waiver.memberName, waiver.memberId, waiver.months), ('রহিম', 41, 6));
      expect((await repo.actions()).single.responseDeadline, '2026-12-31');
      expect((await repo.appeals()).single.reviewerName, 'এডমিন');
      expect((await repo.corrections()).single.requestedValue, '01712345678');
    });

    test('arrears are the items of the answer', () async {
      answer('/admin/members-arrears', {
        'base_monthly': 100,
        'items': [arrearJson()],
      });

      final item = (await repo.arrears()).single;

      expect(item.memberId, 41);
      expect(item.fullName, 'রহিম');
      expect(item.monthsExpected, 12);
      expect((item.expectedAmount, item.paidAmount, item.arrearsAmount), (1200, 600, 600));
      expect(item.inArrears, isTrue);
    });

    test('waiver and correction decisions send the backend status words', () async {
      await repo.decideWaiver(3, approve: true);
      sent('/admin/fee-waivers/3/decide', {'status': 'approved'});
      await repo.decideWaiver(3, approve: false);
      sent('/admin/fee-waivers/3/decide', {'status': 'rejected'});
      await repo.decideCorrection(2, apply: true);
      sent('/admin/data-correction-requests/2/decide', {'status': 'applied'});
      await repo.decideCorrection(2, apply: false);
      sent('/admin/data-correction-requests/2/decide', {'status': 'rejected'});
    });

    test('a written notice goes to the member and tells whether the e-mail left', () async {
      when(() => api.post('/admin/member-governance/41/suspension-notice', any()))
          .thenAnswer((_) async => {...actionJson(), 'notification_email_sent': true});
      expect(await repo.sendNotice(memberId: 41, reason: 'চাঁদা বকেয়া'), isTrue);
      sent('/admin/member-governance/41/suspension-notice', {'reason': 'চাঁদা বকেয়া'});

      when(() => api.post('/admin/membership-actions/5/notice', any()))
          .thenAnswer((_) async => {...actionJson(), 'notification_email_sent': false});
      expect(await repo.markNoticed(5), isFalse);
      sent('/admin/membership-actions/5/notice', {});
    });

    test('closing an action, cancelling it and assigning a reviewer', () async {
      await repo.decideAction(5, decision: 'সাসপেনশন নিশ্চিত', confirm: true);
      sent('/admin/membership-actions/5/decide', {'decision': 'সাসপেনশন নিশ্চিত', 'confirm_action': true});
      await repo.cancelAction(5);
      sent('/admin/membership-actions/5/cancel', {});
      await repo.assignAppeal(9, 12);
      sent('/admin/appeals/9/assign', {'reviewer_admin_id': 12});
    });
  });

  group('decision cubits', () {
    late _MockRepo repo;
    final waiver = feeWaiverFromApi(waiverJson());

    setUp(() {
      repo = _MockRepo();
      when(repo.waivers).thenAnswer((_) async => [waiver]);
      when(repo.actions).thenAnswer((_) async => [membershipActionFromApi(actionJson())]);
      when(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).thenAnswer((_) async {});
      when(() => repo.decideAction(any(), decision: any(named: 'decision'), confirm: any(named: 'confirm')))
          .thenAnswer((_) async {});
      when(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason')))
          .thenAnswer((_) async => true);
    });
    Future<WaiverDecisionsCubit> waivers() async {
      final cubit = WaiverDecisionsCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      return cubit;
    }

    test('after a decision the list is read again', () async {
      final cubit = await waivers();
      expect(cubit.count, 1);
      when(repo.waivers).thenAnswer((_) async => [
            feeWaiverFromApi({...waiverJson(), 'status': 'approved'}),
          ]);

      expect(await cubit.decideWaiver(waiver, approve: true), isTrue);

      verify(() => repo.decideWaiver(3, approve: true)).called(1);
      expect(cubit.state.data!.single.status, 'approved');
      expect(cubit.state.busy, isFalse);
    });

    test('a failed decision keeps the rows and knows which row it was', () async {
      when(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).thenThrow(_offline);
      final cubit = await waivers();

      expect(await cubit.decideWaiver(waiver, approve: false), isFalse);

      expect(cubit.state.actionError, _offline);
      expect(cubit.row, 3);
      expect(cubit.state.data, hasLength(1));
      verify(repo.waivers).called(1);
    });

    test('when somebody else decided first the list is read again', () async {
      when(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).thenThrow(_conflict);
      final cubit = await waivers();

      expect(await cubit.decideWaiver(waiver, approve: true), isFalse);

      expect(cubit.state.actionError, _conflict);
      verify(repo.waivers).called(2);
    });

    test('a failed refresh asks for a retry instead of showing decided rows as open', () async {
      final cubit = await waivers();
      when(repo.waivers).thenThrow(_offline);

      expect(await cubit.decideWaiver(waiver, approve: true), isTrue);

      expect(cubit.state.loadError, _offline);
      expect(cubit.count, isNull);
    });

    test('a second decision is ignored while the first one runs', () async {
      final running = Completer<void>();
      when(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).thenAnswer((_) => running.future);
      final cubit = await waivers();

      final first = cubit.decideWaiver(waiver, approve: true);
      expect(await cubit.decideWaiver(waiver, approve: false), isFalse);
      running.complete();

      expect(await first, isTrue);
      verify(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).called(1);
    });

    test('the recorded decision names what was confirmed', () async {
      final cubit = MembershipActionsCubit(repo);
      addTearDown(cubit.close);
      final suspend = membershipActionFromApi(actionJson());
      final terminate = membershipActionFromApi({...actionJson(id: 6), 'type': 'terminate'});

      await cubit.confirmAction(suspend);
      await cubit.confirmAction(terminate);
      await cubit.dropAction(suspend);

      verifyInOrder([
        () => repo.decideAction(5, decision: 'সাসপেনশন নিশ্চিত', confirm: true),
        () => repo.decideAction(6, decision: 'বহিষ্কার নিশ্চিত', confirm: true),
        () => repo.decideAction(5, decision: 'মামলা খারিজ', confirm: false),
      ]);
    });

    test('the notice form reports sent, sent without e-mail, and failure', () async {
      final cubit = SuspensionNoticeCubit(repo);
      addTearDown(cubit.close);

      expect(await cubit.send(memberId: 41, reason: 'বকেয়া'), isTrue);
      expect(cubit.state.outcome, NoticeOutcome.emailed);

      when(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason')))
          .thenAnswer((_) async => false);
      await cubit.send(memberId: 41, reason: 'বকেয়া');
      expect(cubit.state.outcome, NoticeOutcome.notEmailed);

      when(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason'))).thenThrow(_offline);
      expect(await cubit.send(memberId: 41, reason: 'বকেয়া'), isFalse);
      expect(cubit.state.outcome, isNull);
      expect(cubit.state.error, _offline);
      expect(cubit.state.isSending, isFalse);
    });

    test('the notice is not sent twice', () async {
      final running = Completer<bool>();
      when(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason')))
          .thenAnswer((_) => running.future);
      final cubit = SuspensionNoticeCubit(repo);
      addTearDown(cubit.close);

      final first = cubit.send(memberId: 41, reason: 'বকেয়া');
      expect(await cubit.send(memberId: 41, reason: 'বকেয়া'), isFalse);
      running.complete(true);
      await first;

      verify(() => repo.sendNotice(memberId: 41, reason: 'বকেয়া')).called(1);
    });

    test('totals add up every member', () {
      final totals = ArrearTotals.of([
        arrearItemFromApi(arrearJson()),
        arrearItemFromApi(arrearJson(id: 42, due: 0)),
      ]);
      expect((totals.expected, totals.paid, totals.due), (2400, 1800, 600));
    });
  });
}
