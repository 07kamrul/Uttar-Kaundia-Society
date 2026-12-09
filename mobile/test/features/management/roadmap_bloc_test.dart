import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/finance_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/roadmap_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements RoadmapRepository {}

RoadmapItem _item(int id) => RoadmapItem(
      id: id,
      timeframeId: 1,
      text: 'কাজ $id',
      status: RoadmapStatus.planned,
      sortOrder: id,
    );

RoadmapTimeframe _timeframe(List<RoadmapItem> items) => RoadmapTimeframe(
      total: items.length,
      done: 0,
      inProgress: 0,
      planned: items.length,
      percent: 0,
      id: 1,
      key: 'k',
      nameBn: 'বাংলা',
      nameEn: 'en',
      windowBn: 'w',
      windowEn: 'w',
      sortOrder: 1,
      items: items,
    );

Roadmap _roadmap(List<RoadmapItem> items) => Roadmap(
      totals: const RoadmapProgress(
          total: 0, done: 0, inProgress: 0, planned: 0, percent: 0),
      timeframes: [_timeframe(items)],
    );

final _cycle =
    RoadmapArchivedCycle(archivedAt: 'a', total: 1, done: 1, items: [_item(1)]);

const _failures = <String, ApiException>{
  'network': ApiException(type: ApiExceptionType.network),
  'validation': ApiException(
      type: ApiExceptionType.validation, fieldErrors: {'text': 'bad'}),
  'business':
      ApiException(type: ApiExceptionType.business, businessMessage: 'x'),
  'server': ApiException(type: ApiExceptionType.server, statusCode: 500),
};

