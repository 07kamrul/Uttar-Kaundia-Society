import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/resolution_book_repository.dart';
import 'package:kaundia_app/features/member/domain/resolution_book_entities.dart';
import 'package:kaundia_app/features/member/presentation/bloc/resolution_book_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements ResolutionBookRepository {}

const _item = MeetingListItem(
  id: 'm1',
  meetingNo: '2026-01',
  date: '2026-01-10',
  time: null,
  meetingType: MeetingType.online,
  chairperson: 'Chair',
  nextMeetingDate: null,
  status: MeetingStatus.completed,
  resolutionCount: 2,
  attendancePresent: 5,
  attendanceTotal: 6,
  attendancePercent: 83,
);

const _summary = MeetingSummary(
  totalMeetings: 1,
  meetingsThisYear: 1,
  averageAttendancePercent: 83,
  openActionItems: 0,
  upcomingMeetingDate: null,
  recentMeetings: [_item],
);

const _page = MeetingPage(total: 25, items: [_item]);

const _network = ApiException(type: ApiExceptionType.network);

void main() {
  late _MockRepo repo;

  setUp(() {
    repo = _MockRepo();
  });

  void stubList([MeetingPage page = _page]) {
    when(() => repo.listMeetings(
          q: any(named: 'q'),
          meetingType: any(named: 'meetingType'),
          meetingStatus: any(named: 'meetingStatus'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        )).thenAnswer((_) async => page);
  }

  test('initial state and derived getters', () {
    final bloc = ResolutionBookBloc(repository: repo);
    expect(bloc.state.status, ResolutionBookStatus.loading);
    expect(bloc.state.page, 0);
    expect(bloc.state.hasFilters, isFalse);
    expect(bloc.state.totalPages, 0);
    expect(const ResolutionBookState(total: 25).totalPages, 3);
    expect(const ResolutionBookState(query: ' x ').hasFilters, isTrue);
    bloc.close();
  });

  group('load', () {
    blocTest<ResolutionBookBloc, ResolutionBookState>(
      'loads summary then the first page of meetings',
      build: () {
        when(() => repo.summary()).thenAnswer((_) async => _summary);
        stubList();
        return ResolutionBookBloc(repository: repo);
      },
      act: (b) => b.add(const ResolutionBookLoaded()),
      expect: () => [
        predicate<ResolutionBookState>(
            (s) => s.status == ResolutionBookStatus.loading),
        predicate<ResolutionBookState>((s) =>
            s.status == ResolutionBookStatus.loaded && s.summary == _summary),
        predicate<ResolutionBookState>(
            (s) => s.meetings.length == 1 && s.total == 25 && !s.listLoading),
      ],
    );

    blocTest<ResolutionBookBloc, ResolutionBookState>(
      'flags failure when the summary fails',
      build: () {
        when(() => repo.summary()).thenThrow(_network);
        stubList();
        return ResolutionBookBloc(repository: repo);
      },
      act: (b) => b.add(const ResolutionBookLoaded()),
      expect: () => [
        predicate<ResolutionBookState>(
            (s) => s.status == ResolutionBookStatus.loading),
        predicate<ResolutionBookState>(
            (s) => s.status == ResolutionBookStatus.failure && s.error),
        // The meetings request still runs and clears the error flag.
        predicate<ResolutionBookState>((s) => s.meetings.length == 1),
      ],
    );

    blocTest<ResolutionBookBloc, ResolutionBookState>(
      'flags error when the meetings list fails',
      build: () {
        when(() => repo.summary()).thenAnswer((_) async => _summary);
        when(() => repo.listMeetings(
              q: any(named: 'q'),
              meetingType: any(named: 'meetingType'),
              meetingStatus: any(named: 'meetingStatus'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            )).thenThrow(const ApiException(type: ApiExceptionType.server));
        return ResolutionBookBloc(repository: repo);
      },
      act: (b) => b.add(const ResolutionBookLoaded()),
      verify: (b) {
        expect(b.state.error, isTrue);
        expect(b.state.listLoading, isFalse);
      },
    );
  });

  group('filters', () {
    blocTest<ResolutionBookBloc, ResolutionBookState>(
      'applies filters, resets the page and sends trimmed/null params',
      build: () {
        stubList();
        return ResolutionBookBloc(repository: repo);
      },
      seed: () => const ResolutionBookState(page: 2),
      act: (b) => b.add(const ResolutionBookFiltersChanged(
        query: '  budget ',
        meetingType: 'online',
        meetingStatus: '',
        dateFrom: '2026-01-01',
      )),
      expect: () => [
        predicate<ResolutionBookState>(
            (s) => s.query == '  budget ' && s.page == 0 && s.listLoading),
        predicate<ResolutionBookState>((s) => !s.listLoading && s.total == 25),
      ],
      verify: (_) => verify(() => repo.listMeetings(
            q: 'budget',
            meetingType: 'online',
            meetingStatus: null,
            dateFrom: '2026-01-01',
            dateTo: null,
            limit: 10,
            offset: 0,
          )).called(1),
    );

    blocTest<ResolutionBookBloc, ResolutionBookState>(
      'clears all filters and reloads',
      build: () {
        stubList();
        return ResolutionBookBloc(repository: repo);
      },
      seed: () => const ResolutionBookState(
          query: 'a', meetingType: 'online', dateFrom: 'x', page: 1),
      act: (b) => b.add(const ResolutionBookFiltersCleared()),
      verify: (b) {
        expect(b.state.hasFilters, isFalse);
        expect(b.state.page, 0);
      },
    );
  });

  group('paging', () {
    blocTest<ResolutionBookBloc, ResolutionBookState>(
      'goes to the requested page with a matching offset',
      build: () {
        stubList();
        return ResolutionBookBloc(repository: repo);
      },
      seed: () => const ResolutionBookState(total: 25),
      act: (b) => b.add(const ResolutionBookPageChanged(2)),
      verify: (b) {
        expect(b.state.page, 2);
        verify(() => repo.listMeetings(
              q: null,
              meetingType: null,
              meetingStatus: null,
              dateFrom: null,
              dateTo: null,
              limit: 10,
              offset: 20,
            )).called(1);
      },
    );

    blocTest<ResolutionBookBloc, ResolutionBookState>(
      'clamps an out-of-range target to the last page',
      build: () {
        stubList();
        return ResolutionBookBloc(repository: repo);
      },
      seed: () => const ResolutionBookState(total: 25),
      act: (b) => b.add(const ResolutionBookPageChanged(99)),
      verify: (b) => expect(b.state.page, 2),
    );

    blocTest<ResolutionBookBloc, ResolutionBookState>(
      'clamps a negative target to the first page',
      build: () {
        stubList();
        return ResolutionBookBloc(repository: repo);
      },
      seed: () => const ResolutionBookState(total: 25, page: 1),
      act: (b) => b.add(const ResolutionBookPageChanged(-4)),
      verify: (b) => expect(b.state.page, 0),
    );
  });
}
