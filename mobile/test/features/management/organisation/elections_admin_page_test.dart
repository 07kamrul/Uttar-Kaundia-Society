import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/elections_admin_repository.dart';
import 'package:kaundia_app/features/management/pages/elections_admin_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/narrow.dart';
import '../../../support/pump_app.dart';
import 'election_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

const _server = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback secret');

void main() {
  final bn = AppLocalizationsBn();
  late _MockApi api;
  final opened = <String>[];

  void detail(String status, {List<String> nominations = const ['pending', 'approved'], int voters = 0}) =>
      when(() => api.getUri('/elections/3/admin')).thenAnswer(
          (_) async => electionAdminJson(status: status, nominations: nominations, eligibleVoters: voters));

  setUp(() {
    opened.clear();
    api = _MockApi();
    when(() => api.getUri('/elections')).thenAnswer((_) async => {
          'items': [electionJson(), electionJson(id: 2, status: 'cancelled')],
        });
    detail('draft');
    when(() => api.post(any(), any())).thenAnswer((_) async => electionJson());
    when(() => api.downloadBytes(any())).thenAnswer((_) async => [1]);
  });

  Widget page() => ElectionsAdminPage(
      repository: ElectionsAdminRepository(apiClient: api), openFile: (_, name) async => opened.add(name));

  Future<void> press(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await pumpBn(tester, page());
    await press(tester, 'electionManage_3');
  }

  Future<void> answer(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(label)).last);
    await tester.pumpAndSettle();
  }

  bool isEnabled(WidgetTester tester, String key) =>
      tester
          .widget<ButtonStyleButton>(find.descendant(
              of: find.byKey(Key(key)), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)))
          .onPressed !=
      null;

  group('list', () {
    testWidgets('shows every election with status and dates', (tester) async {
      await pumpBn(tester, page());
      expect(find.text('কমিটি নির্বাচন 3'), findsOneWidget);
      expect(find.text(bn.electionsStatusesDraft), findsOneWidget);
      expect(find.text(bn.electionsStatusesCancelled), findsOneWidget);
      expect(find.textContaining('১ অক্টোবর ২০২৬'), findsNWidgets(2));
      expect(find.text(bn.electionsAdminListSub('২')), findsOneWidget);
    });

    testWidgets('none yet, and a list that cannot be read', (tester) async {
      when(() => api.getUri('/elections')).thenThrow(_server);
      await pumpBn(tester, page());
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.text(bn.electionsAdminEmpty), findsNothing);
      when(() => api.getUri('/elections')).thenAnswer((_) async => {'items': <Object>[]});
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(find.text(bn.electionsAdminEmpty), findsOneWidget);
    });
  });

  group('create', () {
    Future<void> pick(WidgetTester tester, String key, {bool nextMonth = false}) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      if (nextMonth) {
        await tester.tap(find.byIcon(Icons.chevron_right).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('১৫').evaluate().isEmpty ? find.text('15') : find.text('১৫'));
        await tester.pumpAndSettle();
      }
      final ok = MaterialLocalizations.of(tester.element(find.byType(DatePickerDialog))).okButtonLabel;
      await tester.tap(find.text(ok));
      await tester.pumpAndSettle();
    }

    testWidgets('needs a title and four dates in order; a failure keeps them', (tester) async {
      await pumpBn(tester, page());
      await press(tester, 'electionNew');
      await press(tester, 'electionCreate');
      expect(find.text(bn.govFieldRequired), findsWidgets);
      verifyNever(() => api.post(any(), any()));

      await tester.enterText(find.byKey(const Key('electionTitle')), ' নতুন কমিটি ');
      await pick(tester, 'electionNominationStart', nextMonth: true);
      for (final key in ['NominationEnd', 'VotingStart', 'VotingEnd']) {
        await pick(tester, 'election$key');
      }
      await press(tester, 'electionCreate');
      verifyNever(() => api.post(any(), any()));
      expect(find.byKey(const Key('electionOrderError')), findsOneWidget);

      await pick(tester, 'electionNominationEnd', nextMonth: true);
      await pick(tester, 'electionVotingStart', nextMonth: true);
      await pick(tester, 'electionVotingEnd', nextMonth: true);
      when(() => api.post('/elections', any())).thenThrow(_server);
      await press(tester, 'electionCreate');
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.widgetWithText(TextFormField, ' নতুন কমিটি '), findsOneWidget);

      when(() => api.post('/elections', any())).thenAnswer((_) async => electionJson());
      await press(tester, 'electionCreate');
      final body = verify(() => api.post('/elections', captureAny())).captured.last as Map<String, dynamic>;
      expect(body['title'], 'নতুন কমিটি');
      expect(body['voting_end'], matches(RegExp(r'^\d{4}-\d\d-15$')));
      expect(find.text(bn.electionsAdminCreated), findsOneWidget);
      // Like the web, the new election opens at once.
      expect(find.byKey(const Key('electionStep_openNominations')), findsOneWidget);
    });
  });

  group('one election', () {
    testWidgets('each step asks first and then sends', (tester) async {
      for (final (status, step, warning, path) in [
        ('draft', 'openNominations', bn.electionsAdminStepWarning, 'open-nominations'),
        ('nominations_open', 'closeNominations', bn.electionsAdminFreezeWarning, 'close-nominations'),
        ('nominations_closed', 'openVoting', bn.electionsAdminStepWarning, 'open-voting'),
        ('voting', 'tabulate', bn.electionsAdminTabulateWarning, 'tabulate'),
        ('tabulated', 'confirm', bn.electionsAdminConfirmWarning, 'confirm'),
      ]) {
        detail(status);
        await open(tester);
        await press(tester, 'electionStep_$step');
        expect(find.text(warning), findsOneWidget, reason: status);
        await answer(tester, bn.commonCancel);
        verifyNever(() => api.post(any(), any()));
        await press(tester, 'electionStep_$step');
        final confirm = find.descendant(of: find.byType(Dialog), matching: find.byType(FilledButton));
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        verify(() => api.post('/elections/3/$path', {})).called(1);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('cancelling asks first', (tester) async {
      await open(tester);
      await press(tester, 'electionStep_cancel');
      expect(find.text(bn.electionsAdminCancelWarning), findsOneWidget);
      await answer(tester, bn.electionsAdminCancel);
      verify(() => api.post('/elections/3/cancel', {})).called(1);
    });

    testWidgets('a finished election offers no step', (tester) async {
      detail('cancelled');
      await open(tester);
      expect(find.text(bn.electionsAdminCancelledNote), findsOneWidget);
      expect(find.byKey(const Key('electionStep_cancel')), findsNothing);
      expect(find.byKey(const Key('electionResultSheet')), findsNothing);
    });

    testWidgets('voting cannot start without an approved candidate', (tester) async {
      detail('nominations_closed', nominations: ['rejected']);
      await open(tester);
      expect(isEnabled(tester, 'electionStep_openVoting'), isFalse);
      expect(find.text(bn.electionsAdminOpenVotingHint), findsOneWidget);
    });

    testWidgets('the frozen voter list is counted, an open one is not', (tester) async {
      detail('nominations_open');
      await open(tester);
      expect(find.text(bn.electionsAdminEligibleVoters('০')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      detail('voting', voters: 120);
      await open(tester);
      expect(find.text(bn.electionsAdminEligibleVoters('১২০')), findsOneWidget);
    });

    testWidgets('confirmed: date, result sheet and no more steps', (tester) async {
      detail('confirmed', voters: 9);
      await open(tester);
      expect(find.textContaining('১৩ অক্টোবর ২০২৬'), findsOneWidget);
      await press(tester, 'electionResultSheet');
      expect(opened, ['election-result-3.pdf']);
      expect(find.byKey(const Key('electionStep_cancel')), findsNothing);
    });

    testWidgets('a refused step is told in plain words and the page is read again', (tester) async {
      when(() => api.post(any(), any()))
          .thenThrow(const ApiException(type: ApiExceptionType.server, statusCode: 409, message: 'raw text'));
      await open(tester);
      clearInteractions(api);
      await press(tester, 'electionStep_openNominations');
      await answer(tester, bn.electionsAdminOpenNominations);
      expect(find.text(bn.apiErrorConflict), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);
      verify(() => api.getUri('/elections/3/admin')).called(1);
    });

    testWidgets('nominations are decided only while they are open', (tester) async {
      await open(tester);
      expect(find.text('সেবা করতে চাই'), findsOneWidget);
      expect(find.byKey(const Key('nominationApprove_5')), findsNothing);
      await tester.pumpWidget(const SizedBox());

      detail('nominations_open');
      await open(tester);
      expect(find.text('#৪২'), findsWidgets);
      // Already approved: only the opposite is left.
      expect(find.byKey(const Key('nominationApprove_6')), findsNothing);
      expect(find.byKey(const Key('nominationReject_6')), findsOneWidget);
      await press(tester, 'nominationApprove_5');
      verify(() => api.post('/elections/nominations/5/decide', {'approved': true})).called(1);
      await press(tester, 'nominationReject_5');
      verify(() => api.post('/elections/nominations/5/decide', {'approved': false})).called(1);
    });

    testWidgets('votes per post show who leads', (tester) async {
      detail('tabulated');
      await open(tester);
      expect(find.text(bn.electionsAdminLeading), findsOneWidget);
      expect(find.text(bn.govElectionsVotes('৭')), findsOneWidget);
      expect(find.text(bn.electionsPostsPresident), findsWidgets);
    });

    testWidgets('a complaint is decided with a text; a failure keeps it', (tester) async {
      await open(tester);
      expect(find.byKey(const Key('electionComplaintResolve_6')), findsNothing);
      expect(find.text('নাম যোগ হয়েছে'), findsOneWidget);
      await press(tester, 'electionComplaintReject_5');
      expect(find.text(bn.electionsAdminDecisionWarning), findsOneWidget);
      when(() => api.post(any(), any())).thenThrow(_server);
      await tester.enterText(find.byType(TextField).last, 'প্রমাণ নেই');
      await answer(tester, bn.electionsAdminReject);
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.text('প্রমাণ নেই'), findsOneWidget);
      when(() => api.post(any(), any())).thenAnswer((_) async => {});
      await answer(tester, bn.electionsAdminReject);
      verify(() => api.post('/elections/complaints/5/decide', {'status': 'rejected', 'resolution': 'প্রমাণ নেই'}))
          .called(2);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('back, also with the phone button, returns to the list', (tester) async {
      await open(tester);
      await press(tester, 'electionBack');
      expect(find.byKey(const Key('electionManage_3')), findsOneWidget);

      await press(tester, 'electionManage_3');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('electionManage_3')), findsOneWidget);
    });

    testWidgets('a detail that cannot be read still leads back', (tester) async {
      when(() => api.getUri('/elections/3/admin')).thenThrow(_server);
      await open(tester);
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      await press(tester, 'electionBack');
      expect(find.byKey(const Key('electionManage_3')), findsOneWidget);
    });
  });

  testWidgets('list, form and detail fit a 320dp phone with double-size text', (tester) async {
    detail('nominations_open');
    await pumpNarrow(tester, page(), height: 14000);
    await press(tester, 'electionNew');
    expect(tester.takeException(), isNull);
    await press(tester, 'electionManage_3');
    expect(find.byKey(const Key('nominationApprove_5')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
