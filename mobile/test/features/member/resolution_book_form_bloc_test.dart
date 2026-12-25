import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/features/member/data/resolution_book_repository.dart';
import 'package:kaundia_app/features/member/domain/resolution_book_entities.dart';
import 'package:kaundia_app/features/member/presentation/bloc/resolution_book_form_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements ResolutionBookRepository {}

class _FakeInput extends Fake implements MeetingCreateInput {}

MeetingDetail _meeting({String? time, String? summary, String? task}) =>
    MeetingDetail(
      id: 'm1',
      meetingNo: '2026-01',
      date: '2026-01-10',
      time: time,
      meetingType: MeetingType.online,
      chairperson: 'Chair',
      nextMeetingDate: null,
      status: MeetingStatus.scheduled,
      resolutionCount: 1,
      attendancePresent: 0,
      attendanceTotal: 0,
      attendancePercent: 0,
      agenda: 'agenda',
      summary: summary,
      createdBy: null,
      updatedAt: null,
      resolutions: [
        Resolution(
          id: 'r1',
          meetingId: 'm1',
          resolutionNo: 1,
          decision: 'approve',
          voteFor: 3,
          voteAgainst: 1,
          voteNeutral: 0,
          assignedTo: null,
          task: task,
          dueDate: null,
          status: ResolutionStatus.pending,
          updatedAt: null,
        ),
      ],
      attendance: const [],
      recordings: const [],
    );

const _validState = ResolutionBookFormState(
  status: ResolutionBookFormStatus.ready,
  meetingNo: ' 2026-02 ',
  date: '2026-02-01',
  time: '  ',
  chairperson: ' Chair ',
  agenda: ' Agenda ',
  summary: '',
  resolutions: [
    FormResolutionRow(decision: ' ok ', voteFor: 2, task: ' do it '),
  ],
  attendance: [
    AttendanceEntry(member: MemberRef(id: '1', fullName: 'A', memberId: null), status: AttendanceStatus.present),
    AttendanceEntry(member: MemberRef(id: '2', fullName: 'B', memberId: null), status: AttendanceStatus.present),
  ],
);

const _business = ApiException(
    type: ApiExceptionType.business, businessMessage: 'meeting no taken');

