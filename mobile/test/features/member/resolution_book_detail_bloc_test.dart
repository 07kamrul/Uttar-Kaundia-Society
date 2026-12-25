import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/resolution_book_repository.dart';
import 'package:kaundia_app/features/member/domain/resolution_book_entities.dart';
import 'package:kaundia_app/features/member/presentation/bloc/resolution_book_detail_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements ResolutionBookRepository {}

Resolution _res(String id, ResolutionStatus status) => Resolution(
      id: id,
      meetingId: 'm1',
      resolutionNo: 1,
      decision: 'd',
      voteFor: 1,
      voteAgainst: 0,
      voteNeutral: 0,
      assignedTo: null,
      task: null,
      dueDate: null,
      status: status,
      updatedAt: null,
    );

MeetingDetail _meeting({String no = '2026-01'}) => MeetingDetail(
      id: 'm1',
      meetingNo: no,
      date: '2026-01-10',
      time: null,
      meetingType: MeetingType.offline,
      chairperson: 'Chair',
      nextMeetingDate: null,
      status: MeetingStatus.completed,
      resolutionCount: 2,
      attendancePresent: 1,
      attendanceTotal: 1,
      attendancePercent: 100,
      agenda: 'agenda',
      summary: null,
      createdBy: null,
      updatedAt: null,
      resolutions: [
        _res('r1', ResolutionStatus.pending),
        _res('r2', ResolutionStatus.pending),
      ],
      attendance: const [],
      recordings: const [],
    );

const _network = ApiException(type: ApiExceptionType.network);

