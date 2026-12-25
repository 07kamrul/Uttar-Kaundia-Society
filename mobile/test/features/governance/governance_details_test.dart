import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/di/injector.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/governance/data/governance_repository.dart';
import 'package:kaundia_app/features/governance/domain/governance_entities.dart';
import 'package:kaundia_app/features/governance/pages/amendments_page.dart';
import 'package:kaundia_app/features/governance/pages/complaints_page.dart';
import 'package:kaundia_app/features/governance/pages/elections_page.dart';
import 'package:kaundia_app/features/governance/pages/land_complaint_page.dart';
import 'package:kaundia_app/features/governance/pages/petitions_page.dart';
import 'package:kaundia_app/features/governance/pages/welfare_fund_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:kaundia_app/shared/utils/file_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/flags.dart';
import '../../support/pump_app.dart';

class _MockRepo extends Mock implements GovernanceRepository {}

const _server = ApiException(type: ApiExceptionType.server, statusCode: 500, message: 'Traceback secret');
const _constants = ComplaintConstants(
  antiRetaliationNotice: 'n',
  landEvidenceChecklist: [],
  emergencyContacts: [],
  categories: [ComplaintCategory(key: 'service', label: 'সেবা')],
);

Complaint _complaint({bool land = false}) => Complaint(
      id: 7,
      complaintNo: 'C-2026-007',
      category: 'service',
      subject: 'জমি দখল',
      details: 'বিস্তারিত লেখা',
      isLandProtection: land,
      status: 'submitted',
      slaAck: const SlaInfo(state: 'on_track', daysRemaining: 2),
      slaUpdate: const SlaInfo(state: 'on_track', daysRemaining: 9),
      resolutionNote: null,
      timeline: const [],
    );

WelfareRequest _welfare(String status) => WelfareRequest(
      id: 4,
      requestNo: 'WF-2026-004',
      requestType: 'medical',
      amountRequested: 5000,
      reason: 'চিকিৎসা',
      status: status,
      approvedAmount: null,
      committeeReason: null,
    );

