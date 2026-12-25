import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/console_repository.dart';
import 'package:kaundia_app/features/management/domain/console_entities.dart';
import 'package:kaundia_app/features/management/pages/membership_applications_view.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import '../membership/membership_fixtures.dart';

class _MockRepo extends Mock implements MembershipApplicationRepository {}

const _server = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback secret');

/// The history exactly as the server builds it: the application's own rows plus
/// one audit row per step.
const _history = [
  {'event': 'submitted', 'at': '2026-10-01T10:00:00', 'actor': 'রহিম', 'note': null},
  {'event': 'membership_application.submitted', 'at': '2026-10-01T10:00:00', 'actor': null, 'note': null},
  {'event': 'membership_application.documents_uploaded', 'at': '2026-10-01T10:05:00', 'actor': null, 'note': null},
  {'event': 'membership_application.start_review', 'at': '2026-10-02T10:00:00', 'actor': 'এডমিন', 'note': null},
  {'event': 'membership_application.somethingNew', 'at': '2026-10-02T11:00:00', 'actor': null, 'note': null},
  {'event': 'membership_application.rejected', 'at': '2026-10-03T10:00:00', 'actor': 'এডমিন', 'note': null},
  {'event': 'reviewed_rejected', 'at': '2026-10-03T10:00:00', 'actor': 'এডমিন', 'note': 'দলিল দিন'},
];

MembershipApplication _app(int id, String status, {Map<String, Object?> more = const {}}) =>
    MembershipApplication.fromJson({...applicationJson(id: id, status: status), ...more});

