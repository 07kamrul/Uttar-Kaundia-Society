import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/data/membership_repository.dart';
import 'package:kaundia_app/features/management/data/membership_governance_repository.dart';
import 'package:kaundia_app/features/management/pages/membership_governance_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import '../membership/membership_fixtures.dart';
import 'membership_governance_data_test.dart' show arrearJson;

class _MockRepo extends Mock implements MembershipGovernanceRepository {}

const _server = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback secret');
const _conflict = ApiException(type: ApiExceptionType.server, statusCode: 409);

/// Tab -> the permission its backend endpoints ask for.
const _tabs = {
  'waivers': 'member_waiver.manage',
  'actions': 'member_suspension.manage',
  'appeals': 'membership_appeal.manage',
  'corrections': 'member.manage',
  'arrears': 'member.view_all',
};

void main() {
  final bn = AppLocalizationsBn();
  late _MockRepo repo;

  setUp(() {
    repo = _MockRepo();
    when(repo.waivers).thenAnswer((_) async => [
          feeWaiverFromApi({...waiverJson(), 'member_name': 'রহিম'}),
          feeWaiverFromApi({
            ...waiverJson(),
            'id': 4,
            'type': 'waiver',
            'status': 'approved',
            'decided_at': '2026-10-05T10:00:00',
          }),
        ]);
    when(repo.actions).thenAnswer((_) async => [
          membershipActionFromApi({...actionJson(), 'member_name': 'রহিম'}),
          membershipActionFromApi({...actionJson(id: 6), 'member_id': 42, 'member_name': 'করিম', 'type': 'terminate'}),
          membershipActionFromApi({...actionJson(id: 7, status: 'draft'), 'member_id': 43, 'member_name': 'সালাম'}),
          membershipActionFromApi({...actionJson(id: 8, status: 'decided'), 'member_id': 44, 'member_name': 'জব্বার'}),
        ]);
    when(repo.appeals).thenAnswer((_) async => [
          membershipAppealFromApi(appealJson()),
          membershipAppealFromApi({...appealJson(), 'id': 10, 'status': 'upheld', 'reviewer_name': 'হাসান'}),
        ]);
    when(repo.corrections).thenAnswer((_) async => [
          dataCorrectionFromApi({...correctionJson(), 'member_name': 'রহিম'}),
          dataCorrectionFromApi({...correctionJson(status: 'applied'), 'id': 3, 'handled_at': '2026-10-06T10:00:00'}),
        ]);
    when(repo.arrears).thenAnswer((_) async =>
        [arrearItemFromApi(arrearJson()), arrearItemFromApi(arrearJson(id: 42, due: 0))]);
    when(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).thenAnswer((_) async {});
    when(() => repo.decideCorrection(any(), apply: any(named: 'apply'))).thenAnswer((_) async {});
    when(() => repo.decideAction(any(), decision: any(named: 'decision'), confirm: any(named: 'confirm')))
        .thenAnswer((_) async {});
    when(() => repo.markNoticed(any())).thenAnswer((_) async => true);
    when(() => repo.cancelAction(any())).thenAnswer((_) async {});
    when(() => repo.assignAppeal(any(), any())).thenAnswer((_) async {});
    when(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason')))
        .thenAnswer((_) async => true);
  });

  Future<void> press(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, {String? tab, Set<String>? permissions}) async {
    await pumpBn(tester, MembershipGovernancePage(repository: repo, permissions: permissions ?? _tabs.values.toSet()));
    if (tab != null) await press(tester, 'governanceTab_$tab');
  }

  Finder inDialog(Finder matching) => find.descendant(of: find.byType(AlertDialog), matching: matching);
  Future<void> answer(WidgetTester tester, String label) async {
    await tester.tap(inDialog(find.text(label)).last);
    await tester.pumpAndSettle();
  }

  Finder inTab(String tab, String text) =>
      find.descendant(of: find.byKey(Key('governanceTab_$tab')), matching: find.text(text));

  group('tabs', () {
    testWidgets('each tab needs its own permission and only allowed lists are read', (tester) async {
      for (final MapEntry(key: tab, value: permission) in _tabs.entries) {
        clearInteractions(repo);
        await open(tester, permissions: {permission});
        for (final other in _tabs.keys) {
          expect(find.byKey(Key('governanceTab_$other')), other == tab ? findsOneWidget : findsNothing,
              reason: '$other with $permission');
        }
        verifyNever(tab == 'waivers' ? repo.actions : repo.waivers);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('show how many rows each list has', (tester) async {
      await open(tester);
      expect(inTab('waivers', '(২)'), findsOneWidget);
      expect(inTab('actions', '(৪)'), findsOneWidget);
      expect(inTab('arrears', '(২)'), findsOneWidget);
    });

    testWidgets('a list that cannot be read offers a retry and leaves the others alone', (tester) async {
      when(repo.waivers).thenThrow(_server);
      await open(tester);
      expect(find.text(bn.commonLoadFailed), findsOneWidget);
      expect(find.text(bn.membershipGovernanceEmptyWaivers), findsNothing);
      expect(find.textContaining('Traceback'), findsNothing);
      expect(inTab('waivers', '(২)'), findsNothing);
      expect(inTab('actions', '(৪)'), findsOneWidget);

      when(repo.waivers).thenAnswer((_) async => const []);
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(find.text(bn.membershipGovernanceEmptyWaivers), findsOneWidget);

      await press(tester, 'governanceTab_corrections');
      expect(find.text('01712345678'), findsWidgets);
    });

    testWidgets('opening a tab reads its list again', (tester) async {
      await open(tester);
      clearInteractions(repo);
      await press(tester, 'governanceTab_appeals');
      verify(repo.appeals).called(1);
      verifyNever(repo.waivers);
    });

    testWidgets('every tab fits a 320dp phone with double-size text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      useTallViewport(tester, width: 320, height: 9000);
      await tester.pumpWidget(
          appWith(MembershipGovernancePage(repository: repo, permissions: _tabs.values.toSet())));
      await tester.pumpAndSettle();
      for (final tab in _tabs.keys) {
        await press(tester, 'governanceTab_$tab');
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  });

  group('waivers', () {
    testWidgets('show who asks for what; only open requests can be decided', (tester) async {
      await open(tester);
      expect(find.text('রহিম'), findsOneWidget);
      expect(find.text('#৪১'), findsNWidgets(2));
      expect(find.textContaining('৬ ${bn.membershipGovernanceWaiversMonthsShort}'), findsOneWidget);
      expect(find.text(bn.membershipGovWaiverStatusesPending), findsOneWidget);
      expect(find.byKey(const Key('waiverApprove_3')), findsOneWidget);
      expect(find.byKey(const Key('waiverApprove_4')), findsNothing);
      expect(find.text('৫ অক্টোবর ২০২৬'), findsOneWidget);
    });

    testWidgets('approve and reject ask first and send one decision', (tester) async {
      await open(tester);
      await press(tester, 'waiverApprove_3');
      expect(inDialog(find.textContaining('রহিম')), findsOneWidget);
      await answer(tester, bn.commonCancel);
      verifyNever(() => repo.decideWaiver(any(), approve: any(named: 'approve')));

      await press(tester, 'waiverApprove_3');
      await answer(tester, bn.membershipGovernanceApprove);
      verify(() => repo.decideWaiver(3, approve: true)).called(1);

      await press(tester, 'waiverReject_3');
      await answer(tester, bn.membershipGovernanceReject);
      verify(() => repo.decideWaiver(3, approve: false)).called(1);
    });

    testWidgets('no other decision can start while one is being saved', (tester) async {
      final saving = Completer<void>();
      when(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).thenAnswer((_) => saving.future);
      await open(tester);
      await press(tester, 'waiverApprove_3');
      await tester.tap(inDialog(find.text(bn.membershipGovernanceApprove)).last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final reject = tester.widget<ButtonStyleButton>(find.descendant(
          of: find.byKey(const Key('waiverReject_3')), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)));
      expect(reject.onPressed, isNull);
      saving.complete();
      await tester.pumpAndSettle();
      verify(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).called(1);
    });

    testWidgets('a failure is told at the request itself', (tester) async {
      when(() => repo.decideWaiver(any(), approve: any(named: 'approve'))).thenThrow(_server);
      await open(tester);
      await press(tester, 'waiverApprove_3');
      await answer(tester, bn.membershipGovernanceApprove);
      expect(find.descendant(of: find.byKey(const Key('waiver_3')), matching: find.text(bn.apiErrorServer)),
          findsOneWidget);
      expect(find.textContaining('Traceback'), findsNothing);
    });
  });

  group('suspension and termination', () {
    Future<void> fillNotice(WidgetTester tester, {String id = '৪১', String reason = 'চাঁদা বকেয়া'}) async {
      await tester.enterText(find.byKey(const Key('noticeMemberId')), id);
      await tester.enterText(find.byKey(const Key('noticeReason')), reason);
      await press(tester, 'noticeSend');
    }

    testWidgets('a notice needs a member number and a reason', (tester) async {
      await open(tester, tab: 'actions');
      await press(tester, 'noticeSend');
      expect(find.text(bn.govFieldRequired), findsNWidgets(2));
      expect(find.byType(AlertDialog), findsNothing);
      verifyNever(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason')));
    });

    testWidgets('before sending, the notice names the member the number belongs to', (tester) async {
      await open(tester, tab: 'actions');
      await fillNotice(tester);
      expect(inDialog(find.textContaining('রহিম (#৪১)')), findsOneWidget);
      await answer(tester, bn.commonCancel);
      verifyNever(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason')));

      await press(tester, 'noticeSend');
      clearInteractions(repo);
      await answer(tester, bn.membershipGovernanceActionsSendNotice);
      verify(() => repo.sendNotice(memberId: 41, reason: 'চাঁদা বকেয়া')).called(1);
      verify(repo.actions).called(1);
      expect(find.text(bn.membershipGovernanceActionsNoticeSuccess), findsOneWidget);
      // Like the web: the reason is cleared, the number stays.
      expect(find.widgetWithText(TextFormField, 'চাঁদা বকেয়া'), findsNothing);
      expect(find.widgetWithText(TextFormField, '৪১'), findsOneWidget);
    });

    testWidgets('a notice whose e-mail did not leave is not called sent', (tester) async {
      when(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason')))
          .thenAnswer((_) async => false);
      await open(tester, tab: 'actions');
      await fillNotice(tester);
      await answer(tester, bn.membershipGovernanceActionsSendNotice);
      expect(find.text(bn.membershipGovernanceActionsNoticeNoEmail), findsOneWidget);
      expect(find.text(bn.membershipGovernanceActionsNoticeSuccess), findsNothing);
    });

    testWidgets('a failed notice keeps what was typed', (tester) async {
      when(() => repo.sendNotice(memberId: any(named: 'memberId'), reason: any(named: 'reason'))).thenThrow(_server);
      await open(tester, tab: 'actions');
      await fillNotice(tester);
      await answer(tester, bn.membershipGovernanceActionsSendNotice);
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'চাঁদা বকেয়া'), findsOneWidget);
    });

    testWidgets('suspending asks with the web question and records the decision', (tester) async {
      await open(tester, tab: 'actions');
      await press(tester, 'actionConfirm_5');
      expect(inDialog(find.text(bn.membershipGovernanceActionsSuspendConfirm)), findsOneWidget);
      await answer(tester, bn.commonCancel);
      verifyNever(() => repo.decideAction(any(), decision: any(named: 'decision'), confirm: any(named: 'confirm')));

      await press(tester, 'actionConfirm_5');
      await answer(tester, bn.membershipGovernanceActionsConfirmSuspend);
      verify(() => repo.decideAction(5, decision: 'সাসপেনশন নিশ্চিত', confirm: true)).called(1);
    });

    testWidgets('a termination is not called a suspension', (tester) async {
      await open(tester, tab: 'actions');
      expect(find.descendant(
              of: find.byKey(const Key('actionConfirm_6')),
              matching: find.text(bn.membershipGovernanceActionsConfirmTerminate)),
          findsOneWidget);
      await press(tester, 'actionConfirm_6');
      expect(inDialog(find.text(bn.membershipGovernanceActionsTerminateConfirm)), findsOneWidget);
      await answer(tester, bn.membershipGovernanceActionsConfirmTerminate);
      verify(() => repo.decideAction(6, decision: 'বহিষ্কার নিশ্চিত', confirm: true)).called(1);
    });

    testWidgets('drop, mark noticed and cancel ask first; closed cases offer nothing', (tester) async {
      await open(tester, tab: 'actions');
      await press(tester, 'actionDrop_5');
      expect(inDialog(find.textContaining('রহিম')), findsOneWidget);
      await answer(tester, bn.membershipGovernanceActionsDrop);
      verify(() => repo.decideAction(5, decision: 'মামলা খারিজ', confirm: false)).called(1);

      await press(tester, 'actionNotice_7');
      await answer(tester, bn.membershipGovernanceActionsMarkNoticed);
      verify(() => repo.markNoticed(7)).called(1);

      expect(find.text(bn.membershipGovernanceActionsNoticeSuccess), findsOneWidget);

      await press(tester, 'actionCancel_7');
      // Both choices must not be called "cancel".
      expect(inDialog(find.text(bn.commonCancel)), findsOneWidget);
      await answer(tester, bn.membershipGovernanceActionsCancel);
      verify(() => repo.cancelAction(7)).called(1);

      for (final a in ['Confirm', 'Drop', 'Notice', 'Cancel']) {
        expect(find.byKey(Key('action${a}_8')), findsNothing, reason: a);
      }
    });
  });

  group('notices in detail', () {
    testWidgets('a draft marked as noticed says so when the e-mail did not leave', (tester) async {
      when(() => repo.markNoticed(any())).thenAnswer((_) async => false);
      await open(tester, tab: 'actions');
      await press(tester, 'actionNotice_7');
      await answer(tester, bn.membershipGovernanceActionsMarkNoticed);
      expect(find.text(bn.membershipGovernanceActionsNoticeNoEmail), findsOneWidget);
      expect(find.text(bn.membershipGovernanceActionsNoticeSuccess), findsNothing);
    });

    testWidgets('a lost e-mail is told even when the list cannot be read again', (tester) async {
      when(() => repo.markNoticed(any())).thenAnswer((_) async => false);
      await open(tester, tab: 'actions');
      when(repo.actions).thenThrow(_server);
      await press(tester, 'actionNotice_7');
      await answer(tester, bn.membershipGovernanceActionsMarkNoticed);
      expect(find.text(bn.commonLoadFailed), findsOneWidget);
      expect(find.text(bn.membershipGovernanceActionsNoticeNoEmail), findsOneWidget);
    });

    testWidgets('looking up a member in the arrears list keeps the half-written notice', (tester) async {
      await open(tester, tab: 'actions');
      await tester.enterText(find.byKey(const Key('noticeReason')), 'চাঁদা বকেয়া');
      await press(tester, 'governanceTab_arrears');
      expect(find.byKey(const Key('noticeReason')), findsNothing);
      await press(tester, 'governanceTab_actions');
      expect(find.widgetWithText(TextFormField, 'চাঁদা বকেয়া'), findsOneWidget);
    });

    testWidgets('an unknown member is named by the number alone', (tester) async {
      await open(tester, tab: 'actions', permissions: {'member_suspension.manage'});
      await tester.enterText(find.byKey(const Key('noticeMemberId')), '৯৯');
      await tester.enterText(find.byKey(const Key('noticeReason')), 'বকেয়া');
      await press(tester, 'noticeSend');
      expect(inDialog(find.text(bn.membershipGovernanceActionsNoticeConfirm('#৯৯'))), findsOneWidget);
    });
  });

  group('appeals', () {
    testWidgets('state the reviewer rule and offer a reviewer only for open appeals', (tester) async {
      await open(tester, tab: 'appeals');
      expect(find.text(bn.membershipGovernanceAppealsReviewerRule), findsOneWidget);
      expect(find.text('#৯'), findsOneWidget);
      expect(find.text('দলিল ঠিক আছে'), findsNWidgets(2));
      expect(find.text('হাসান'), findsOneWidget);
      expect(find.byKey(const Key('appealAssign_9')), findsOneWidget);
      expect(find.byKey(const Key('appealAssign_10')), findsNothing);
    });

    testWidgets('assign needs a number, accepts Bangla digits and clears the field', (tester) async {
      await open(tester, tab: 'appeals');
      await press(tester, 'appealAssign_9');
      expect(find.text(bn.govFieldRequired), findsOneWidget);
      verifyNever(() => repo.assignAppeal(any(), any()));

      await tester.enterText(find.byKey(const Key('appealReviewer_9')), '১২');
      await press(tester, 'appealAssign_9');
      verify(() => repo.assignAppeal(9, 12)).called(1);
      expect(find.text('১২'), findsNothing);
    });

    testWidgets('a refused reviewer shows the rule at that appeal and keeps the number', (tester) async {
      when(() => repo.assignAppeal(any(), any())).thenThrow(_conflict);
      await open(tester, tab: 'appeals');
      await tester.enterText(find.byKey(const Key('appealReviewer_9')), '12');
      await press(tester, 'appealAssign_9');
      expect(
          find.descendant(
              of: find.byKey(const Key('appeal_9')), matching: find.text(bn.membershipGovernanceAppealsReviewerRule)),
          findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });
  });

  group('data corrections', () {
    testWidgets('show the change and say that the record does not change by itself', (tester) async {
      await open(tester, tab: 'corrections');
      expect(find.text('mobile'), findsNWidgets(2));
      expect(find.text(bn.myDataStatusesApplied), findsOneWidget);
      expect(find.text('৬ অক্টোবর ২০২৬'), findsOneWidget);

      await press(tester, 'correctionApply_2');
      expect(inDialog(find.text(bn.membershipGovernanceCorrectionsApplyConfirm('রহিম (#৪১)'))), findsOneWidget);
      await answer(tester, bn.membershipGovernanceCorrectionsApply);
      verify(() => repo.decideCorrection(2, apply: true)).called(1);

      await press(tester, 'correctionReject_2');
      await answer(tester, bn.membershipGovernanceReject);
      verify(() => repo.decideCorrection(2, apply: false)).called(1);
      expect(find.byKey(const Key('correctionApply_3')), findsNothing);
    });
  });

  group('arrears', () {
    testWidgets('totals and each member, in taka with Bangla digits', (tester) async {
      await open(tester, tab: 'arrears');
      expect(find.text('৳ ২,৪০০'), findsOneWidget);
      expect(find.text('৳ ১,৮০০'), findsOneWidget);
      // Total due, and what the member who owes it has paid and still owes.
      expect(find.text('৳ ৬০০'), findsNWidgets(3));
      expect(find.text('১২'), findsNWidgets(2));
      expect(find.text('৳ ০'), findsOneWidget);
    });

    testWidgets('a long list is shown page by page', (tester) async {
      when(repo.arrears).thenAnswer(
          (_) async => [for (var i = 1; i <= 45; i++) arrearItemFromApi(arrearJson(id: i))]);
      await open(tester, tab: 'arrears');
      expect(find.text('#১'), findsOneWidget);
      expect(find.text('#২১'), findsNothing);
      expect(find.text(bn.adminMembersListPaginationRange('১', '২০', '৪৫')), findsOneWidget);

      await tester.ensureVisible(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text('#২১'), findsOneWidget);
      expect(find.text('#১'), findsNothing);
    });
  });
}
