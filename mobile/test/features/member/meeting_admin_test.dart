import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/resolution_book_repository.dart';
import 'package:kaundia_app/features/member/domain/resolution_book_entities.dart';
import 'package:kaundia_app/features/member/pages/resolution_book_detail_page.dart';
import 'package:kaundia_app/features/member/presentation/widgets/meeting_recordings_card.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

const _base = '/resolution-book/meetings/7';
const _all = {'manage_resolution_book', 'meeting.manage', 'vote_record.manage'};

Map<String, dynamic> _resolution({int voteFor = 3, int against = 3, Map<String, dynamic> more = const {}}) => {
      'id': 5,
      'meeting_id': 7,
      'resolution_no': 1,
      'decision': 'রাস্তা মেরামত',
      'vote_for': voteFor,
      'vote_against': against,
      'vote_neutral': 0,
      'assigned_to': null,
      'task': null,
      'due_date': '2026-05-01',
      'status': 'pending',
      'vote_mode': null,
      'casting_vote': null,
      'casting_note': null,
      'open_choices': null,
      'updated_at': null,
      ...more,
    };

Map<String, dynamic> _meeting([Map<String, dynamic> more = const {}]) => {
      'id': 7,
      'meeting_no': 'M-7',
      'date': '2026-04-02',
      'time': '10:30',
      'meeting_type': 'offline',
      'chairperson': 'রহিম',
      'next_meeting_date': null,
      'status': 'scheduled',
      'council_type': 'emergency',
      'notice_published_at': null,
      'scheduled_start_at': '2026-04-02T04:30:00Z',
      'quorum_present': null,
      'quorum_required': null,
      'quorum_acknowledged': false,
      'resolution_count': 1,
      'attendance_present': 2,
      'attendance_total': 4,
      'attendance_percent': 50,
      'agenda': 'আলোচনা',
      'summary': null,
      'created_by': null,
      'casting_vote_used': false,
      'updated_at': null,
      'resolutions': [_resolution()],
      'attendance': <Object>[],
      'recordings': <Object>[],
      ...more,
    };

const _conflict = ApiException(type: ApiExceptionType.business, statusCode: 409, message: 'raw english');

