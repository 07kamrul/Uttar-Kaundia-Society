import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/storage/app_preferences.dart';
import 'package:kaundia_app/features/member/data/resolution_book_repository.dart';
import 'package:kaundia_app/features/member/domain/resolution_book_entities.dart';
import 'package:kaundia_app/features/member/pages/resolution_book_form_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

const _meetings = '/resolution-book/meetings';
const _members = [
  MemberRef(id: '1', fullName: 'রহিম', memberId: 'M-1'),
  MemberRef(id: '2', fullName: 'করিম', memberId: 'M-2'),
];

Map<String, dynamic> _saved([Map<String, dynamic> more = const {}]) => {
      'id': 7,
      'meeting_no': 'M-7',
      'date': '2026-04-02',
      'time': '10:30',
      'meeting_type': 'online',
      'chairperson': 'রহিম',
      'next_meeting_date': null,
      'status': 'scheduled',
      'council_type': 'agm',
      'scheduled_start_at': '2026-04-02T04:30:00Z',
      'agenda': 'আলোচনা',
      'summary': null,
      'resolutions': <Object>[],
      'attendance': <Object>[],
      'recordings': <Object>[],
      ...more,
    };

ApiException _refused(int code, String message) => ApiException(
    type: ApiExceptionType.business, statusCode: code, message: message, businessMessage: message);

/// A draft with everything filled in, as the form itself stores it.
Map<String, dynamic> _draft([Map<String, dynamic> more = const {}]) => {
      'date': '2026-04-02',
      'chairperson': 'রহিম',
      'chairpersonId': '1',
      'agenda': 'আলোচনা',
      'attendance': [
        {'id': '1', 'name': 'রহিম', 'status': 'present'},
        {'id': '2', 'name': 'করিম', 'status': 'present'},
      ],
      'resolutions': [
        {'decision': 'রাস্তা মেরামত', 'voteFor': 1, 'voteAgainst': 1}
      ],
      ...more,
    };