void main() {
  late _MockRepo repo;
  late Roadmap loaded;

  setUpAll(() => registerFallbackValue(RoadmapStatus.planned));

  setUp(() {
    repo = _MockRepo();
    loaded = _roadmap([_item(1), _item(2), _item(3)]);
    when(() => repo.getRoadmap()).thenAnswer((_) async => loaded);
  });

  RoadmapBloc build() => RoadmapBloc(repository: repo);

  /// Runs [event] and returns the completer outcome plus the bloc.
  Future<(bool, RoadmapBloc)> run(
      RoadmapEvent Function(Completer<bool> c) make) async {
    final bloc = build();
    final completer = Completer<bool>();
    bloc.add(make(completer));
    final ok = await completer.future;
    return (ok, bloc);
  }

  test('initial state is loading with no roadmap', () {
    final bloc = build();
    expect(bloc.state.loading, isTrue);
    expect(bloc.state.roadmap, isNull);
    expect(bloc.state.history, isNull);
    bloc.close();
  });

  group('RoadmapLoadRequested', () {
    blocTest<RoadmapBloc, RoadmapState>(
      'success stores the roadmap',
      build: build,
      act: (b) => b.add(const RoadmapLoadRequested()),
      verify: (b) {
        expect(b.state.roadmap, same(loaded));
        expect(b.state.loading, isFalse);
        expect(b.state.loadError, isNull);
      },
    );

    for (final entry in _failures.entries) {
      blocTest<RoadmapBloc, RoadmapState>(
        'failure (${entry.key}) exposes loadError',
        build: () {
          when(() => repo.getRoadmap()).thenThrow(entry.value);
          return build();
        },
        act: (b) => b.add(const RoadmapLoadRequested()),
        verify: (b) {
          expect(b.state.loading, isFalse);
          expect(b.state.loadError, same(entry.value));
        },
      );
    }
  });

  group('RoadmapHistoryLoadRequested', () {
    blocTest<RoadmapBloc, RoadmapState>(
      'loads archived cycles once',
      build: () {
        when(() => repo.getArchive()).thenAnswer((_) async => [_cycle]);
        return build();
      },
      act: (b) async {
        b.add(const RoadmapHistoryLoadRequested());
        await Future<void>.delayed(Duration.zero);
        b.add(const RoadmapHistoryLoadRequested());
      },
      verify: (b) {
        expect(b.state.history, [_cycle]);
        verify(() => repo.getArchive()).called(1);
      },
    );

    for (final entry in _failures.entries) {
      blocTest<RoadmapBloc, RoadmapState>(
        'failure (${entry.key}) sets empty history and actionError',
        build: () {
          when(() => repo.getArchive()).thenThrow(entry.value);
          return build();
        },
        act: (b) => b.add(const RoadmapHistoryLoadRequested()),
        verify: (b) {
          expect(b.state.history, isEmpty);
          expect(b.state.actionError, same(entry.value));
        },
      );
    }
  });

  group('RoadmapStatusSet', () {
    test('updates the roadmap and completes true', () async {
      final updated = _roadmap([_item(1)]);
      when(() => repo.setStatus(1, RoadmapStatus.done, notify: false))
          .thenAnswer((_) async => updated);
      final (ok, bloc) = await run((c) => RoadmapStatusSet(
          item: _item(1),
          status: RoadmapStatus.done,
          notify: false,
          completer: c));
      expect(ok, isTrue);
      expect(bloc.state.roadmap, same(updated));
      expect(bloc.state.busyItemId, isNull);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets actionError and completes false',
          () async {
        when(() => repo.setStatus(any(), any(), notify: any(named: 'notify')))
            .thenThrow(entry.value);
        final (ok, bloc) = await run((c) => RoadmapStatusSet(
            item: _item(1), status: RoadmapStatus.done, completer: c));
        expect(ok, isFalse);
        expect(bloc.state.actionError, same(entry.value));
        expect(bloc.state.busyItemId, isNull);
        await bloc.close();
      });
    }

    test('works without a completer', () async {
      when(() => repo.setStatus(1, RoadmapStatus.done,
          notify: any(named: 'notify'))).thenAnswer((_) async => loaded);
      final bloc = build()
        ..add(RoadmapStatusSet(item: _item(1), status: RoadmapStatus.done));
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.setStatus(1, RoadmapStatus.done, notify: true))
          .called(1);
      await bloc.close();
    });
  });

  group('RoadmapItemDeleted', () {
    test('stores the returned roadmap and completes true', () async {
      when(() => repo.deleteItem(2)).thenAnswer((_) async => loaded);
      final (ok, bloc) =
          await run((c) => RoadmapItemDeleted(item: _item(2), completer: c));
      expect(ok, isTrue);
      expect(bloc.state.roadmap, same(loaded));
      await bloc.close();
    });

    test('failure sets actionError and completes false', () async {
      when(() => repo.deleteItem(2)).thenThrow(_failures['server']!);
      final (ok, bloc) =
          await run((c) => RoadmapItemDeleted(item: _item(2), completer: c));
      expect(ok, isFalse);
      expect(bloc.state.actionError, same(_failures['server']));
      await bloc.close();
    });
  });

  group('RoadmapItemsReordered', () {
    final tf = _timeframe([_item(1), _item(2), _item(3)]);

    test('swaps the item with its neighbour and posts the new order', () async {
      when(() => repo.reorder(1, any())).thenAnswer((_) async => loaded);
      final (ok, bloc) = await run((c) => RoadmapItemsReordered(
          timeframe: tf, index: 0, delta: 1, completer: c));
      expect(ok, isTrue);
      verify(() => repo.reorder(1, [2, 1, 3])).called(1);
      await bloc.close();
    });

    for (final c in [(0, -1), (2, 1)]) {
      test('out-of-range move (index ${c.$1}, delta ${c.$2}) is a no-op',
          () async {
        final (ok, bloc) = await run((cp) => RoadmapItemsReordered(
            timeframe: tf, index: c.$1, delta: c.$2, completer: cp));
        expect(ok, isFalse);
        verifyNever(() => repo.reorder(any(), any()));
        await bloc.close();
      });
    }

    test('failure sets actionError and completes false', () async {
      when(() => repo.reorder(any(), any())).thenThrow(_failures['network']!);
      final (ok, bloc) = await run((c) => RoadmapItemsReordered(
          timeframe: tf, index: 1, delta: -1, completer: c));
      expect(ok, isFalse);
      expect(bloc.state.actionError, same(_failures['network']));
      await bloc.close();
    });
  });

  group('RoadmapItemCreated', () {
    test('passes all fields through and completes true', () async {
      when(() => repo.createItem(
            timeframeId: any(named: 'timeframeId'),
            text: any(named: 'text'),
            status: any(named: 'status'),
            targetDate: any(named: 'targetDate'),
            owner: any(named: 'owner'),
            note: any(named: 'note'),
            notify: any(named: 'notify'),
          )).thenAnswer((_) async => loaded);
      final (ok, bloc) = await run((c) => RoadmapItemCreated(
            timeframeId: 1,
            text: 'নতুন',
            status: RoadmapStatus.inProgress,
            targetDate: '2026-12-01',
            owner: 'o',
            note: 'n',
            notify: false,
            completer: c,
          ));
      expect(ok, isTrue);
      expect(bloc.state.roadmap, same(loaded));
      expect(bloc.state.busyItemId, isNull);
      verify(() => repo.createItem(
            timeframeId: 1,
            text: 'নতুন',
            status: RoadmapStatus.inProgress,
            targetDate: '2026-12-01',
            owner: 'o',
            note: 'n',
            notify: false,
          )).called(1);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets actionError and completes false',
          () async {
        when(() => repo.createItem(
              timeframeId: any(named: 'timeframeId'),
              text: any(named: 'text'),
              status: any(named: 'status'),
              targetDate: any(named: 'targetDate'),
              owner: any(named: 'owner'),
              note: any(named: 'note'),
              notify: any(named: 'notify'),
            )).thenThrow(entry.value);
        final (ok, bloc) = await run(
            (c) => RoadmapItemCreated(timeframeId: 1, text: 't', completer: c));
        expect(ok, isFalse);
        expect(bloc.state.actionError, same(entry.value));
        expect(bloc.state.busyItemId, isNull);
        await bloc.close();
      });
    }
  });

  group('RoadmapItemUpdated', () {
    test('updates and completes true', () async {
      when(() => repo.updateItem(
            1,
            text: any(named: 'text'),
            timeframeId: any(named: 'timeframeId'),
            targetDate: any(named: 'targetDate'),
            owner: any(named: 'owner'),
            note: any(named: 'note'),
          )).thenAnswer((_) async => loaded);
      final (ok, bloc) = await run((c) => RoadmapItemUpdated(
          item: _item(1),
          text: 'নতুন',
          timeframeId: 2,
          owner: 'o',
          completer: c));
      expect(ok, isTrue);
      expect(bloc.state.roadmap, same(loaded));
      verify(() => repo.updateItem(1,
          text: 'নতুন',
          timeframeId: 2,
          targetDate: null,
          owner: 'o',
          note: null)).called(1);
      await bloc.close();
    });

    test('failure sets actionError and completes false', () async {
      when(() => repo.updateItem(
            any(),
            text: any(named: 'text'),
            timeframeId: any(named: 'timeframeId'),
            targetDate: any(named: 'targetDate'),
            owner: any(named: 'owner'),
            note: any(named: 'note'),
          )).thenThrow(_failures['validation']!);
      final (ok, bloc) = await run(
          (c) => RoadmapItemUpdated(item: _item(1), text: 't', completer: c));
      expect(ok, isFalse);
      expect(bloc.state.actionError, same(_failures['validation']));
      await bloc.close();
    });
  });

  group('RoadmapArchived', () {
    test('records archiveCount, reloads and completes true', () async {
      when(() => repo.archive(onlyDone: true)).thenAnswer((_) async => 4);
      final (ok, bloc) =
          await run((c) => RoadmapArchived(onlyDone: true, completer: c));
      expect(ok, isTrue);
      expect(bloc.state.archiveCount, 4);
      expect(bloc.state.roadmap, same(loaded));
      expect(bloc.state.busyItemId, isNull);
      await bloc.close();
    });

    test('failure sets actionError and completes false', () async {
      when(() => repo.archive(onlyDone: any(named: 'onlyDone')))
          .thenThrow(_failures['business']!);
      final (ok, bloc) =
          await run((c) => RoadmapArchived(onlyDone: false, completer: c));
      expect(ok, isFalse);
      expect(bloc.state.actionError, same(_failures['business']));
      await bloc.close();
    });
  });
}