void main() {
  late _MockRepo repo;
  late Directory tmp;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(ResolutionStatus.done);
    tmp = Directory.systemTemp.createTempSync('rb_detail_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tmp.path,
    );
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'), null);
    tmp.deleteSync(recursive: true);
  });

  setUp(() {
    repo = _MockRepo();
  });

  test('initial state', () {
    final bloc = ResolutionBookDetailBloc(repository: repo);
    expect(bloc.state.status, ResolutionBookStatus.loading);
    expect(bloc.state.meeting, isNull);
    bloc.close();
  });

  group('load', () {
    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'loads the meeting',
      build: () {
        when(() => repo.getMeeting('m1')).thenAnswer((_) async => _meeting());
        return ResolutionBookDetailBloc(repository: repo);
      },
      act: (b) => b.add(const ResolutionBookDetailLoadRequested('m1')),
      expect: () => [
        predicate<ResolutionBookDetailState>(
            (s) => s.status == ResolutionBookStatus.loading),
        predicate<ResolutionBookDetailState>((s) =>
            s.status == ResolutionBookStatus.loaded && s.meeting?.id == 'm1'),
      ],
    );

    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'emits failure on API error',
      build: () {
        when(() => repo.getMeeting(any())).thenThrow(_network);
        return ResolutionBookDetailBloc(repository: repo);
      },
      act: (b) => b.add(const ResolutionBookDetailLoadRequested('m1')),
      expect: () => [
        predicate<ResolutionBookDetailState>(
            (s) => s.status == ResolutionBookStatus.loading),
        predicate<ResolutionBookDetailState>(
            (s) => s.status == ResolutionBookStatus.failure && s.error),
      ],
    );
  });

  group('pdf', () {
    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'does nothing without a loaded meeting',
      build: () => ResolutionBookDetailBloc(repository: repo),
      act: (b) => b.add(const ResolutionBookDetailPdfDownloadRequested()),
      expect: () => <ResolutionBookDetailState>[],
    );

    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'ignores a request while already downloading',
      build: () => ResolutionBookDetailBloc(repository: repo),
      seed: () =>
          ResolutionBookDetailState(meeting: _meeting(), pdfDownloading: true),
      act: (b) => b.add(const ResolutionBookDetailPdfDownloadRequested()),
      expect: () => <ResolutionBookDetailState>[],
    );

    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'saves the minutes pdf named after the meeting number',
      build: () {
        when(() => repo.downloadPdf('m1')).thenAnswer((_) async => [1]);
        return ResolutionBookDetailBloc(repository: repo);
      },
      seed: () => ResolutionBookDetailState(meeting: _meeting()),
      act: (b) {
        b.add(const ResolutionBookDetailPdfDownloadRequested());
        return b.stream.firstWhere((s) => s.pdfSavedPath != null); // a real file is written
      },
      expect: () => [
        predicate<ResolutionBookDetailState>((s) => s.pdfDownloading),
        predicate<ResolutionBookDetailState>((s) =>
            !s.pdfDownloading &&
            s.pdfSavedPath!.endsWith('minutes-2026-01.pdf')),
      ],
    );

    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'falls back to the meeting id when the number is empty',
      build: () {
        when(() => repo.downloadPdf('m1')).thenAnswer((_) async => [1]);
        return ResolutionBookDetailBloc(repository: repo);
      },
      seed: () => ResolutionBookDetailState(meeting: _meeting(no: '')),
      act: (b) {
        b.add(const ResolutionBookDetailPdfDownloadRequested());
        return b.stream.firstWhere((s) => s.pdfSavedPath != null); // a real file is written
      },
      verify: (b) => expect(b.state.pdfSavedPath, endsWith('minutes-m1.pdf')),
    );

    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'sets exportError when the download fails',
      build: () {
        when(() => repo.downloadPdf(any())).thenThrow(_network);
        return ResolutionBookDetailBloc(repository: repo);
      },
      seed: () => ResolutionBookDetailState(meeting: _meeting()),
      act: (b) => b.add(const ResolutionBookDetailPdfDownloadRequested()),
      expect: () => [
        predicate<ResolutionBookDetailState>((s) => s.pdfDownloading),
        predicate<ResolutionBookDetailState>(
            (s) => !s.pdfDownloading && s.exportError),
      ],
    );

    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'clears the saved path',
      build: () => ResolutionBookDetailBloc(repository: repo),
      seed: () => const ResolutionBookDetailState(pdfSavedPath: '/a.pdf'),
      act: (b) => b.add(const ResolutionBookDetailPdfSavedPathCleared()),
      expect: () => [
        predicate<ResolutionBookDetailState>((s) => s.pdfSavedPath == null),
      ],
    );
  });

  group('resolution status', () {
    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'replaces only the updated resolution in the meeting',
      build: () {
        when(() => repo.updateResolutionStatus('r2', ResolutionStatus.done))
            .thenAnswer((_) async => _res('r2', ResolutionStatus.done));
        return ResolutionBookDetailBloc(repository: repo);
      },
      seed: () => ResolutionBookDetailState(meeting: _meeting()),
      act: (b) => b.add(const ResolutionBookDetailResolutionStatusChanged(
          'r2', ResolutionStatus.done)),
      expect: () => [
        predicate<ResolutionBookDetailState>((s) => s.statusSavingId == 'r2'),
        predicate<ResolutionBookDetailState>((s) =>
            s.statusSavingId == null &&
            s.meeting!.resolutions[0].status == ResolutionStatus.pending &&
            s.meeting!.resolutions[1].status == ResolutionStatus.done),
      ],
    );

    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'just clears the saving flag when no meeting is loaded',
      build: () {
        when(() => repo.updateResolutionStatus(any(), any()))
            .thenAnswer((_) async => _res('r1', ResolutionStatus.done));
        return ResolutionBookDetailBloc(repository: repo);
      },
      act: (b) => b.add(const ResolutionBookDetailResolutionStatusChanged(
          'r1', ResolutionStatus.done)),
      expect: () => [
        predicate<ResolutionBookDetailState>((s) => s.statusSavingId == 'r1'),
        predicate<ResolutionBookDetailState>(
            (s) => s.statusSavingId == null && s.meeting == null),
      ],
    );

    blocTest<ResolutionBookDetailBloc, ResolutionBookDetailState>(
      'flags statusSaveFailed on API error',
      build: () {
        when(() => repo.updateResolutionStatus(any(), any()))
            .thenThrow(const ApiException(type: ApiExceptionType.server));
        return ResolutionBookDetailBloc(repository: repo);
      },
      seed: () => ResolutionBookDetailState(meeting: _meeting()),
      act: (b) => b.add(const ResolutionBookDetailResolutionStatusChanged(
          'r1', ResolutionStatus.inProgress)),
      expect: () => [
        predicate<ResolutionBookDetailState>((s) => s.statusSavingId == 'r1'),
        predicate<ResolutionBookDetailState>(
            (s) => s.statusSavingId == null && s.statusSaveFailed),
      ],
    );
  });
}