const _offline = ApiException(type: ApiExceptionType.network);

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(_FakeInput()));

  setUp(() {
    repo = _MockRepo();
    // No suggestion and no quorum rule unless a test says so.
    when(() => repo.suggestMeetingNo(any())).thenThrow(_offline);
    when(() => repo.councilQuorum()).thenThrow(_offline);
  });

  ResolutionBookFormBloc build() => ResolutionBookFormBloc(repository: repo);

  test('a late number suggestion never replaces what was typed or a newer one', () async {
    final slow = Completer<SuggestedMeetingNo>();
    var calls = 0;
    when(() => repo.suggestMeetingNo(any())).thenAnswer((_) => ++calls == 1 ? slow.future : throw _offline);
    final bloc = build()..add(const ResolutionBookFormSuggestedNoRequested('2026-03-01'));
    await pumpEventQueue();
    bloc.add(const ResolutionBookFormChanged(meetingNo: 'MINE'));
    await pumpEventQueue();
    slow.complete(const SuggestedMeetingNo(meetingNo: 'LATE', available: true));
    await pumpEventQueue();
    expect(bloc.state.meetingNo, 'MINE');
    await bloc.close();
  });

  test('initial state and validity getters', () {
    final bloc = build();
    expect(bloc.state.status, ResolutionBookFormStatus.idle);
    expect(bloc.state.isEdit, isFalse);
    expect(bloc.state.formValid, isFalse);
    bloc.close();
    expect(_validState.formValid, isTrue);
    expect(const FormResolutionRow(decision: ' ').isValid, isFalse);
    expect(
        const FormResolutionRow(decision: 'x').copyWith(voteFor: 4).voteFor, 4);
  });

  group('initialize', () {
    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'create mode becomes ready without loading',
      build: build,
      act: (b) => b.add(const ResolutionBookFormInitialized()),
      expect: () => [
        predicate<ResolutionBookFormState>(
            (s) => s.status == ResolutionBookFormStatus.ready && !s.isEdit),
      ],
      verify: (_) => verifyNever(() => repo.getMeeting(any())),
    );

    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'edit mode loads and maps the meeting (null optionals become empty)',
      build: () {
        when(() => repo.getMeeting('m1')).thenAnswer((_) async => _meeting());
        return build();
      },
      act: (b) => b.add(const ResolutionBookFormInitialized(editId: 'm1')),
      expect: () => [
        predicate<ResolutionBookFormState>(
            (s) => s.status == ResolutionBookFormStatus.loading && s.isEdit),
        predicate<ResolutionBookFormState>((s) =>
            s.status == ResolutionBookFormStatus.ready &&
            s.editId == 'm1' &&
            s.meetingNo == '2026-01' &&
            s.time == '' &&
            s.summary == '' &&
            s.nextMeetingDate == '' &&
            s.meetingType == MeetingType.online &&
            s.status_ == MeetingStatus.scheduled &&
            // Decisions are not part of an edit: the server ignores them.
            s.resolutions.isEmpty &&
            s.loadedMeeting?.id == 'm1'),
      ],
    );

    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'edit mode load failure emits failure',
      build: () {
        when(() => repo.getMeeting(any()))
            .thenThrow(const ApiException(type: ApiExceptionType.network));
        return build();
      },
      act: (b) => b.add(const ResolutionBookFormInitialized(editId: 'm1')),
      expect: () => [
        predicate<ResolutionBookFormState>(
            (s) => s.status == ResolutionBookFormStatus.loading),
        predicate<ResolutionBookFormState>(
            (s) => s.status == ResolutionBookFormStatus.failure),
      ],
    );
  });

  group('suggested meeting number', () {
    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'applies an available suggestion',
      build: () {
        when(() => repo.suggestMeetingNo('2026-03-01')).thenAnswer((_) async =>
            const SuggestedMeetingNo(meetingNo: '2026-03', available: true));
        return build();
      },
      act: (b) =>
          b.add(const ResolutionBookFormSuggestedNoRequested('2026-03-01')),
      expect: () => [
        predicate<ResolutionBookFormState>((s) => s.meetingNo == '2026-03'),
      ],
    );

    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'ignores an unavailable suggestion',
      build: () {
        when(() => repo.suggestMeetingNo(any())).thenAnswer((_) async =>
            const SuggestedMeetingNo(meetingNo: '2026-03', available: false));
        return build();
      },
      act: (b) =>
          b.add(const ResolutionBookFormSuggestedNoRequested('2026-03-01')),
      expect: () => <ResolutionBookFormState>[],
    );

    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'swallows API failures',
      build: () {
        when(() => repo.suggestMeetingNo(any()))
            .thenThrow(const ApiException(type: ApiExceptionType.server));
        return build();
      },
      act: (b) =>
          b.add(const ResolutionBookFormSuggestedNoRequested('2026-03-01')),
      expect: () => <ResolutionBookFormState>[],
    );
  });

  group('field edits', () {
    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'ResolutionBookFormChanged updates only given fields and clears the error',
      build: build,
      seed: () =>
          const ResolutionBookFormState(chairperson: 'keep', submitError: 'x'),
      act: (b) => b.add(const ResolutionBookFormChanged(
        meetingNo: 'n',
        date: 'd',
        time: 't',
        meetingType: MeetingType.online,
        agenda: 'a',
        summary: 's',
        nextMeetingDate: 'nd',
        status: MeetingStatus.cancelled,
      )),
      expect: () => [
        predicate<ResolutionBookFormState>((s) =>
            s.meetingNo == 'n' &&
            s.date == 'd' &&
            s.time == 't' &&
            s.meetingType == MeetingType.online &&
            s.chairperson == 'keep' &&
            s.agenda == 'a' &&
            s.summary == 's' &&
            s.nextMeetingDate == 'nd' &&
            s.status_ == MeetingStatus.cancelled &&
            s.submitError == null),
      ],
    );

    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'adds, changes and removes resolution rows',
      build: build,
      act: (b) {
        b.add(const ResolutionBookFormResolutionAdded());
        b.add(const ResolutionBookFormResolutionAdded());
        b.add(const ResolutionBookFormResolutionChanged(
            1, FormResolutionRow(decision: 'second')));
        b.add(const ResolutionBookFormResolutionChanged(
            5, FormResolutionRow(decision: 'ignored')));
        b.add(const ResolutionBookFormResolutionRemoved(0));
      },
      expect: () => [
        predicate<ResolutionBookFormState>((s) => s.resolutions.length == 1),
        predicate<ResolutionBookFormState>((s) => s.resolutions.length == 2),
        predicate<ResolutionBookFormState>(
            (s) => s.resolutions[1].decision == 'second'),
        predicate<ResolutionBookFormState>((s) =>
            s.resolutions.length == 1 &&
            s.resolutions.single.decision == 'second'),
      ],
    );
  });

  group('submit', () {
    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'invalid form only marks submitAttempted',
      build: build,
      act: (b) => b.add(const ResolutionBookFormSubmitted()),
      expect: () => [
        predicate<ResolutionBookFormState>((s) => s.submitAttempted),
      ],
      verify: (_) => verifyNever(() => repo.createMeeting(any())),
    );

    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'create: trims and nulls empty optionals, then succeeds',
      build: () {
        when(() => repo.createMeeting(any()))
            .thenAnswer((_) async => _meeting());
        return build();
      },
      seed: () => _validState,
      act: (b) => b.add(const ResolutionBookFormSubmitted()),
      expect: () => [
        predicate<ResolutionBookFormState>((s) => s.submitAttempted),
        predicate<ResolutionBookFormState>(
            (s) => s.status == ResolutionBookFormStatus.submitting),
        // The saved meeting is remembered, so a failed upload repeats nothing.
        predicate<ResolutionBookFormState>((s) => s.createdMeetingId != null),
        predicate<ResolutionBookFormState>(
            (s) => s.status == ResolutionBookFormStatus.success),
      ],
      verify: (_) {
        final i = verify(() => repo.createMeeting(captureAny())).captured.single
            as MeetingCreateInput;
        expect(i.meetingNo, '2026-02');
        expect(i.time, isNull);
        expect(i.summary, isNull);
        expect(i.nextMeetingDate, isNull);
        expect(i.chairperson, 'Chair');
        expect(i.agenda, 'Agenda');
        expect(i.resolutions.single.decision, 'ok');
        expect(i.resolutions.single.task, 'do it');
        expect(i.resolutions.single.status, ResolutionStatus.pending);
        expect(i.attendance.map((a) => a.memberId), ['1', '2']);
        verifyNever(() => repo.updateMeeting(any(), any()));
      },
    );

    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'edit: calls updateMeeting with the edit id',
      build: () {
        when(() => repo.updateMeeting(any(), any()))
            .thenAnswer((_) async => _meeting());
        return build();
      },
      seed: () => _validState.copyWith(
          editId: 'm9', meetingNo: '', summary: ' sum ', nextMeetingDate: 'nd'),
      act: (b) => b.add(const ResolutionBookFormSubmitted()),
      verify: (b) {
        expect(b.state.status, ResolutionBookFormStatus.success);
        final i = verify(() => repo.updateMeeting('m9', captureAny()))
            .captured
            .single as MeetingCreateInput;
        expect(i.meetingNo, isNull);
        expect(i.summary, 'sum');
        expect(i.nextMeetingDate, 'nd');
        verifyNever(() => repo.createMeeting(any()));
      },
    );

    blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
      'a refusal is kept for the page to explain, and returns to ready',
      build: () {
        when(() => repo.createMeeting(any())).thenThrow(_business);
        return build();
      },
      seed: () => _validState,
      act: (b) => b.add(const ResolutionBookFormSubmitted()),
      verify: (b) {
        expect(b.state.status, ResolutionBookFormStatus.ready);
        expect(b.state.submitError, _business);
      },
    );

    for (final type in [
      ApiExceptionType.network,
      ApiExceptionType.validation,
      ApiExceptionType.server,
    ]) {
      blocTest<ResolutionBookFormBloc, ResolutionBookFormState>(
        '$type error is kept for the page to explain',
        build: () {
          when(() => repo.createMeeting(any()))
              .thenThrow(ApiException(type: type));
          return build();
        },
        seed: () => _validState,
        act: (b) => b.add(const ResolutionBookFormSubmitted()),
        verify: (b) {
          expect(b.state.status, ResolutionBookFormStatus.ready);
          expect(b.state.submitError, isA<ApiException>().having((e) => e.type, 'type', type));
        },
      );
    }
  });
}
