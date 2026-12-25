import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/data/membership_repository.dart';
import 'package:kaundia_app/features/governance/domain/membership_entities.dart';
import 'package:kaundia_app/features/governance/pages/membership_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:kaundia_app/shared/utils/file_utils.dart';
import 'package:kaundia_app/shared/widgets/phone_field.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';
import 'membership_fixtures.dart';

class _MockRepo extends Mock implements MembershipRepository {}

const _error = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback secret');
const _conflict = ApiException(type: ApiExceptionType.business, statusCode: 409);
final _nid = AttachedFile(path: '/x/nid.pdf', fileName: 'nid.pdf', mimeType: 'application/pdf');

void main() {
  final bn = AppLocalizationsBn();
  late _MockRepo repo;

  setUpAll(() {
    registerFallbackValue(const MembershipDocuments());
    registerFallbackValue(const AppealTarget.action(1));
    registerFallbackValue(const MembershipApplicationInput(
        fullName: '', fatherName: '', motherName: '', mobile: '', email: '', ownershipType: '', addressHouse: '', consent: true));
  });
  setUp(() {
    repo = _MockRepo();
    when(repo.applications).thenAnswer((_) async => [membershipApplicationFromApi(applicationJson())]);
    when(repo.appeals).thenAnswer((_) async => [membershipAppealFromApi(appealJson())]);
    when(repo.waivers).thenAnswer((_) async => [feeWaiverFromApi(waiverJson())]);
    when(repo.actions).thenAnswer((_) async =>
        [membershipActionFromApi(actionJson()), membershipActionFromApi(actionJson(id: 6, status: 'decided'))]);
    when(() => repo.submitApplication(any())).thenAnswer((_) async => 8);
    when(() => repo.uploadDocuments(any(), any())).thenAnswer((_) async {});
  });

  Future<void> open(WidgetTester tester, {String? tab}) async {
    await pumpBn(tester, MembershipPage(repository: repo, pickFile: () async => _nid));
    if (tab == null) return;
    await tester.tap(find.byKey(Key('membershipTab_$tab')));
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> fillApplication(WidgetTester tester) async {
    for (final e in {
      'applyFullName': 'রহিম',
      'applyFatherName': 'করিম',
      'applyMotherName': 'আমেনা',
      'applyEmail': 'rahim@example.com',
    }.entries) {
      await tester.enterText(find.byKey(Key(e.key)), e.value);
    }
    tester.widget<PhoneField>(find.byType(PhoneField)).onChanged('+8801712345678');
    await tester.pump();
  }

  group('applications', () {
    testWidgets('lists my applications with status, history and the rejection reason', (tester) async {
      await open(tester);
      expect(find.text('MA-2026-0004'), findsOneWidget);
      expect(find.text(bn.membershipGovStatusesRejected), findsWidgets);
      expect(find.textContaining('দলিল অস্পষ্ট'), findsOneWidget);
      expect(find.textContaining('${bn.membershipGovEventsSubmitted} — '), findsOneWidget);
      expect(find.textContaining('দলিল দিন'), findsOneWidget);
    });

    testWidgets('consent and the required fields are needed before anything is sent', (tester) async {
      await open(tester);
      await press(tester, 'applySubmit');
      verifyNever(() => repo.submitApplication(any()));
      await press(tester, 'applyConsent');
      await press(tester, 'applySubmit');
      expect(find.text(bn.govFieldRequired), findsWidgets);
      verifyNever(() => repo.submitApplication(any()));
    });

    testWidgets('sends the application with its papers and clears the form', (tester) async {
      await open(tester);
      await fillApplication(tester);
      await press(tester, 'applyPickNid');
      expect(find.text('nid.pdf'), findsOneWidget);
      await press(tester, 'applyConsent');
      await press(tester, 'applySubmit');

      final input = verify(() => repo.submitApplication(captureAny())).captured.single as MembershipApplicationInput;
      expect(input.fullName, 'রহিম');
      expect(input.mobile, '+8801712345678');
      final docs = verify(() => repo.uploadDocuments(8, captureAny())).captured.single as MembershipDocuments;
      expect(docs.nid, _nid);
      expect(find.text(bn.membershipGovApplySuccess), findsOneWidget);
      expect(find.text('রহিম'), findsNothing);
    });

    testWidgets('a failed application keeps what was typed and hides server text', (tester) async {
      when(() => repo.submitApplication(any())).thenThrow(_error);
      await open(tester);
      await fillApplication(tester);
      await press(tester, 'applyConsent');
      await press(tester, 'applySubmit');
      expect(find.text('রহিম'), findsOneWidget);
      expect(find.text(bn.apiErrorServer), findsOneWidget);
      expect(find.textContaining('Traceback'), findsNothing);
    });

    testWidgets('papers that did not arrive can be sent again', (tester) async {
      when(() => repo.uploadDocuments(any(), any())).thenThrow(_error);
      await open(tester);
      await fillApplication(tester);
      await press(tester, 'applyPickNid');
      await press(tester, 'applyConsent');
      await press(tester, 'applySubmit');
      expect(find.text(bn.membershipGovApplyDocumentsNotSent), findsOneWidget);

      when(() => repo.uploadDocuments(any(), any())).thenAnswer((_) async {});
      await press(tester, 'applyResendDocuments');
      expect(find.text(bn.membershipGovApplyDocumentsNotSent), findsNothing);
      verify(() => repo.submitApplication(any())).called(1);
    });

    testWidgets('a file over the limit is refused with a message', (tester) async {
      await pumpBn(tester, MembershipPage(repository: repo, pickFile: () async => throw const FileTooLargeError()));
      await press(tester, 'applyPickNid');
      expect(find.text(bn.apiErrorFileTooLarge), findsOneWidget);
    });
  });

  group('appeals', () {
    testWidgets('a rejected application leads to a prepared appeal', (tester) async {
      when(() => repo.fileAppeal(any(), any())).thenAnswer((_) async {});
      await open(tester);
      await press(tester, 'appealApplication_4');
      await tester.enterText(find.byKey(const Key('appealGrounds')), 'দলিল ঠিক');
      await press(tester, 'appealSubmit');
      verify(() => repo.fileAppeal(const AppealTarget.application(4), 'দলিল ঠিক')).called(1);
      expect(find.text('দলিল ঠিক'), findsNothing);
    });

    testWidgets('a closed window says so and keeps the grounds', (tester) async {
      when(() => repo.fileAppeal(any(), any())).thenThrow(_conflict);
      await open(tester);
      await press(tester, 'appealApplication_4');
      await tester.enterText(find.byKey(const Key('appealGrounds')), 'দলিল ঠিক');
      await press(tester, 'appealSubmit');
      expect(find.text(bn.membershipGovAppealsWindowClosed), findsOneWidget);
      expect(find.text('দলিল ঠিক'), findsOneWidget);
    });
  });

  testWidgets('a waiver request needs a reason and sends the months', (tester) async {
    when(() => repo.applyWaiver(type: any(named: 'type'), reason: any(named: 'reason'), months: any(named: 'months')))
        .thenAnswer((_) async {});
    await open(tester, tab: 'waivers');
    expect(find.text('অসুস্থ'), findsOneWidget);
    await press(tester, 'waiverSubmit');
    expect(find.text(bn.membershipGovWaiversReasonRequired), findsOneWidget);
    await tester.enterText(find.byKey(const Key('waiverReason')), 'চাকরি নেই');
    await tester.enterText(find.byKey(const Key('waiverMonths')), '৩');
    await press(tester, 'waiverSubmit');
    verify(() => repo.applyWaiver(type: 'waiver', reason: 'চাকরি নেই', months: 3)).called(1);
  });

  group('notices', () {
    testWidgets('only an open notice takes a response; a closed one keeps the text', (tester) async {
      when(() => repo.respond(any(), any())).thenThrow(_conflict);
      await open(tester, tab: 'notices');
      expect(find.byKey(const Key('noticeResponse_6')), findsNothing);
      await tester.enterText(find.byKey(const Key('noticeResponse_5')), 'টাকা দিয়েছি');
      await press(tester, 'noticeSend_5');
      verify(() => repo.respond(5, 'টাকা দিয়েছি')).called(1);
      expect(find.text(bn.membershipGovNoticesResponseClosed), findsOneWidget);
      expect(find.text('টাকা দিয়েছি'), findsOneWidget);
    });

    testWidgets('notices that failed to load never look like "no notices"', (tester) async {
      when(repo.actions).thenThrow(_error);
      await open(tester, tab: 'notices');
      expect(find.text(bn.membershipGovEmptyNotices), findsNothing);
      expect(find.text(bn.commonRetry), findsOneWidget);
    });
  });

  testWidgets('fits a 320 wide phone with 200% text on every tab', (tester) async {
    useTallViewport(tester, width: 320, height: 9000);
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(size: Size(320, 9000), textScaler: TextScaler.linear(2)),
      child: Builder(
        builder: (context) => appWith(Builder(
          builder: (inner) => MediaQuery(
            data: MediaQuery.of(inner).copyWith(textScaler: const TextScaler.linear(2)),
            child: MembershipPage(repository: repo, pickFile: () async => null),
          ),
        )),
      ),
    ));
    await tester.pumpAndSettle();
    for (final tab in ['appeals', 'waivers', 'notices', 'applications']) {
      await press(tester, 'membershipTab_$tab');
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
