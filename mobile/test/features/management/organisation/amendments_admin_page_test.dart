import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/amendments_admin_repository.dart';
import 'package:kaundia_app/features/management/pages/amendments_admin_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/narrow.dart';
import '../../../support/pump_app.dart';
import 'amendment_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

const _root = '/admin/amendments/proposals';
const _server = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback secret');
const _conflict = ApiException(type: ApiExceptionType.server, statusCode: 409, message: 'raw text');

void main() {
  final bn = AppLocalizationsBn();
  late _MockApi api;
  final opened = <String>[];

  void proposals(List<Map<String, dynamic>> rows) => when(() => api.getUri(_root)).thenAnswer((_) async => rows);

  setUp(() {
    opened.clear();
    api = _MockApi();
    proposals([proposalJson()]);
    when(() => api.getUri('/amendments/versions')).thenAnswer((_) async => [versionJson()]);
    when(() => api.getUri('/resolution-book/meetings', query: any(named: 'query')))
        .thenAnswer((_) async => meetingsJson());
    when(() => api.post(any(), any())).thenAnswer((_) async => proposalJson());
    when(() => api.downloadBytes(any())).thenAnswer((_) async => [1]);
  });

  Widget page() => AmendmentsAdminPage(
      repository: AmendmentsAdminRepository(apiClient: api), openFile: (_, name) async => opened.add(name));

  Finder k(String key) => find.byKey(Key(key));
  Future<void> press(WidgetTester tester, String key) async {
    await tester.ensureVisible(k(key));
    await tester.tap(k(key));
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(label)).last);
    await tester.pumpAndSettle();
  }

  Future<void> votes(WidgetTester tester, String yes, String no, String abstain) async {
    await tester.enterText(k('votesFor'), yes);
    await tester.enterText(k('votesAgainst'), no);
    await tester.enterText(k('votesAbstain'), abstain);
    await press(tester, 'votesSubmit');
  }

  group('proposals', () {
    testWidgets('show who, why, the full text and the majority', (tester) async {
      await pumpBn(tester, page());
      expect(find.text(bn.amendmentsDissolutionNotice), findsOneWidget);
      expect(find.text(bn.amendmentsProposedBy('রহিম')), findsOneWidget);
      expect(find.text('কারণ 1'), findsOneWidget);
      expect(find.text(bn.amendmentsMajoritySimple), findsOneWidget);
      expect(find.text('নতুন পাঠ 1'), findsNothing);
      await press(tester, 'amendmentText_1');
      expect(find.text('নতুন পাঠ 1'), findsOneWidget);
    });

    testWidgets('can be filtered by status', (tester) async {
      proposals([proposalJson(), proposalJson(id: 2, status: 'rejected')]);
      await pumpBn(tester, page());
      expect(find.text('সংশোধনী 2'), findsOneWidget);
      // Proposed by an admin.
      expect(find.text(bn.amendmentsProposedBy(bn.navAdmin)), findsOneWidget);
      expect(find.text('যথেষ্ট নয়'), findsOneWidget);
      await press(tester, 'amendmentFilter_submitted');
      expect(find.text('সংশোধনী 2'), findsNothing);
      await press(tester, 'amendmentFilter_withdrawn');
      expect(find.text(bn.amendmentsNoProposals), findsOneWidget);
    });

    testWidgets('that cannot be read offer a retry', (tester) async {
      when(() => api.getUri(_root)).thenThrow(_server);
      await pumpBn(tester, page());
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      proposals([]);
      await tester.tap(find.text(bn.commonRetry));
      await tester.pumpAndSettle();
      expect(find.text(bn.amendmentsNoProposals), findsOneWidget);
    });

    testWidgets('an adopted one shows votes and version and gives the certificate, nothing more', (tester) async {
      proposals([proposalJson(status: 'adopted', meetingId: 7, isDecided: true)]);
      await pumpBn(tester, page());
      expect(find.text('ভোট — পক্ষে ১২, বিপক্ষে ৩, সংযত ১'), findsOneWidget);
      expect(find.text(bn.govAmendAdoptedAs('২')), findsOneWidget);
      expect(find.text(bn.amendmentsMeetingRef('M-2026-07')), findsOneWidget);
      for (final key in ['Schedule', 'Votes', 'Reject']) {
        expect(k('amendment${key}_1'), findsNothing);
      }
      await press(tester, 'amendmentCertificate_1');
      expect(opened, ['AMD-2026-01-certificate.pdf']);
    });
  });

  group('meeting', () {
    testWidgets('only one with a published notice can be chosen', (tester) async {
      await pumpBn(tester, page());
      // Votes come from a meeting.
      expect(k('amendmentVotes_1'), findsNothing);
      await press(tester, 'amendmentSchedule_1');
      verifyNever(() => api.post(any(), any()));

      await press(tester, 'amendmentMeeting_1');
      await tester.tap(find.textContaining(bn.amendmentsMeetingNotNoticed).last);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('M-2026-07').last);
      await tester.pumpAndSettle();
      await press(tester, 'amendmentSchedule_1');
      verify(() => api.post('$_root/1/attach-meeting', {'meeting_id': 7})).called(1);
    });

    testWidgets('a refusal is told on the card and keeps the choice', (tester) async {
      when(() => api.post(any(), any())).thenThrow(_server);
      await pumpBn(tester, page());
      await press(tester, 'amendmentMeeting_1');
      await tester.tap(find.textContaining('M-2026-07').last);
      await tester.pumpAndSettle();
      await press(tester, 'amendmentSchedule_1');
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.textContaining('M-2026-07'), findsOneWidget);
    });

    testWidgets('no list of meetings is said, not hidden', (tester) async {
      when(() => api.getUri('/resolution-book/meetings', query: any(named: 'query'))).thenThrow(_server);
      await pumpBn(tester, page());
      expect(find.text(bn.amendmentsMeetingsUnavailable), findsOneWidget);
      expect(k('amendmentMeeting_1'), findsNothing);
      expect(k('amendmentReject_1'), findsOneWidget);
    });
  });

  group('votes', () {
    setUp(() => proposals([proposalJson(status: 'scheduled', meetingId: 7)]));

    testWidgets('need three numbers and at least one vote; Bangla digits work', (tester) async {
      await pumpBn(tester, page());
      await press(tester, 'amendmentVotes_1');
      expect(find.text(bn.amendmentsSimpleHint), findsOneWidget);
      expect(find.text(bn.amendmentsDecideWarning), findsOneWidget);
      await votes(tester, '5', '', '-1');
      await votes(tester, '0', '0', '0');
      verifyNever(() => api.post(any(), any()));
      await votes(tester, '১২', '৩', '0');
      verify(() => api.post('$_root/1/decide', {'votes_for': 12, 'votes_against': 3, 'votes_abstain': 0})).called(1);
      expect(k('votesSubmit'), findsNothing);
    });

    testWidgets('a missed majority keeps the numbers and says what is needed', (tester) async {
      proposals([proposalJson(status: 'scheduled', meetingId: 7, isDissolution: true)]);
      when(() => api.post(any(), any())).thenThrow(_conflict);
      await pumpBn(tester, page());
      await press(tester, 'amendmentVotes_1');
      expect(find.text(bn.amendmentsFourFifthsHint), findsOneWidget);
      await votes(tester, '5', '4', '0');
      expect(k('votesFailure'), findsOneWidget);
      expect(find.text(bn.amendmentsFourFifthsHint), findsNWidgets(2));
      expect(find.widgetWithText(TextFormField, '4'), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);
    });

    testWidgets('somebody else was faster: that is said instead', (tester) async {
      await pumpBn(tester, page());
      await press(tester, 'amendmentVotes_1');
      proposals([proposalJson(status: 'withdrawn')]);
      when(() => api.post(any(), any())).thenThrow(_conflict);
      await votes(tester, '5', '1', '0');
      expect(find.text(bn.apiErrorConflict), findsOneWidget);
    });

    testWidgets('are sent once, however often the button is pressed', (tester) async {
      final answered = Completer<Object?>();
      when(() => api.post(any(), any())).thenAnswer((_) => answered.future);
      await pumpBn(tester, page());
      await press(tester, 'amendmentVotes_1');
      await tester.enterText(k('votesFor'), '5');
      await tester.enterText(k('votesAgainst'), '1');
      await tester.enterText(k('votesAbstain'), '0');
      await tester.tap(k('votesSubmit'));
      await tester.pump();
      await tester.tap(k('votesSubmit'), warnIfMissed: false);
      await tester.pump();
      answered.complete(proposalJson());
      await tester.pumpAndSettle();
      verify(() => api.post(any(), any())).called(1);
    });
  });

  testWidgets('rejecting warns and needs a reason', (tester) async {
    await pumpBn(tester, page());
    await press(tester, 'amendmentReject_1');
    expect(find.text(bn.amendmentsRejectWarning), findsOneWidget);
    await answer(tester, bn.amendmentsReject);
    verifyNever(() => api.post(any(), any()));
    await tester.enterText(find.byType(TextField).last, ' অসম্পূর্ণ ');
    await answer(tester, bn.amendmentsReject);
    verify(() => api.post('$_root/1/reject', {'reason': 'অসম্পূর্ণ'})).called(1);
  });

  testWidgets('a new proposal needs all three texts and keeps them on failure', (tester) async {
    await pumpBn(tester, page());
    await press(tester, 'amendmentNew');
    await tester.enterText(k('amendTitle'), 'শিরোনাম');
    await tester.enterText(k('amendText'), 'পাঠ');
    await press(tester, 'amendSubmit');
    // The web lets this through; the server refuses it.
    expect(find.text(bn.govFieldRequired), findsOneWidget);
    verifyNever(() => api.post(any(), any()));

    await tester.enterText(k('amendRationale'), 'যুক্তি');
    when(() => api.post(any(), any())).thenThrow(_server);
    await press(tester, 'amendSubmit');
    expect(find.text(bn.apiErrorServer), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'যুক্তি'), findsOneWidget);

    when(() => api.post(any(), any())).thenAnswer((_) async => proposalJson());
    await press(tester, 'amendSubmit');
    verify(() => api.post(_root,
            {'title': 'শিরোনাম', 'rationale': 'যুক্তি', 'proposed_text': 'পাঠ', 'is_dissolution': false}))
        .called(2);
    expect(k('amendTitle'), findsNothing);
    expect(find.text(bn.amendmentsSubmitSuccess), findsOneWidget);
  });

  group('versions', () {
    testWidgets('are listed with their text; no first version can be added', (tester) async {
      await pumpBn(tester, page());
      expect(find.text(bn.govAmendVersionLabel('১')), findsOneWidget);
      expect(k('seedText'), findsNothing);
    });

    testWidgets('the first is added after a question', (tester) async {
      when(() => api.getUri('/amendments/versions')).thenAnswer((_) async => []);
      await pumpBn(tester, page());
      await press(tester, 'seedSubmit');
      verifyNever(() => api.post(any(), any()));
      await tester.enterText(k('seedText'), 'মূল পাঠ');
      await press(tester, 'seedSubmit');
      expect(find.byType(Dialog), findsOneWidget);
      when(() => api.post(any(), any())).thenThrow(_server);
      await answer(tester, bn.amendmentsSeed);
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.text('মূল পাঠ'), findsOneWidget);

      when(() => api.post(any(), any())).thenAnswer((_) async => versionJson());
      when(() => api.getUri('/amendments/versions')).thenAnswer((_) async => [versionJson()]);
      await press(tester, 'seedSubmit');
      await answer(tester, bn.amendmentsSeed);
      verify(() => api.post(
          '/admin/amendments/versions/seed', {'full_text': 'মূল পাঠ', 'changes_summary': null})).called(2);
      expect(k('seedText'), findsNothing);
    });

    testWidgets('that cannot be read do not look like none', (tester) async {
      when(() => api.getUri('/amendments/versions')).thenThrow(_server);
      await pumpBn(tester, page());
      expect(k('seedText'), findsNothing);
      expect(find.text(bn.amendmentsLoadError), findsOneWidget);
    });
  });

  testWidgets('page, form and vote dialog fit a 320dp phone with double-size text', (tester) async {
    proposals([proposalJson(status: 'scheduled', meetingId: 7, isDissolution: true), proposalJson(id: 2)]);
    await pumpNarrow(tester, page(), height: 14000);
    await press(tester, 'amendmentNew');
    await press(tester, 'amendmentVotes_1');
    expect(k('votesSubmit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