void main() {
  final bn = AppLocalizationsBn();
  late _MockApi api;
  late AppPreferences prefs;
  late List<String> opened;

  setUpAll(() => registerFallbackValue(FormData()));
  setUp(() async {
    api = _MockApi();
    opened = [];
    SharedPreferences.setMockInitialValues({});
    prefs = AppPreferences(await SharedPreferences.getInstance());
    when(() => api.getUri('$_meetings/suggest-no', query: any(named: 'query')))
        .thenAnswer((_) async => {'meeting_no': 'M-2026-09', 'available': true});
    when(() => api.getUri('/governance/constants')).thenAnswer((_) async => {
          'quorum': {'executive': 2},
        });
    when(() => api.post(_meetings, any())).thenAnswer((_) async => _saved());
  });

  Future<void> open(
    WidgetTester tester, {
    String? id,
    Future<List<MemberRef>> Function()? loadMembers,
    Future<MeetingFile?> Function()? pickFile,
  }) async {
    await pumpBn(
      tester,
      ResolutionBookFormPage(
        id: id,
        repository: ResolutionBookRepository(apiClient: api),
        loadMembers: loadMembers ?? () async => _members,
        preferences: prefs,
        pickFile: pickFile ?? () async => null,
        onSaved: opened.add,
      ),
    );
    useTallViewport(tester, height: 5000);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final submit = find.byKey(const Key('meetingSubmit'));
  Map<String, dynamic> body() =>
      Map<String, dynamic>.from(verify(() => api.post(_meetings, captureAny())).captured.single as Map);

  group('new meeting', () {
    testWidgets('a restored draft keeps "do not notify"', (tester) async {
      await prefs.setMeetingDraft(jsonEncode(_draft({'notify': false})));
      await open(tester);
      expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, bn.rbFormNotify)).value, isFalse);
      await tap(tester, find.text(bn.rbFormNotify));
      await tap(tester, find.text(bn.rbFormNotify));
      expect((jsonDecode(prefs.meetingDraft!) as Map)['notify'], isFalse);
    });

    testWidgets('suggests a number and lets the chair and attendance be picked', (tester) async {
      await open(tester);
      expect(find.text('M-2026-09'), findsOneWidget);
      expect(find.text(bn.rbFormAutoNo), findsOneWidget);
      await tap(tester, find.byKey(const Key('chairPicker')));
      await tap(tester, find.text('রহিম'));
      expect(find.text('রহিম'), findsOneWidget);
      await tap(tester, find.byKey(const Key('attendancePicker')));
      await tap(tester, find.text('করিম').last);
      await tap(tester, find.byKey(const Key('memberPickerDone')));
      expect(find.text(bn.rbFormPresentCount('০', '১')), findsOneWidget);
      await tap(tester, find.text(bn.rbFormMarkAllPresent));
      expect(find.text(bn.rbFormPresentCount('১', '১')), findsOneWidget);
    });

    testWidgets('sends attendance, votes, sitting type and the start as one moment', (tester) async {
      await prefs.setMeetingDraft(jsonEncode(_draft({
        'councilType': 'emergency',
        'scheduledDate': '2026-04-10',
        'scheduledTime': '20:30',
        'resolutions': [
          {
            'decision': 'রাস্তা মেরামত',
            'voteFor': 1,
            'voteAgainst': 1,
            'voteMode': 'open',
            'castingVote': 'for',
            'castingNote': 'সভাপতি',
            'assignee': {'id': '2', 'name': 'করিম'},
            'dueDate': '2026-05-01',
          }
        ],
      })));
      await open(tester);
      expect(find.text(bn.rbFormNoticeEmergency), findsOneWidget);
      await tap(tester, submit);
      final sent = body();
      expect(sent['meeting_no'], isNull, reason: 'the server gives the suggested number');
      expect(sent['chairperson_member_id'], '1');
      expect(sent['council_type'], 'emergency');
      expect(sent['scheduled_start_at'], DateTime(2026, 4, 10, 20, 30).toUtc().toIso8601String());
      expect(sent['acknowledge_no_quorum'], isFalse);
      expect(sent['notify'], isTrue);
      expect(sent['attendance'], [
        {'member_id': '1', 'status': 'present'},
        {'member_id': '2', 'status': 'present'},
      ]);
      final resolution = (sent['resolutions'] as List).single as Map;
      expect(resolution['vote_mode'], 'open');
      expect(resolution['casting_vote'], 'for');
      expect(resolution['casting_note'], 'সভাপতি');
      expect(resolution['assigned_to_member_id'], '2');
      expect(resolution['due_date'], '2026-05-01');
      expect(opened, ['7']);
      expect(prefs.meetingDraft, isNull);
    });

    testWidgets('more votes than people present is stopped here', (tester) async {
      await prefs.setMeetingDraft(jsonEncode(_draft({
        'resolutions': [
          {'decision': 'ক', 'voteFor': 3, 'voteAgainst': 0}
        ],
      })));
      await open(tester);
      expect(find.text(bn.rbFormVotesExceedInline('২')), findsOneWidget);
      await tap(tester, submit);
      verifyNever(() => api.post(any(), any()));
    });

    testWidgets('below quorum has to be acknowledged', (tester) async {
      await prefs.setMeetingDraft(jsonEncode(_draft({
        'attendance': [
          {'id': '1', 'name': 'রহিম', 'status': 'present'}
        ],
        'resolutions': [
          {'decision': 'ক'}
        ],
      })));
      await open(tester);
      expect(find.text(bn.rbFormQuorumShortfall), findsOneWidget);
      await tap(tester, submit);
      verifyNever(() => api.post(any(), any()));
      await tap(tester, find.byKey(const Key('formAcknowledgeNoQuorum')));
      await tap(tester, submit);
      expect(body()['acknowledge_no_quorum'], isTrue);
    });

    testWidgets('tells a taken number apart from a missing quorum', (tester) async {
      await prefs.setMeetingDraft(jsonEncode(_draft()));
      when(() => api.post(_meetings, any())).thenThrow(_refused(409, 'Meeting number already exists.'));
      await open(tester);
      await tap(tester, submit);
      expect(find.text(bn.rbFormDuplicateNo), findsOneWidget);
      when(() => api.post(_meetings, any())).thenThrow(_refused(409, 'কোরাম পূরণ হয়নি: raw'));
      await tap(tester, submit);
      expect(find.text(bn.rbFormQuorumRejected), findsOneWidget);
      expect(find.byKey(const Key('formAcknowledgeNoQuorum')), findsOneWidget);
      expect(find.textContaining('raw'), findsNothing);
    });

    testWidgets('keeps a draft on the phone and can throw it away', (tester) async {
      await open(tester);
      await tester.enterText(find.byKey(const Key('meetingAgenda')), 'নতুন আলোচনা');
      await tester.pumpAndSettle();
      expect(jsonDecode(prefs.meetingDraft!)['agenda'], 'নতুন আলোচনা');
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      expect(find.text('নতুন আলোচনা'), findsOneWidget);
      await tap(tester, find.text(bn.registrationDraftDiscardDraft));
      expect(find.text('নতুন আলোচনা'), findsNothing);
      expect(prefs.meetingDraft, isNull);
    });

    testWidgets('a broken draft starts clean', (tester) async {
      await prefs.setMeetingDraft('{not json');
      await open(tester);
      expect(submit, findsOneWidget);
      expect(find.text(bn.registrationDraftDiscardDraft), findsNothing);
    });

    testWidgets('without a member list the chair can be typed', (tester) async {
      await open(tester, loadMembers: () async => throw _refused(403, 'no'));
      await tester.enterText(find.byKey(const Key('chairName')), 'সালমা');
      await tester.pumpAndSettle();
      expect(jsonDecode(prefs.meetingDraft!)['chairperson'], 'সালমা');
    });
  });

  group('files', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('rb_form'));
    tearDown(() => dir.deleteSync(recursive: true));

    /// Reading a file is real work: let it happen between frames.
    Future<void> submitWithFiles(WidgetTester tester) async {
      await tester.tap(submit);
      for (var i = 0; i < 15; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    testWidgets('a failed upload is retried without a second meeting', (tester) async {
      await prefs.setMeetingDraft(jsonEncode(_draft()));
      final names = ['a.txt', 'b.txt'];
      for (final n in names) {
        File('${dir.path}/$n').writeAsStringSync(n);
      }
      var next = 0;
      final sent = <String?>[];
      var failB = true;
      when(() => api.postMultipart('$_meetings/7/recordings', any(), sendTimeout: any(named: 'sendTimeout'))).thenAnswer((i) async {
        final name = (i.positionalArguments[1] as FormData).files.single.value.filename;
        sent.add(name);
        if (name == 'b.txt' && failB) throw _refused(422, 'raw');
        return {'id': 1, 'meeting_id': 7, 'original_name': name, 'file_type': 'chat_log', 'file_size': 5};
      });
      await open(tester, pickFile: () async {
        final n = names[next++];
        return MeetingFile(path: '${dir.path}/$n', name: n, size: 5);
      });
      final add = find.text(bn.rbRecordingsUpload);
      await tap(tester, add);
      await tap(tester, add);
      expect(find.text('a.txt'), findsOneWidget);
      await tester.ensureVisible(submit);
      await submitWithFiles(tester);
      expect(find.text(bn.rbRecordingsUploadError), findsOneWidget);
      expect(find.text('a.txt'), findsNothing);
      expect(opened, isEmpty);
      // The meeting is on the server: nothing but its files can still change here.
      expect(find.text(bn.rbFormSavedFilesLeft), findsOneWidget);
      expect(find.text(bn.rbFormNotify), findsNothing);
      expect(find.text('আলোচনা'), findsNothing);
      expect(find.text(bn.commonCancel), findsNothing);
      failB = false;
      await submitWithFiles(tester);
      verify(() => api.post(_meetings, any())).called(1);
      expect(sent, ['a.txt', 'b.txt', 'b.txt']);
      expect(opened, ['7']);
    });

    testWidgets('the saved meeting can be opened without the files that failed', (tester) async {
      await prefs.setMeetingDraft(jsonEncode(_draft()));
      File('${dir.path}/a.txt').writeAsStringSync('a');
      when(() => api.postMultipart('$_meetings/7/recordings', any(), sendTimeout: any(named: 'sendTimeout')))
          .thenThrow(const ApiException(type: ApiExceptionType.network));
      await open(tester, pickFile: () async => MeetingFile(path: '${dir.path}/a.txt', name: 'a.txt', size: 1));
      await tap(tester, find.text(bn.rbRecordingsUpload));
      await tester.ensureVisible(submit);
      await submitWithFiles(tester);
      expect(find.text(bn.rbFormSavedFilesLeft), findsOneWidget);
      await tap(tester, find.text(bn.rbFormOpenMeeting));
      expect(opened, ['7']);
    });

    testWidgets('a file over 100 MB is not queued', (tester) async {
      await open(tester,
          pickFile: () async => const MeetingFile(path: '/x', name: 'big.mp4', size: 101 * 1024 * 1024));
      await tap(tester, find.text(bn.rbRecordingsUpload));
      expect(find.text(bn.rbFormFileTooLarge), findsOneWidget);
      expect(find.text('big.mp4'), findsNothing);
    });
  });

  group('editing', () {
    setUp(() {
      when(() => api.getUri('$_meetings/7')).thenAnswer((_) async => _saved());
      when(() => api.put('$_meetings/7', any())).thenAnswer((_) async => _saved());
    });
    Map<String, dynamic> put() =>
        Map<String, dynamic>.from(verify(() => api.put('$_meetings/7', captureAny())).captured.single as Map);

    testWidgets('sends only what the server can change', (tester) async {
      await open(tester, id: '7');
      expect(find.text(bn.rbFormResolutions), findsNothing);
      expect(find.byKey(const Key('attendancePicker')), findsNothing);
      await tester.enterText(find.byKey(const Key('meetingAgenda')), 'নতুন');
      await tap(tester, submit);
      final sent = put();
      expect(sent['agenda'], 'নতুন');
      expect(sent['council_type'], 'agm');
      for (final key in ['resolutions', 'attendance', 'meeting_no', 'notify', 'chairperson_member_id', 'scheduled_start_at']) {
        expect(sent.containsKey(key), isFalse, reason: key);
      }
      expect(opened, ['7']);
      expect(prefs.meetingDraft, isNull);
    });

    testWidgets('a published notice locks the type and start', (tester) async {
      when(() => api.getUri('$_meetings/7'))
          .thenAnswer((_) async => _saved({'notice_published_at': '2026-03-01T04:00:00Z'}));
      await open(tester, id: '7');
      expect(find.text(bn.rbFormNoticeLocked), findsOneWidget);
      expect(tester.widget<DropdownButton<CouncilType>>(find.byKey(const Key('councilType'))).onChanged, isNull);
    });
  });
}
