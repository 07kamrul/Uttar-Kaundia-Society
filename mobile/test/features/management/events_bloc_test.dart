import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/events_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AdminRepository {}

EventItem _event(String id, {bool published = false}) => EventItem(
      id: id,
      title: 'সভা $id',
      description: 'd',
      location: 'l',
      categoryId: '2',
      startAt: '2026-01-01T10:00:00Z',
      endAt: '2026-01-01T12:00:00Z',
      isPublished: published,
      isMembersOnly: true,
      createdAt: 'c',
      updatedAt: 'u',
    );

ConfigListItem _cat(String id, {bool active = true}) => ConfigListItem(
      id: id,
      category: 'event_category',
      value: 'v$id',
      label: 'l$id',
      sortOrder: 1,
      isActive: active,
    );

const _input = EventInput(title: 't', startAt: '2026-01-01T10:00:00Z');

const _failures = <String, ApiException>{
  'network': ApiException(type: ApiExceptionType.network),
  'validation': ApiException(
      type: ApiExceptionType.validation, fieldErrors: {'title': 'required'}),
  'business':
      ApiException(type: ApiExceptionType.business, businessMessage: 'dup'),
  'server': ApiException(type: ApiExceptionType.server, statusCode: 500),
};

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(_input));

  setUp(() {
    repo = _MockRepo();
    when(() => repo.listEvents(
        published: any(named: 'published'),
        categoryId: any(named: 'categoryId'))).thenAnswer((_) async => []);
  });

  EventsBloc build() => EventsBloc(repository: repo);

  test('initial state is empty, loading, unfiltered', () {
    final bloc = build();
    expect(bloc.state.items, isEmpty);
    expect(bloc.state.loading, isTrue);
    expect(bloc.state.publishedFilter, isNull);
    expect(bloc.state.error, isNull);
    bloc.close();
  });

  group('init and load', () {
    blocTest<EventsBloc, ContentListState<EventItem>>(
      'init loads active categories and events',
      build: () {
        when(() => repo.listConfigListItems('event_category')).thenAnswer(
            (_) async => [_cat('1'), _cat('2', active: false), _cat('3')]);
        when(() => repo.listEvents(
                published: any(named: 'published'),
                categoryId: any(named: 'categoryId')))
            .thenAnswer((_) async => [_event('a')]);
        return build();
      },
      act: (b) => b.add(const EventsInitRequested()),
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.categories.map((c) => c.id), ['1', '3']);
        expect(b.state.items.map((e) => e.id), ['a']);
        expect(b.state.loading, isFalse);
      },
    );

    blocTest<EventsBloc, ContentListState<EventItem>>(
      'init still loads the list when categories fail',
      build: () {
        when(() => repo.listConfigListItems('event_category'))
            .thenThrow(_failures['network']!);
        when(() => repo.listEvents(
                published: any(named: 'published'),
                categoryId: any(named: 'categoryId')))
            .thenAnswer((_) async => [_event('a')]);
        return build();
      },
      act: (b) => b.add(const EventsInitRequested()),
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.categories, isEmpty);
        expect(b.state.items, hasLength(1));
        expect(b.state.error, isNull);
      },
    );

    for (final entry in _failures.entries) {
      blocTest<EventsBloc, ContentListState<EventItem>>(
        'load failure (${entry.key}) exposes error and stops loading',
        build: () {
          when(() => repo.listEvents(
              published: any(named: 'published'),
              categoryId: any(named: 'categoryId'))).thenThrow(entry.value);
          return build();
        },
        act: (b) => b.add(const EventsLoadRequested()),
        verify: (b) {
          expect(b.state.loading, isFalse);
          expect(b.state.error, same(entry.value));
        },
      );
    }
  });

  group('filters', () {
    for (final c in [(0, null), (1, true), (2, false), (9, null)]) {
      blocTest<EventsBloc, ContentListState<EventItem>>(
        'status index ${c.$1} maps to published=${c.$2}',
        build: build,
        act: (b) => b.add(EventsStatusFilterChanged(c.$1)),
        verify: (b) {
          expect(b.state.publishedFilter, c.$2);
          verify(() => repo.listEvents(
              published: c.$2, categoryId: any(named: 'categoryId'))).called(1);
        },
      );
    }

    blocTest<EventsBloc, ContentListState<EventItem>>(
      'category filter reloads with the category id',
      build: build,
      act: (b) => b.add(const EventsCategoryFilterChanged('5')),
      verify: (b) {
        expect(b.state.categoryFilter, '5');
        verify(() => repo.listEvents(
            published: any(named: 'published'), categoryId: '5')).called(1);
      },
    );
  });

  group('EventSaveRequested', () {
    test('creates when editingId is null and completes true', () async {
      when(() => repo.createEvent(any()))
          .thenAnswer((_) async => _event('new'));
      final bloc = build();
      final completer = Completer<bool>();
      bloc.add(EventSaveRequested(payload: _input, completer: completer));
      expect(await completer.future, isTrue);
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.createEvent(_input)).called(1);
      verifyNever(() => repo.updateEvent(any(), any()));
      expect(bloc.state.busyId, isNull);
      await bloc.close();
    });

    test('updates when editingId is set', () async {
      when(() => repo.updateEvent('7', any()))
          .thenAnswer((_) async => _event('7'));
      final bloc = build();
      final completer = Completer<bool>();
      bloc.add(EventSaveRequested(
          payload: _input, editingId: '7', completer: completer));
      expect(await completer.future, isTrue);
      verify(() => repo.updateEvent('7', _input)).called(1);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets saveError and completes false',
          () async {
        when(() => repo.createEvent(any())).thenThrow(entry.value);
        final bloc = build();
        final completer = Completer<bool>();
        bloc.add(EventSaveRequested(payload: _input, completer: completer));
        expect(await completer.future, isFalse);
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.saveError, same(entry.value));
        expect(bloc.state.busyId, isNull);
        await bloc.close();
      });
    }

    test('failure without a completer does not throw', () async {
      when(() => repo.createEvent(any())).thenThrow(_failures['server']!);
      final bloc = build()..add(EventSaveRequested(payload: _input));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.saveError, isNotNull);
      await bloc.close();
    });
  });

  group('EventPublishToggled', () {
    test('flips isPublished and reloads', () async {
      when(() => repo.updateEvent(any(), any()))
          .thenAnswer((_) async => _event('a', published: true));
      final bloc = build()..add(EventPublishToggled(_event('a')));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final sent = verify(() => repo.updateEvent('a', captureAny()))
          .captured
          .single as EventInput;
      expect(sent.isPublished, isTrue);
      expect(sent.title, 'সভা a');
      expect(sent.isMembersOnly, isTrue);
      verify(() => repo.listEvents(
          published: any(named: 'published'),
          categoryId: any(named: 'categoryId'))).called(1);
      expect(bloc.state.busyId, isNull);
      await bloc.close();
    });

    test('failure sets saveError', () async {
      when(() => repo.updateEvent(any(), any()))
          .thenThrow(_failures['business']!);
      final bloc = build()..add(EventPublishToggled(_event('a')));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.saveError, same(_failures['business']));
      expect(bloc.state.busyId, isNull);
      await bloc.close();
    });
  });

  group('EventDeleteRequested', () {
    blocTest<EventsBloc, ContentListState<EventItem>>(
      'removes the event from items on success',
      build: () {
        when(() => repo.deleteEvent('a')).thenAnswer((_) async {});
        when(() => repo.listEvents(
                published: any(named: 'published'),
                categoryId: any(named: 'categoryId')))
            .thenAnswer((_) async => [_event('a'), _event('b')]);
        return build();
      },
      act: (b) async {
        b.add(const EventsLoadRequested());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(EventDeleteRequested(_event('a')));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.items.map((e) => e.id), ['b']);
        expect(b.state.busyId, isNull);
      },
    );

    blocTest<EventsBloc, ContentListState<EventItem>>(
      'failure keeps items and sets saveError',
      build: () {
        when(() => repo.deleteEvent('a')).thenThrow(_failures['network']!);
        return build();
      },
      act: (b) => b.add(EventDeleteRequested(_event('a'))),
      verify: (b) {
        expect(b.state.saveError, same(_failures['network']));
        expect(b.state.busyId, isNull);
      },
    );
  });
}