void main() {
  final bn = AppLocalizationsBn();
  late _MockRepo repo;
  late List<(List<int>, String)> opened;

  void answer(List<MembershipApplication> rows) => when(
      () => repo.list(status: any(named: 'status'), search: any(named: 'search'))).thenAnswer((_) async => rows);

  setUp(() {
    repo = _MockRepo();
    opened = [];
    answer([_app(1, 'received'), _app(2, 'under_review')]);
    when(() => repo.startReview(any())).thenAnswer((_) async {});
    when(() => repo.approve(any())).thenAnswer((_) async {});
    when(() => repo.reject(any(), any())).thenAnswer((_) async {});
    when(() => repo.letter(any())).thenAnswer((_) async => [1, 2, 3]);
  });

  Widget view({bool console = false}) => MembershipApplicationsView(
        repository: repo,
        searchEnabled: console,
        reasonSuggestions: () async => ['ছবি স্পষ্ট নয়'],
        openFile: (bytes, name) async => opened.add((bytes, name)),
      );

  Future<void> press(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Finder inDialog(Finder matching) => find.descendant(of: find.byType(Dialog), matching: matching);
  Future<void> pressInDialog(WidgetTester tester, String label) async {
    await tester.tap(inDialog(find.text(label)).last);
    await tester.pumpAndSettle();
  }

  group('what the reviewer sees', () {
    testWidgets('details show the applicant, the papers and the history in plain words', (tester) async {
      answer([
        _app(4, 'rejected', more: {
          'ownership_type': 'co_owner',
          'has_nid_document': true,
          'has_ownership_document': false,
          'timeline': _history,
        }),
      ]);
      await pumpBn(tester, view());
      expect(find.text('করিম'), findsNothing);

      await press(tester, 'maDetails_4');

      for (final text in ['করিম', 'আমেনা', 'rahim@example.com', '১২, সাভার', bn.membershipGovOwnershipCoOwner]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text(bn.membershipReviewDocumentProvided), findsOneWidget);
      expect(find.text(bn.adminSubmissionDetailNotProvided), findsOneWidget);
      expect(find.textContaining('co_owner'), findsNothing);
      expect(find.textContaining('membership_application'), findsNothing);
      expect(find.textContaining('somethingNew'), findsNothing);
      expect(find.textContaining(bn.govComplaintEventOther), findsOneWidget);
      // Each step once, although the server lists it twice.
      expect(find.textContaining('${bn.membershipGovEventsSubmitted} — '), findsOneWidget);
      expect(find.textContaining('${bn.membershipGovEventsReviewedRejected} — '), findsOneWidget);
      expect(find.textContaining('৩ অক্টোবর ২০২৬ (এডমিন)'), findsOneWidget);
    });

    testWidgets('status and deadline are badges with words; late work is marked', (tester) async {
      answer([
        _app(1, 'received', more: {'sla': {'state': 'overdue', 'days_remaining': -3}}),
        _app(2, 'approved', more: {'sla': {'state': 'met', 'days_remaining': 0}}),
      ]);
      await pumpBn(tester, view());

      expect(find.text(bn.membershipGovStatusesReceived), findsOneWidget);
      expect(find.text('${bn.govSla_overdue} (-৩)'), findsOneWidget);
      expect(find.text('${bn.govSla_met} (০)'), findsOneWidget);
      expect(find.byKey(const Key('maOverdue_1')), findsOneWidget);
      expect(find.byKey(const Key('maOverdue_2')), findsNothing);
    });

    testWidgets('an unknown status is neither shown raw nor called rejected', (tester) async {
      answer([_app(1, 'archived')]);
      await pumpBn(tester, view());

      expect(find.textContaining('archived'), findsNothing);
      // The filter chip above the list has the same word.
      expect(
          find.descendant(
              of: find.byKey(const Key('maCard_1')), matching: find.text(bn.membershipGovStatusesRejected)),
          findsNothing);
      expect(find.byKey(const Key('maReject_1')), findsNothing);
    });

    testWidgets('fits a 320dp phone with double-size text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      useTallViewport(tester, width: 320, height: 4000);
      answer([
        _app(2, 'under_review', more: {'timeline': _history, 'full_name': 'মোহাম্মদ আব্দুর রহিম চৌধুরী সাহেব'}),
      ]);
      await tester.pumpWidget(appWith(view(console: true)));
      await tester.pumpAndSettle();
      await press(tester, 'maDetails_2');
      await press(tester, 'maReject_2');

      expect(tester.takeException(), isNull);
    });
  });

  group('approve', () {
    testWidgets('asks first; "no" sends nothing, "yes" approves once', (tester) async {
      await pumpBn(tester, view());
      await press(tester, 'maApprove_2');
      expect(find.text(bn.membershipReviewApproveConfirmTitle), findsOneWidget);
      expect(inDialog(find.textContaining('রহিম')), findsOneWidget);
      await pressInDialog(tester, bn.commonCancel);
      verifyNever(() => repo.approve(any()));

      await press(tester, 'maApprove_2');
      await pressInDialog(tester, bn.membershipReviewApprove);
      verify(() => repo.approve(2)).called(1);
    });

    testWidgets('every decision button waits while one is being saved', (tester) async {
      final saving = Completer<void>();
      when(() => repo.approve(any())).thenAnswer((_) => saving.future);
      await pumpBn(tester, view());
      await press(tester, 'maApprove_2');
      await tester.tap(inDialog(find.text(bn.membershipReviewApprove)).last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      for (final key in ['maApprove_2', 'maReject_2', 'maStart_1', 'maReject_1']) {
        final button = tester.widget<ButtonStyleButton>(find.descendant(
            of: find.byKey(Key(key)), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)));
        expect(button.onPressed, isNull, reason: key);
      }
      saving.complete();
      await tester.pumpAndSettle();
      verify(() => repo.approve(2)).called(1);
    });

    testWidgets('a failure is told in plain Bangla', (tester) async {
      when(() => repo.approve(any())).thenThrow(_server);
      await pumpBn(tester, view());
      await press(tester, 'maApprove_2');
      await pressInDialog(tester, bn.membershipReviewApprove);

      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.textContaining('Traceback'), findsNothing);
    });
  });

  group('reject', () {
    testWidgets('needs a reason, then sends it trimmed and closes', (tester) async {
      await pumpBn(tester, view());
      await press(tester, 'maReject_1');
      await pressInDialog(tester, bn.membershipReviewConfirmReject);
      expect(find.text(bn.govFieldRequired), findsOneWidget);
      verifyNever(() => repo.reject(any(), any()));

      await tester.enterText(inDialog(find.byType(TextField)), '  দলিল অস্পষ্ট  ');
      await pressInDialog(tester, bn.membershipReviewConfirmReject);
      verify(() => repo.reject(1, 'দলিল অস্পষ্ট')).called(1);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('a failure keeps the dialog and the typed reason', (tester) async {
      when(() => repo.reject(any(), any())).thenThrow(_server);
      await pumpBn(tester, view());
      await press(tester, 'maReject_1');
      await tester.enterText(inDialog(find.byType(TextField)), 'দলিল অস্পষ্ট');
      await pressInDialog(tester, bn.membershipReviewConfirmReject);

      expect(inDialog(find.text('দলিল অস্পষ্ট')), findsOneWidget);
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.textContaining('Traceback'), findsNothing);
    });

    testWidgets('cannot be sent twice or closed while it is being sent', (tester) async {
      final sending = Completer<void>();
      when(() => repo.reject(any(), any())).thenAnswer((_) => sending.future);
      await pumpBn(tester, view());
      await press(tester, 'maReject_1');
      await tester.enterText(inDialog(find.byType(TextField)), 'দলিল অস্পষ্ট');
      await tester.tap(inDialog(find.text(bn.membershipReviewConfirmReject)));
      await tester.pump();
      await tester.tap(inDialog(find.text(bn.membershipReviewConfirmReject)), warnIfMissed: false);
      await tester.tapAt(const Offset(4, 4));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(Dialog), findsOneWidget);
      sending.complete();
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      verify(() => repo.reject(1, any())).called(1);
    });

    testWidgets('ready-made reasons appear only with the admin console', (tester) async {
      await pumpBn(tester, view());
      await press(tester, 'maReject_1');
      expect(find.text('ছবি স্পষ্ট নয়'), findsNothing);
      await pressInDialog(tester, bn.commonCancel);

      await pumpBn(tester, KeyedSubtree(key: UniqueKey(), child: view(console: true)));
      await press(tester, 'maReject_1');
      await tester.tap(find.text('ছবি স্পষ্ট নয়'));
      await pressInDialog(tester, bn.membershipReviewConfirmReject);
      verify(() => repo.reject(1, 'ছবি স্পষ্ট নয়')).called(1);
    });
  });

  group('letter', () {
    testWidgets('opens as a PDF named after the application', (tester) async {
      await pumpBn(tester, view());
      await press(tester, 'maDetails_1');
      await press(tester, 'maLetter_1');

      verify(() => repo.letter(1)).called(1);
      expect(opened.single.$1, [1, 2, 3]);
      expect(opened.single.$2, 'MA-2026-0001.pdf');
    });

    testWidgets('a failed download opens nothing and says why', (tester) async {
      when(() => repo.letter(any())).thenThrow(_server);
      await pumpBn(tester, view());
      await press(tester, 'maDetails_1');
      await press(tester, 'maLetter_1');

      expect(opened, isEmpty);
      expect(find.text(bn.apiErrorServer), findsOneWidget);
    });
  });
}
