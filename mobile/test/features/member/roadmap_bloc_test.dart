import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/roadmap_repository.dart';
import 'package:kaundia_app/features/member/domain/roadmap_entities.dart';
import 'package:kaundia_app/features/member/presentation/bloc/roadmap_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements RoadmapRepository {}

const _progress =
    RoadmapProgress(total: 3, done: 1, inProgress: 1, planned: 1, percent: 33);

const _roadmap = Roadmap(
  lastUpdated: '2026-01-01',
  totals: _progress,
  timeframes: [],
);

void main() {
  late _MockRepo repo;
  late Directory tmp;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    tmp = Directory.systemTemp.createTempSync('roadmap_bloc_test');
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
    // Welfare activities are a silent extra: never fail the page for them.
    when(() => repo.memberActivities()).thenAnswer((_) async => []);
  });

  test('initial state is loading with defaults', () {
    final bloc = RoadmapBloc(repository: repo);
    expect(bloc.state.status, RoadmapPageStatus.loading);
    expect(bloc.state.filter, RoadmapStatusFilter.all);
    expect(bloc.state.roadmap, isNull);
    bloc.close();
  });

  group('load', () {
    blocTest<RoadmapBloc, RoadmapState>(
      'emits loading then loaded with the roadmap',
      build: () {
        when(() => repo.getRoadmap()).thenAnswer((_) async => _roadmap);
        return RoadmapBloc(repository: repo);
      },
      act: (b) => b.add(const RoadmapLoadRequested()),
      expect: () => [
        predicate<RoadmapState>((s) => s.status == RoadmapPageStatus.loading),
        predicate<RoadmapState>((s) =>
            s.status == RoadmapPageStatus.loaded && s.roadmap == _roadmap),
      ],
    );

    for (final type in [
      ApiExceptionType.network,
      ApiExceptionType.server,
      ApiExceptionType.business,
    ]) {
      blocTest<RoadmapBloc, RoadmapState>(
        'emits failure with error flag on $type',
        build: () {
          when(() => repo.getRoadmap()).thenThrow(ApiException(type: type));
          return RoadmapBloc(repository: repo);
        },
        act: (b) => b.add(const RoadmapLoadRequested()),
        expect: () => [
          predicate<RoadmapState>((s) => s.status == RoadmapPageStatus.loading),
          predicate<RoadmapState>(
              (s) => s.status == RoadmapPageStatus.failure && s.error),
        ],
      );
    }
  });

  group('filter', () {
    blocTest<RoadmapBloc, RoadmapState>(
      'updates the filter and derived counts',
      build: () => RoadmapBloc(repository: repo),
      seed: () => const RoadmapState(
          status: RoadmapPageStatus.loaded, roadmap: _roadmap),
      act: (b) => b.add(const RoadmapFilterChanged(RoadmapStatusFilter.done)),
      expect: () => [
        predicate<RoadmapState>((s) =>
            s.filter == RoadmapStatusFilter.done &&
            s.filterCount(RoadmapStatusFilter.done) == 1 &&
            s.filterCount(RoadmapStatusFilter.all) == 3 &&
            s.itemMatches(RoadmapStatus.done) &&
            !s.itemMatches(RoadmapStatus.planned)),
      ],
    );
  });

  group('pdf download', () {
    // Waits for the file itself: a fixed delay is too short on a busy computer.
    test('saves the pdf and exposes the saved path', () async {
      when(() => repo.downloadPdf()).thenAnswer((_) async => [1, 2, 3]);
      final bloc = RoadmapBloc(repository: repo);
      addTearDown(bloc.close);
      final states = bloc.stream.take(2).toList();

      bloc.add(const RoadmapPdfDownloadRequested());
      final [downloading, saved] = await states;

      expect(downloading.pdfDownloading, isTrue);
      expect(downloading.pdfSavedPath, isNull);
      expect(saved.pdfDownloading, isFalse);
      expect(saved.pdfSavedPath, endsWith('roadmap.pdf'));
      expect(File(saved.pdfSavedPath!).existsSync(), isTrue);
    });

    blocTest<RoadmapBloc, RoadmapState>(
      'sets exportError when the download fails',
      build: () {
        when(() => repo.downloadPdf())
            .thenThrow(const ApiException(type: ApiExceptionType.network));
        return RoadmapBloc(repository: repo);
      },
      act: (b) => b.add(const RoadmapPdfDownloadRequested()),
      expect: () => [
        predicate<RoadmapState>((s) => s.pdfDownloading),
        predicate<RoadmapState>((s) => !s.pdfDownloading && s.exportError),
      ],
    );

    blocTest<RoadmapBloc, RoadmapState>(
      'ignores a request while a download is in flight',
      build: () => RoadmapBloc(repository: repo),
      seed: () => const RoadmapState(pdfDownloading: true),
      act: (b) => b.add(const RoadmapPdfDownloadRequested()),
      expect: () => <RoadmapState>[],
      verify: (_) => verifyNever(() => repo.downloadPdf()),
    );

    blocTest<RoadmapBloc, RoadmapState>(
      'clears the saved path',
      build: () => RoadmapBloc(repository: repo),
      seed: () => const RoadmapState(pdfSavedPath: '/x/roadmap.pdf'),
      act: (b) => b.add(const RoadmapPdfSavedPathCleared()),
      expect: () => [
        predicate<RoadmapState>((s) => s.pdfSavedPath == null),
      ],
    );
  });
}
