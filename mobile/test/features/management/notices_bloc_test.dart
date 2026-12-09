import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/admin_entities.dart';
import 'package:kaundia_app/features/management/presentation/bloc/notices_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AdminRepository {}

Notice _notice(String id, {bool published = false}) => Notice(
      id: id,
      title: 'নোটিশ $id',
      body: 'b',
      categoryId: '2',
      isPublished: published,
      isMembersOnly: true,
      createdAt: 'c',
      updatedAt: 'u',
    );

ConfigListItem _cat(String id, {bool active = true}) => ConfigListItem(
      id: id,
      category: 'notice_category',
      value: 'v$id',
      label: 'l$id',
      sortOrder: 1,
      isActive: active,
    );

const _input = NoticeInput(title: 't', body: 'b');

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
    when(() => repo.listNotices(
        published: any(named: 'published'),
        categoryId: any(named: 'categoryId'))).thenAnswer((_) async => []);
  });

  NoticesBloc build() => NoticesBloc(repository: repo);

  test('initial state is empty, loading, unfiltered', () {
    final bloc = build();
    expect(bloc.state.items, isEmpty);
    expect(bloc.state.loading, isTrue);
    expect(bloc.state.publishedFilter, isNull);
    expect(bloc.state.error, isNull);
    bloc.close();
  });

  group('init and load', () {
    blocTest<NoticesBloc, ContentListState<Notice>>(
      'init loads active categories and events',
      build: () {
        when(() => repo.listConfigListItems('notice_category')).thenAnswer(
            (_) async => [_cat('1'), _cat('2', active: false), _cat('3')]);
        when(() => repo.listNotices(
                published: any(named: 'published'),
                categoryId: any(named: 'categoryId')))
            .thenAnswer((_) async => [_notice('a')]);
        return build();
      },
      act: (b) => b.add(const NoticesInitRequested()),
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.categories.map((c) => c.id), ['1', '3']);
        expect(b.state.items.map((e) => e.id), ['a']);
        expect(b.state.loading, isFalse);
      },
    );

    blocTest<NoticesBloc, ContentListState<Notice>>(
      'init still loads the list when categories fail',
      build: () {
        when(() => repo.listConfigListItems('notice_category'))
            .thenThrow(_failures['network']!);
        when(() => repo.listNotices(
                published: any(named: 'published'),
                categoryId: any(named: 'categoryId')))
            .thenAnswer((_) async => [_notice('a')]);
        return build();
      },
      act: (b) => b.add(const NoticesInitRequested()),
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.categories, isEmpty);
        expect(b.state.items, hasLength(1));
        expect(b.state.error, isNull);
      },
    );

    for (final entry in _failures.entries) {
      blocTest<NoticesBloc, ContentListState<Notice>>(
        'load failure (${entry.key}) exposes error and stops loading',
        build: () {
          when(() => repo.listNotices(
              published: any(named: 'published'),
              categoryId: any(named: 'categoryId'))).thenThrow(entry.value);
          return build();
        },
        act: (b) => b.add(const NoticesLoadRequested()),
        verify: (b) {
          expect(b.state.loading, isFalse);
          expect(b.state.error, same(entry.value));
        },
      );
    }
  });

  group('filters', () {
    for (final c in [(0, null), (1, true), (2, false), (9, null)]) {
      blocTest<NoticesBloc, ContentListState<Notice>>(
        'status index ${c.$1} maps to published=${c.$2}',
        build: build,
        act: (b) => b.add(NoticesStatusFilterChanged(c.$1)),
        verify: (b) {
          expect(b.state.publishedFilter, c.$2);
          verify(() => repo.listNotices(
              published: c.$2, categoryId: any(named: 'categoryId'))).called(1);
        },
      );
    }

    blocTest<NoticesBloc, ContentListState<Notice>>(
      'category filter reloads with the category id',
      build: build,
      act: (b) => b.add(const NoticesCategoryFilterChanged('5')),
      verify: (b) {
        expect(b.state.categoryFilter, '5');
        verify(() => repo.listNotices(
            published: any(named: 'published'), categoryId: '5')).called(1);
      },
    );
  });

  group('NoticeSaveRequested', () {
    test('creates when editingId is null and completes true', () async {
      when(() => repo.createNotice(any()))
          .thenAnswer((_) async => _notice('new'));
      final bloc = build();
      final completer = Completer<bool>();
      bloc.add(NoticeSaveRequested(payload: _input, completer: completer));
      expect(await completer.future, isTrue);
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.createNotice(_input)).called(1);
      verifyNever(() => repo.updateNotice(any(), any()));
      expect(bloc.state.busyId, isNull);
      await bloc.close();
    });

    test('updates when editingId is set', () async {
      when(() => repo.updateNotice('7', any()))
          .thenAnswer((_) async => _notice('7'));
      final bloc = build();
      final completer = Completer<bool>();
      bloc.add(NoticeSaveRequested(
          payload: _input, editingId: '7', completer: completer));
      expect(await completer.future, isTrue);
      verify(() => repo.updateNotice('7', _input)).called(1);
      await bloc.close();
    });

    for (final entry in _failures.entries) {
      test('failure (${entry.key}) sets saveError and completes false',
          () async {
        when(() => repo.createNotice(any())).thenThrow(entry.value);
        final bloc = build();
        final completer = Completer<bool>();
        bloc.add(NoticeSaveRequested(payload: _input, completer: completer));
        expect(await completer.future, isFalse);
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.saveError, same(entry.value));
        expect(bloc.state.busyId, isNull);
        await bloc.close();
      });
    }

    test('failure without a completer does not throw', () async {
      when(() => repo.createNotice(any())).thenThrow(_failures['server']!);
      final bloc = build()..add(NoticeSaveRequested(payload: _input));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.saveError, isNotNull);
      await bloc.close();
    });
  });

  group('NoticePublishToggled', () {
    test('flips isPublished and reloads', () async {
      when(() => repo.updateNotice(any(), any()))
          .thenAnswer((_) async => _notice('a', published: true));
      final bloc = build()..add(NoticePublishToggled(_notice('a')));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final sent = verify(() => repo.updateNotice('a', captureAny()))
          .captured
          .single as NoticeInput;
      expect(sent.isPublished, isTrue);
      expect(sent.title, 'নোটিশ a');
      expect(sent.isMembersOnly, isTrue);
      verify(() => repo.listNotices(
          published: any(named: 'published'),
          categoryId: any(named: 'categoryId'))).called(1);
      expect(bloc.state.busyId, isNull);
      await bloc.close();
    });

    test('failure sets saveError', () async {
      when(() => repo.updateNotice(any(), any()))
          .thenThrow(_failures['business']!);
      final bloc = build()..add(NoticePublishToggled(_notice('a')));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.saveError, same(_failures['business']));
      expect(bloc.state.busyId, isNull);
      await bloc.close();
    });
  });

  group('NoticeDeleteRequested', () {
    blocTest<NoticesBloc, ContentListState<Notice>>(
      'removes the event from items on success',
      build: () {
        when(() => repo.deleteNotice('a')).thenAnswer((_) async {});
        when(() => repo.listNotices(
                published: any(named: 'published'),
                categoryId: any(named: 'categoryId')))
            .thenAnswer((_) async => [_notice('a'), _notice('b')]);
        return build();
      },
      act: (b) async {
        b.add(const NoticesLoadRequested());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(NoticeDeleteRequested(_notice('a')));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.items.map((e) => e.id), ['b']);
        expect(b.state.busyId, isNull);
      },
    );

    blocTest<NoticesBloc, ContentListState<Notice>>(
      'failure keeps items and sets saveError',
      build: () {
        when(() => repo.deleteNotice('a')).thenThrow(_failures['network']!);
        return build();
      },
      act: (b) => b.add(NoticeDeleteRequested(_notice('a'))),
      verify: (b) {
        expect(b.state.saveError, same(_failures['network']));
        expect(b.state.busyId, isNull);
      },
    );
  });
}