void main() {
  final bn = AppLocalizationsBn();
  late _MockRepo repo;
  late List<String> opened;
  Future<void> open(List<int> bytes, String name) async => opened.add('$name:${bytes.length}');

  setUp(() {
    repo = _MockRepo();
    opened = [];
  });
  tearDown(sl.reset);

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('complaint details', () {
    setUp(() => when(() => repo.complaintConstants()).thenAnswer((_) async => _constants));

    testWidgets('a land-protection complaint offers a copy of its form', (tester) async {
      when(() => repo.myComplaints()).thenAnswer((_) async => [_complaint(land: true)]);
      when(() => repo.landFormPdf(7)).thenAnswer((_) async => [1, 2]);
      await pumpBn(tester, ComplaintsPage(repository: repo, openFile: open));
      expect(find.text(bn.complaintsModuleDownloadFormCopy), findsNothing);

      await tapOn(tester, find.text('জমি দখল'));
      await tapOn(tester, find.text(bn.complaintsModuleDownloadFormCopy));

      expect(opened, ['C-2026-007.pdf:2']);
      expect(find.text('বিস্তারিত লেখা'), findsOneWidget, reason: 'the card stays open');
    });

    testWidgets('any other complaint has no form to download', (tester) async {
      when(() => repo.myComplaints()).thenAnswer((_) async => [_complaint()]);
      await pumpBn(tester, ComplaintsPage(repository: repo, openFile: open));
      await tapOn(tester, find.text('জমি দখল'));
      expect(find.text('বিস্তারিত লেখা'), findsOneWidget);
      expect(find.text(bn.complaintsModuleDownloadFormCopy), findsNothing);
    });

    testWidgets('links to the service standard once it left the menu', (tester) async {
      when(() => repo.myComplaints()).thenAnswer((_) async => []);
      await useFlags({'nav_merged_entries': true});
      await pumpBn(tester, ComplaintsPage(repository: repo));
      expect(find.byKey(const Key('complaintsStandardLink')), findsOneWidget);
    });

    testWidgets('has no such link while the menu still lists it', (tester) async {
      when(() => repo.myComplaints()).thenAnswer((_) async => []);
      await useFlags({});
      await pumpBn(tester, ComplaintsPage(repository: repo));
      expect(find.byKey(const Key('complaintsStandardLink')), findsNothing);
    });
  });

  group('land-protection evidence', () {
    setUp(() => when(() => repo.complaintConstants()).thenAnswer((_) async => _constants));

    testWidgets('shows the name of the picked file', (tester) async {
      await pumpBn(
        tester,
        LandComplaintPage(
          repository: repo,
          onDone: () {},
          pickFile: () async => AttachedFile(path: '/tmp/a.pdf', fileName: 'দলিল.pdf', mimeType: 'application/pdf'),
        ),
      );
      await tapOn(tester, find.byKey(const Key('landPickFile')));
      expect(find.text('দলিল.pdf'), findsOneWidget);
    });

    testWidgets('a file that is too large is refused with the reason', (tester) async {
      await pumpBn(
        tester,
        LandComplaintPage(repository: repo, onDone: () {}, pickFile: () async => throw const FileTooLargeError()),
      );
      await tapOn(tester, find.byKey(const Key('landPickFile')));
      expect(find.text(bn.apiErrorFileTooLarge), findsOneWidget);
    });
  });

  group('welfare fund', () {
    testWidgets('a decided request offers the decision letter', (tester) async {
      when(() => repo.myWelfareRequests()).thenAnswer((_) async => [_welfare('rejected')]);
      when(() => repo.welfareLetter(4)).thenAnswer((_) async => [1]);
      await pumpBn(tester, WelfareFundPage(repository: repo, openFile: open));
      await tapOn(tester, find.text(bn.welfareFundDecisionLetter));
      expect(opened, ['WF-2026-004-decision.pdf:1']);
    });

    testWidgets('an open request has no letter yet', (tester) async {
      when(() => repo.myWelfareRequests()).thenAnswer((_) async => [_welfare('under_review')]);
      await pumpBn(tester, WelfareFundPage(repository: repo, openFile: open));
      expect(find.text(bn.welfareFundDecisionLetter), findsNothing);
    });

    testWidgets('a letter that cannot be fetched shows the plain message', (tester) async {
      when(() => repo.myWelfareRequests()).thenAnswer((_) async => [_welfare('approved')]);
      when(() => repo.welfareLetter(4)).thenThrow(_server);
      await pumpBn(tester, WelfareFundPage(repository: repo, openFile: open));
      await tapOn(tester, find.text(bn.welfareFundDecisionLetter));
      expect(find.text(bn.welfareFundLetterError), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
    });

    testWidgets('the kind of help is picked from tap cards', (tester) async {
      when(() => repo.myWelfareRequests()).thenAnswer((_) async => []);
      when(() => repo.applyWelfare(
            requestType: any(named: 'requestType'),
            amount: any(named: 'amount'),
            reason: any(named: 'reason'),
          )).thenAnswer((_) async => _welfare('submitted'));
      await pumpBn(tester, WelfareFundPage(repository: repo));
      await tapOn(tester, find.byKey(const Key('welfareType_education')));
      await tester.enterText(find.byKey(const Key('welfareAmount')), '১০০০');
      await tester.enterText(find.byKey(const Key('welfareReason')), 'বেতন');
      await tapOn(tester, find.byKey(const Key('welfareApply')));
      verify(() => repo.applyWelfare(requestType: 'education', amount: 1000, reason: 'বেতন')).called(1);
    });
  });

  group('election complaint', () {
    setUp(() {
      const election = Election(
        id: 3,
        title: 'কমিটি নির্বাচন',
        nominationStart: '2026-10-01',
        nominationEnd: '2026-10-05',
        votingStart: '2026-10-10',
        votingEnd: '2026-10-20',
        status: 'voting',
      );
      when(() => repo.listElections()).thenAnswer((_) async => [election]);
      when(() => repo.governanceConstants()).thenAnswer((_) async => const GovernanceConstants(
            councilPosts: [CouncilPost(key: 'president', bn: 'সভাপতি', en: 'President')],
            petitionResponseDays: 30,
          ));
      when(() => repo.myElection(3)).thenAnswer((_) async => const MyElection(
            election: election,
            today: '2026-10-14',
            eligible: true,
            fromSnapshot: false,
            myNominations: [],
            votedPosts: [],
            roster: [
              PostRoster(postKey: 'president', candidates: [
                RosterCandidate(nominationId: 5, memberId: 9, name: 'রহিম উদ্দিন'),
              ]),
            ],
            results: null,
          ));
    });

    Future<void> fill(WidgetTester tester, {String against = ''}) async {
      await tester.enterText(find.byKey(const Key('electionComplaintSubject')), ' ভোটে অনিয়ম ');
      await tester.enterText(find.byKey(const Key('electionComplaintAgainst')), against);
      await tester.enterText(find.byKey(const Key('electionComplaintDetails')), 'বিস্তারিত');
    }

    testWidgets('files a complaint and clears the form', (tester) async {
      when(() => repo.fileElectionComplaint(3, subject: 'ভোটে অনিয়ম', details: 'বিস্তারিত', against: 'অমুক'))
          .thenAnswer((_) async {});
      await pumpBn(tester, ElectionsPage(repository: repo));
      await fill(tester, against: 'অমুক');
      await tapOn(tester, find.byKey(const Key('electionComplaintSubmit')));

      verify(() => repo.fileElectionComplaint(3, subject: 'ভোটে অনিয়ম', details: 'বিস্তারিত', against: 'অমুক'))
          .called(1);
      expect(find.text(bn.electionsMemberComplaintFiled), findsOneWidget);
      expect(find.text(' ভোটে অনিয়ম '), findsNothing);
    });

    testWidgets('needs a subject and the details', (tester) async {
      await pumpBn(tester, ElectionsPage(repository: repo));
      await tapOn(tester, find.byKey(const Key('electionComplaintSubmit')));
      expect(find.text(bn.govFieldRequired), findsNWidgets(2));
      verifyNever(() => repo.fileElectionComplaint(any(),
          subject: any(named: 'subject'), details: any(named: 'details'), against: any(named: 'against')));
    });

    testWidgets('keeps the text and explains inside the card when it fails', (tester) async {
      when(() => repo.fileElectionComplaint(any(),
          subject: any(named: 'subject'), details: any(named: 'details'), against: any(named: 'against'))).thenThrow(_server);
      await pumpBn(tester, ElectionsPage(repository: repo));
      await fill(tester);
      await tapOn(tester, find.byKey(const Key('electionComplaintSubmit')));
      expect(
        find.descendant(of: find.byKey(const Key('electionComplaintCard')), matching: find.text(bn.apiErrorServer)),
        findsOneWidget,
      );
      expect(find.text(' ভোটে অনিয়ম '), findsOneWidget);
    });

    testWidgets('a refused vote is explained next to the vote button', (tester) async {
      when(() => repo.castVote(3, 'president', 5))
          .thenThrow(const ApiException(type: ApiExceptionType.business, statusCode: 409));
      await pumpBn(tester, ElectionsPage(repository: repo));
      await tapOn(tester, find.byKey(const Key('candidate_5')));
      await tapOn(tester, find.byKey(const Key('castVote_president')));
      await tapOn(tester, find.text(bn.plainConfirmYes(bn.govElectionsCastVote)));
      expect(
        find.descendant(of: find.byKey(const Key('voteBlock_president')), matching: find.text(bn.govErrVoteConflict)),
        findsOneWidget,
      );
      expect(find.text(bn.govErrVoteConflict), findsOneWidget);
    });
  });

  group('petitions', () {
    setUp(() {
      when(() => repo.governanceConstants())
          .thenAnswer((_) async => const GovernanceConstants(councilPosts: [], petitionResponseDays: 30));
      when(() => repo.myPetitions()).thenAnswer((_) async => const [
            Petition(
              id: 4,
              petitionNo: 'P-4',
              title: 'বিশেষ সভা চাই',
              justification: 'রাস্তা নিয়ে কথা বলা দরকার',
              signatureCount: 3,
              requiredCount: 12,
              status: 'submitted',
              responseDue: null,
              sla: null,
              committeeResponse: null,
            ),
          ]);
    });

    testWidgets('a card shows the reason and the share of signatures', (tester) async {
      await pumpBn(tester, PetitionsPage(repository: repo));
      expect(find.text('রাস্তা নিয়ে কথা বলা দরকার'), findsOneWidget);
      expect(find.text('২৫%'), findsOneWidget);
    });

    testWidgets('the petition number may be typed with Bangla digits', (tester) async {
      when(() => repo.signPetition(19)).thenThrow(_server);
      await pumpBn(tester, PetitionsPage(repository: repo));
      await tester.enterText(find.byKey(const Key('petitionId')), '১৯');
      await tapOn(tester, find.byKey(const Key('petitionSign')));
      verify(() => repo.signPetition(19)).called(1);
    });
  });

  testWidgets('an amendment shows the needed majority and the proposed text', (tester) async {
    when(() => repo.amendmentVersions()).thenAnswer((_) async => []);
    when(() => repo.myProposals()).thenAnswer((_) async => const [
          AmendmentProposal(
            id: 8,
            proposalNo: 'A-8',
            title: 'বিলুপ্তি',
            rationale: 'কারণ',
            proposedText: 'নতুন পাঠ',
            status: 'submitted',
            isDissolution: true,
            requiredMajority: 'four_fifths',
            adoptedVersionNo: null,
            decisionNote: null,
          ),
        ]);
    await pumpBn(tester, AmendmentsPage(repository: repo));
    expect(find.text(bn.amendmentsMajorityFourFifths), findsOneWidget);
    expect(find.text('নতুন পাঠ'), findsOneWidget);
  });
}