void main() {
  final bn = AppLocalizationsBn();
  late _MockApi api;

  setUpAll(() => registerFallbackValue(FormData()));
  setUp(() {
    api = _MockApi();
    when(() => api.getUri('/governance/constants')).thenAnswer((_) async => {
          'council_size': 11,
          'quorum': {'executive': 6},
        });
    when(() => api.getUri(_base)).thenAnswer((_) async => _meeting());
  });

  Future<void> open(
    WidgetTester tester, {
    Set<String> permissions = _all,
    MeetingFilePicker? pickFile,
  }) =>
      pumpBn(
        tester,
        ResolutionBookDetailPage(
          id: '7',
          repository: ResolutionBookRepository(apiClient: api),
          can: permissions.contains,
          pickFile: pickFile ?? () async => null,
        ),
      );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final complete = find.byKey(const Key('completeMeeting'));
  final publish = find.byKey(const Key('publishNotice'));

  group('overview', () {
    testWidgets('shows sitting type, quorum and readable dates', (tester) async {
      await open(tester, permissions: const {});
      expect(find.text(bn.rbCouncilTypeEmergency), findsOneWidget);
      expect(find.text(bn.rbDetailQuorumCurrent('২', '৬')), findsOneWidget);
      expect(find.text(bn.rbDetailBelowQuorum), findsOneWidget);
      expect(find.textContaining('২ এপ্রিল ২০২৬'), findsWidgets);
      expect(find.textContaining('2026-04-02'), findsNothing);
      expect(complete, findsNothing);
      expect(publish, findsNothing);
    });

    testWidgets('a completed sitting shows its recorded quorum for good', (tester) async {
      when(() => api.getUri(_base)).thenAnswer((_) async => _meeting({
            'status': 'completed',
            'quorum_present': 3,
            'quorum_required': 6,
            'quorum_acknowledged': true,
            'notice_published_at': '2026-03-20T04:00:00Z',
          }));
      await open(tester);
      expect(find.text(bn.rbDetailQuorumRecorded('৩', '৬')), findsOneWidget);
      expect(find.text(bn.rbDetailQuorumAcknowledged), findsOneWidget);
      expect(complete, findsNothing);
      expect(publish, findsNothing, reason: 'already published');
    });

    testWidgets('works when the quorum rule cannot be read', (tester) async {
      when(() => api.getUri('/governance/constants')).thenThrow(_conflict);
      await open(tester);
      expect(find.text(bn.rbDetailBelowQuorum), findsNothing);
      expect(complete, findsOneWidget);
    });
  });

  group('complete', () {
    testWidgets('below quorum needs the acknowledgement first', (tester) async {
      when(() => api.post('$_base/complete', any())).thenAnswer((_) async => _meeting({'status': 'completed'}));
      await open(tester);
      await tap(tester, complete);
      verifyNever(() => api.post('$_base/complete', any()));
      await tap(tester, find.byKey(const Key('acknowledgeNoQuorum')));
      await tap(tester, complete);
      verify(() => api.post('$_base/complete', {'acknowledge_no_quorum': true})).called(1);
      expect(complete, findsNothing);
    });

    testWidgets('a refusal for quorum offers the acknowledgement', (tester) async {
      when(() => api.getUri(_base)).thenAnswer((_) async => _meeting({'council_type': 'agm'}));
      when(() => api.post('$_base/complete', any())).thenThrow(_conflict);
      await open(tester);
      expect(find.byKey(const Key('acknowledgeNoQuorum')), findsNothing);
      await tap(tester, complete);
      expect(find.text(bn.rbFormQuorumRejected), findsOneWidget);
      expect(find.byKey(const Key('acknowledgeNoQuorum')), findsOneWidget);
      expect(find.textContaining('raw english'), findsNothing);
    });
  });

  group('notice', () {
    testWidgets('a late notice can only go out with the override', (tester) async {
      when(() => api.post('$_base/publish-notice', {'override': false})).thenThrow(_conflict);
      when(() => api.post('$_base/publish-notice', {'override': true}))
          .thenAnswer((_) async => _meeting({'notice_published_at': '2026-04-01T04:00:00Z'}));
      await open(tester);
      expect(find.byKey(const Key('noticeOverride')), findsNothing);
      await tap(tester, publish);
      expect(find.text(bn.rbDetailNoticeTooLate), findsOneWidget);
      expect(find.text(bn.rbDetailOverrideAuditWarning), findsOneWidget);
      await tap(tester, find.byKey(const Key('noticeOverride')));
      await tap(tester, publish);
      verify(() => api.post('$_base/publish-notice', {'override': true})).called(1);
      expect(publish, findsNothing);
    });

    testWidgets('no start time: says what is missing instead of calling', (tester) async {
      when(() => api.getUri(_base)).thenAnswer((_) async => _meeting({'scheduled_start_at': null}));
      await open(tester);
      await tap(tester, publish);
      expect(find.text(bn.rbDetailNoticeNeedsStart), findsOneWidget);
      verifyNever(() => api.post(any(), any()));
    });
  });

  group('votes', () {
    Future<void> openVotes(WidgetTester tester, {Set<String> permissions = _all}) async {
      await open(tester, permissions: permissions);
      await tap(tester, find.text(bn.rbTabsResolutions));
    }

    testWidgets('mode and casting vote are saved on their own', (tester) async {
      when(() => api.put('/resolution-book/resolutions/5', any())).thenAnswer((i) async =>
          {'resolution': _resolution(more: Map<String, dynamic>.from(i.positionalArguments[1] as Map))});
      await openVotes(tester);
      await tap(tester, find.byKey(const Key('voteMode_5')));
      await tap(tester, find.text(bn.rbVoteModeOpen).last);
      verify(() => api.put('/resolution-book/resolutions/5', {'vote_mode': 'open'})).called(1);
      await tap(tester, find.byKey(const Key('castingVote_5')));
      await tap(tester, find.text(bn.rbCastingVoteFor).last);
      verify(() => api.put('/resolution-book/resolutions/5', {'casting_vote': 'for'})).called(1);
      expect(find.text(bn.rbDetailCastingVoteRecorded), findsOneWidget);
    });

    testWidgets('going secret asks first when named votes would be lost', (tester) async {
      when(() => api.getUri(_base)).thenAnswer((_) async => _meeting({
            'resolutions': [
              _resolution(more: {
                'vote_mode': 'open',
                'open_choices': [
                  {
                    'member': {'id': 1, 'full_name': 'করিম', 'member_id': 'M-1'},
                    'choice': 'for',
                  }
                ],
              })
            ],
          }));
      await openVotes(tester);
      expect(find.text('করিম: ${bn.rbChoiceFor}'), findsOneWidget);
      await tap(tester, find.byKey(const Key('voteMode_5')));
      await tap(tester, find.text(bn.rbVoteModeSecret).last);
      expect(find.text(bn.rbDetailSecretWarning), findsOneWidget);
      await tap(tester, find.text(bn.commonCancel));
      verifyNever(() => api.put(any(), any()));
    });

    testWidgets('no casting vote without a tie', (tester) async {
      when(() => api.getUri(_base)).thenAnswer((_) async => _meeting({
            'resolutions': [_resolution(against: 1)],
          }));
      await openVotes(tester);
      expect(find.byKey(const Key('voteMode_5')), findsOneWidget);
      expect(find.byKey(const Key('castingVote_5')), findsNothing);
    });

    testWidgets('members see no vote controls', (tester) async {
      await openVotes(tester, permissions: const {});
      expect(find.byKey(const Key('voteMode_5')), findsNothing);
    });

    testWidgets('a vote recorder sees the mode but cannot change it', (tester) async {
      await openVotes(tester, permissions: const {'vote_record.manage'});
      final field = tester.widget<DropdownButton<VoteMode?>>(find.byKey(const Key('voteMode_5')));
      expect(field.onChanged, isNull);
    });

    testWidgets('a refused change says so on that resolution', (tester) async {
      when(() => api.put('/resolution-book/resolutions/5', any())).thenThrow(_conflict);
      await openVotes(tester);
      await tap(tester, find.byKey(const Key('voteMode_5')));
      await tap(tester, find.text(bn.rbVoteModeOpen).last);
      expect(find.byKey(const Key('resolutionError_5')), findsOneWidget);
      expect(find.textContaining('raw english'), findsNothing);
    });
  });

  group('recordings', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('rb_upload'));
    tearDown(() => dir.deleteSync(recursive: true));
    final upload = find.byKey(const Key('uploadRecording'));

    Future<void> openRecordings(WidgetTester tester, {int? size, Set<String> permissions = _all}) async {
      final file = File('${dir.path}/chat.txt')..writeAsStringSync('hello');
      await open(tester,
          permissions: permissions,
          pickFile: () async => MeetingFile(path: file.path, name: 'chat.txt', size: size ?? 5));
      await tap(tester, find.text(bn.rbTabsRecordings));
    }

    testWidgets('an uploaded file joins the list', (tester) async {
      when(() => api.postMultipart('$_base/recordings', any(), sendTimeout: any(named: 'sendTimeout'))).thenAnswer((_) async => {
            'id': 9,
            'meeting_id': 7,
            'original_name': 'chat.txt',
            'file_type': 'chat_log',
            'file_size': 5,
            'uploaded_by': 'অ্যাডমিন',
            'uploaded_at': '2026-04-03T04:00:00Z',
          });
      await openRecordings(tester);
      await tester.runAsync(() async {
        await tester.tap(upload);
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      final form = verify(() => api.postMultipart('$_base/recordings', captureAny(), sendTimeout: any(named: 'sendTimeout'))).captured.single as FormData;
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.filename, 'chat.txt');
      expect(find.text('chat.txt'), findsOneWidget);
    });

    testWidgets('a file over 100 MB is stopped on the phone', (tester) async {
      await openRecordings(tester, size: 101 * 1024 * 1024);
      await tap(tester, upload);
      expect(find.text(bn.rbFormFileTooLarge), findsOneWidget);
      verifyNever(() => api.postMultipart(any(), any()));
    });

    testWidgets('members cannot upload', (tester) async {
      await openRecordings(tester, permissions: const {});
      expect(upload, findsNothing);
    });
  });
}
