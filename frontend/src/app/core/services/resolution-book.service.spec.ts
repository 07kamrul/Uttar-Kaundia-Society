import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import {
  ResolutionBookService,
  attendanceStatusLabel,
  councilTypeLabel,
  formatFileSize,
  formatRbDate,
  formatRbTime,
  localizeDigits,
  meetingStatusLabel,
  meetingTypeLabel,
  recordingTypeLabel,
  resolutionStatusLabel,
  voteModeLabel,
} from './resolution-book.service';

const RB = `${environment.apiBaseUrl}/resolution-book`;

const memberApi = { id: 4, full_name: 'Karim', member_id: 'M-4' };
const resolutionApi = {
  id: 11,
  meeting_id: 1,
  resolution_no: 1,
  decision: 'Approve budget',
  vote_for: 5,
  vote_against: 1,
  vote_neutral: 0,
  assigned_to: memberApi,
  task: 't',
  due_date: '2026-09-01',
  status: 'pending',
  vote_mode: 'open',
  casting_vote: 'for',
  casting_note: 'n',
  open_choices: [{ member: memberApi, choice: 'for' }],
  updated_at: '2026-08-01',
};
const resolutionModel = {
  id: 11,
  meetingId: 1,
  resolutionNo: 1,
  decision: 'Approve budget',
  voteFor: 5,
  voteAgainst: 1,
  voteNeutral: 0,
  assignedTo: { id: 4, fullName: 'Karim', memberId: 'M-4' },
  task: 't',
  dueDate: '2026-09-01',
  status: 'pending',
  voteMode: 'open',
  castingVote: 'for',
  castingNote: 'n',
  openChoices: [{ member: { id: 4, fullName: 'Karim', memberId: 'M-4' }, choice: 'for' }],
  updatedAt: '2026-08-01',
};
const listApi = {
  id: 1,
  meeting_no: 'M-2026-01',
  date: '2026-08-01',
  time: '10:00',
  meeting_type: 'offline',
  chairperson: 'Chair',
  next_meeting_date: null,
  status: 'completed',
  council_type: 'agm',
  notice_published_at: '2026-07-01',
  scheduled_start_at: '2026-08-01T10:00:00',
  quorum_present: 6,
  quorum_required: 5,
  quorum_acknowledged: true,
  resolution_count: 1,
  attendance_present: 6,
  attendance_total: 8,
  attendance_percent: 75,
};
const listModel = {
  id: 1,
  meetingNo: 'M-2026-01',
  date: '2026-08-01',
  time: '10:00',
  meetingType: 'offline',
  chairperson: 'Chair',
  nextMeetingDate: null,
  status: 'completed',
  councilType: 'agm',
  noticePublishedAt: '2026-07-01',
  scheduledStartAt: '2026-08-01T10:00:00',
  quorumPresent: 6,
  quorumRequired: 5,
  quorumAcknowledged: true,
  resolutionCount: 1,
  attendancePresent: 6,
  attendanceTotal: 8,
  attendancePercent: 75,
};
const recordingApi = {
  id: 2,
  meeting_id: 1,
  original_name: 'a.mp3',
  file_type: 'audio',
  file_size: 2048,
  uploaded_by: 'admin',
  uploaded_at: '2026-08-02',
};
const recordingModel = {
  id: 2,
  meetingId: 1,
  originalName: 'a.mp3',
  fileType: 'audio',
  fileSize: 2048,
  uploadedBy: 'admin',
  uploadedAt: '2026-08-02',
};
const detailApi = {
  ...listApi,
  agenda: 'ag',
  summary: 'sm',
  created_by: 'admin',
  casting_vote_used: true,
  updated_at: '2026-08-03',
  resolutions: [resolutionApi],
  attendance: [{ member: memberApi, status: 'present' }],
  recordings: [recordingApi],
};
const detailModel = {
  ...listModel,
  agenda: 'ag',
  summary: 'sm',
  createdBy: 'admin',
  castingVoteUsed: true,
  updatedAt: '2026-08-03',
  resolutions: [resolutionModel],
  attendance: [{ member: { id: 4, fullName: 'Karim', memberId: 'M-4' }, status: 'present' }],
  recordings: [recordingModel],
};

describe('ResolutionBookService', () => {
  let http: HttpTestingController;
  let service: ResolutionBookService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(ResolutionBookService);
  });
  afterEach(() => http.verify());

  it('listMeetings() sends only non-empty params and maps the page', () => {
    let out: unknown;
    service
      .listMeetings({ q: 'x', meeting_type: '', date_from: undefined, limit: 10, offset: 0 })
      .subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${RB}/meetings`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.get('q')).toBe('x');
    expect(req.request.params.get('limit')).toBe('10');
    expect(req.request.params.get('offset')).toBe('0');
    expect(req.request.params.has('meeting_type')).toBe(false);
    expect(req.request.params.has('date_from')).toBe(false);
    req.flush({ total: 1, items: [listApi] });
    expect(out).toEqual({ total: 1, items: [listModel] });
  });

  it('listMeetings() applies list-item defaults for missing optional fields', () => {
    let out: { items: Record<string, unknown>[] } = { items: [] };
    const sparse: Record<string, unknown> = { ...listApi };
    delete sparse['council_type'];
    delete sparse['notice_published_at'];
    delete sparse['scheduled_start_at'];
    delete sparse['quorum_present'];
    delete sparse['quorum_required'];
    delete sparse['quorum_acknowledged'];
    service.listMeetings({}).subscribe((v) => (out = v as never));
    http.expectOne(`${RB}/meetings`).flush({ total: 1, items: [sparse] });
    expect(out.items[0]).toMatchObject({
      councilType: 'executive',
      noticePublishedAt: null,
      scheduledStartAt: null,
      quorumPresent: null,
      quorumRequired: null,
      quorumAcknowledged: false,
    });
  });

  it('listMeetings() propagates a 500 error', () => {
    let err: { status?: number } = {};
    service.listMeetings({}).subscribe({ error: (e) => (err = e) });
    http.expectOne(`${RB}/meetings`).flush({ detail: 'x' }, { status: 500, statusText: 'Err' });
    expect(err.status).toBe(500);
  });

  it('search() maps matched resolutions per meeting', () => {
    let out: unknown;
    service
      .search({
        q: 'budget',
        meeting_type: 'offline',
        date_from: '2026-01-01',
        date_to: '2026-12-31',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${RB}/search`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.get('q')).toBe('budget');
    expect(req.request.params.get('meeting_type')).toBe('offline');
    expect(req.request.params.get('date_from')).toBe('2026-01-01');
    expect(req.request.params.get('date_to')).toBe('2026-12-31');
    req.flush({ total: 1, items: [listApi], matched_resolutions: { '1': [resolutionApi] } });
    expect(out).toEqual({
      total: 1,
      items: [listModel],
      matchedResolutions: { '1': [resolutionModel] },
    });
  });

  it('search() tolerates a missing matched_resolutions map', () => {
    let out: { matchedResolutions: unknown } = { matchedResolutions: null };
    service.search({}).subscribe((v) => (out = v));
    http.expectOne(`${RB}/search`).flush({ total: 0, items: [] });
    expect(out.matchedResolutions).toEqual({});
  });

  it('summary() maps the dashboard', () => {
    let out: unknown;
    service.summary().subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/summary`);
    expect(req.request.method).toBe('GET');
    req.flush({
      total_meetings: 9,
      meetings_this_year: 3,
      average_attendance_percent: 80.5,
      open_action_items: 2,
      upcoming_meeting_date: '2026-09-01',
      recent_meetings: [listApi],
    });
    expect(out).toEqual({
      totalMeetings: 9,
      meetingsThisYear: 3,
      averageAttendancePercent: 80.5,
      openActionItems: 2,
      upcomingMeetingDate: '2026-09-01',
      recentMeetings: [listModel],
    });
  });

  it('suggestMeetingNo() sends for_date and maps the response', () => {
    let out: unknown;
    service.suggestMeetingNo('2026-08-01').subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${RB}/meetings/suggest-no`);
    expect(req.request.params.get('for_date')).toBe('2026-08-01');
    req.flush({ meeting_no: 'M-9', available: true });
    expect(out).toEqual({ meetingNo: 'M-9', available: true });
  });

  it('getMeeting() maps the full detail including children', () => {
    let out: unknown;
    service.getMeeting(1).subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/meetings/1`);
    expect(req.request.method).toBe('GET');
    req.flush(detailApi);
    expect(out).toEqual(detailModel);
  });

  it('getMeeting() defaults casting_vote_used and null vote fields', () => {
    let out: { castingVoteUsed: boolean; resolutions: Record<string, unknown>[] } = {
      castingVoteUsed: true,
      resolutions: [],
    };
    const bareResolution = { ...resolutionApi } as Record<string, unknown>;
    delete bareResolution['vote_mode'];
    delete bareResolution['casting_vote'];
    delete bareResolution['casting_note'];
    bareResolution['open_choices'] = null;
    bareResolution['assigned_to'] = null;
    const detail: Record<string, unknown> = { ...detailApi, resolutions: [bareResolution] };
    delete detail['casting_vote_used'];
    service.getMeeting(1).subscribe((v) => (out = v as never));
    http.expectOne(`${RB}/meetings/1`).flush(detail);
    expect(out.castingVoteUsed).toBe(false);
    expect(out.resolutions[0]).toMatchObject({
      voteMode: null,
      castingVote: null,
      castingNote: null,
      openChoices: null,
      assignedTo: null,
    });
  });

  it('getMeeting() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service.getMeeting(99).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${RB}/meetings/99`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('createMeeting() POSTs the full snake_case body', () => {
    let out: unknown;
    service
      .createMeeting({
        meetingNo: 'M-1',
        date: '2026-08-01',
        time: '10:00',
        meetingType: 'online',
        chairperson: 'Chair',
        chairpersonMemberId: 4,
        agenda: 'ag',
        summary: 'sm',
        nextMeetingDate: '2026-09-01',
        status: 'scheduled',
        councilType: 'emergency',
        scheduledStartAt: '2026-08-01T10:00:00',
        acknowledgeNoQuorum: true,
        resolutions: [
          {
            decision: 'd',
            voteFor: 3,
            voteAgainst: 1,
            voteNeutral: 2,
            assignedToMemberId: 4,
            task: 't',
            dueDate: '2026-09-01',
            status: 'in_progress',
            voteMode: 'secret',
            castingVote: 'against',
            castingNote: 'cn',
          },
        ],
        attendance: [{ memberId: 4, status: 'present' }],
        notify: false,
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/meetings`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      meeting_no: 'M-1',
      date: '2026-08-01',
      time: '10:00',
      meeting_type: 'online',
      chairperson: 'Chair',
      chairperson_member_id: 4,
      agenda: 'ag',
      summary: 'sm',
      next_meeting_date: '2026-09-01',
      status: 'scheduled',
      council_type: 'emergency',
      scheduled_start_at: '2026-08-01T10:00:00',
      acknowledge_no_quorum: true,
      resolutions: [
        {
          decision: 'd',
          vote_for: 3,
          vote_against: 1,
          vote_neutral: 2,
          assigned_to_member_id: 4,
          task: 't',
          due_date: '2026-09-01',
          status: 'in_progress',
          vote_mode: 'secret',
          casting_vote: 'against',
          casting_note: 'cn',
        },
      ],
      attendance: [{ member_id: 4, status: 'present' }],
      notify: false,
    });
    req.flush(detailApi);
    expect(out).toEqual(detailModel);
  });

  it('createMeeting() applies defaults for omitted optional fields', () => {
    service
      .createMeeting({
        date: '2026-08-01',
        meetingType: 'offline',
        chairperson: 'C',
        agenda: 'a',
        resolutions: [{ decision: 'd', voteFor: 1, voteAgainst: 0, voteNeutral: 0 }],
        attendance: [],
      })
      .subscribe();
    const req = http.expectOne(`${RB}/meetings`);
    expect(req.request.body).toMatchObject({
      meeting_no: null,
      time: null,
      chairperson_member_id: null,
      summary: null,
      next_meeting_date: null,
      status: 'completed',
      council_type: 'executive',
      scheduled_start_at: null,
      acknowledge_no_quorum: false,
      notify: true,
      resolutions: [
        {
          assigned_to_member_id: null,
          task: null,
          due_date: null,
          status: 'pending',
          vote_mode: null,
          casting_vote: null,
          casting_note: null,
        },
      ],
    });
    req.flush(detailApi);
  });

  it('createMeeting() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service
      .createMeeting({
        date: 'd',
        meetingType: 'offline',
        chairperson: 'c',
        agenda: 'a',
        resolutions: [],
        attendance: [],
      })
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${RB}/meetings`)
      .flush({ detail: 'dup' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('updateMeeting() PUTs the changes unchanged', () => {
    let out: unknown;
    service.updateMeeting(1, { agenda: 'new', status: 'cancelled' }).subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/meetings/1`);
    expect(req.request.method).toBe('PUT');
    expect(req.request.body).toEqual({ agenda: 'new', status: 'cancelled' });
    req.flush(detailApi);
    expect(out).toEqual(detailModel);
  });

  it('bulkAttendance() POSTs entries in snake_case', () => {
    let out: unknown;
    service
      .bulkAttendance(1, [
        { memberId: 4, status: 'absent' },
        { memberId: 5, status: 'present' },
      ])
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/meetings/1/attendance`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      entries: [
        { member_id: 4, status: 'absent' },
        { member_id: 5, status: 'present' },
      ],
    });
    req.flush(detailApi);
    expect(out).toEqual(detailModel);
  });

  it('addResolution() POSTs the resolution body with defaults', () => {
    let out: unknown;
    service
      .addResolution(1, { decision: 'd', voteFor: 1, voteAgainst: 2, voteNeutral: 3 })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/meetings/1/resolutions`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      decision: 'd',
      vote_for: 1,
      vote_against: 2,
      vote_neutral: 3,
      assigned_to_member_id: null,
      task: null,
      due_date: null,
      status: 'pending',
    });
    req.flush(detailApi);
    expect(out).toEqual(detailModel);
  });

  it('addResolution() passes provided optional fields', () => {
    service
      .addResolution(1, {
        decision: 'd',
        voteFor: 1,
        voteAgainst: 0,
        voteNeutral: 0,
        assignedToMemberId: 7,
        task: 't',
        dueDate: '2026-10-01',
        status: 'done',
      })
      .subscribe();
    const req = http.expectOne(`${RB}/meetings/1/resolutions`);
    expect(req.request.body).toMatchObject({
      assigned_to_member_id: 7,
      task: 't',
      due_date: '2026-10-01',
      status: 'done',
    });
    req.flush(detailApi);
  });

  it('updateResolution() PUTs only provided fields and unwraps the resolution', () => {
    let out: unknown;
    service
      .updateResolution(11, {
        status: 'done',
        task: '',
        dueDate: '',
        assignedToMemberId: 0,
        voteMode: 'open',
        castingVote: 'none',
        castingNote: '',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/resolutions/11`);
    expect(req.request.method).toBe('PUT');
    expect(req.request.body).toEqual({
      status: 'done',
      task: null,
      due_date: null,
      assigned_to_member_id: null,
      vote_mode: 'open',
      casting_vote: 'none',
      casting_note: null,
    });
    req.flush({ resolution: resolutionApi });
    expect(out).toEqual(resolutionModel);
  });

  it('updateResolution() with no changes sends an empty body', () => {
    service.updateResolution(11, {}).subscribe();
    const req = http.expectOne(`${RB}/resolutions/11`);
    expect(req.request.body).toEqual({});
    req.flush({ resolution: resolutionApi });
  });

  it('updateResolution() keeps real values for task, due date and assignee', () => {
    service
      .updateResolution(11, {
        task: 'x',
        dueDate: '2026-11-01',
        assignedToMemberId: 3,
        castingNote: 'cn',
      })
      .subscribe();
    const req = http.expectOne(`${RB}/resolutions/11`);
    expect(req.request.body).toEqual({
      task: 'x',
      due_date: '2026-11-01',
      assigned_to_member_id: 3,
      casting_note: 'cn',
    });
    req.flush({ resolution: resolutionApi });
  });

  it('publishNotice() POSTs the override flag', () => {
    let out: unknown;
    service.publishNotice(1, true).subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/meetings/1/publish-notice`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ override: true });
    req.flush(detailApi);
    expect(out).toEqual(detailModel);
  });

  it('publishNotice() propagates a 409 short-notice error', () => {
    let err: { status?: number } = {};
    service.publishNotice(1, false).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${RB}/meetings/1/publish-notice`)
      .flush({ detail: 'short' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('completeMeeting() POSTs acknowledge_no_quorum', () => {
    let out: unknown;
    service.completeMeeting(1, true).subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/meetings/1/complete`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ acknowledge_no_quorum: true });
    req.flush(detailApi);
    expect(out).toEqual(detailModel);
  });

  it('completeMeeting() propagates a 409 no-quorum error', () => {
    let err: { status?: number } = {};
    service.completeMeeting(1, false).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${RB}/meetings/1/complete`)
      .flush({ detail: 'nq' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('recordOpenChoices() POSTs entries in snake_case', () => {
    let out: unknown;
    service.recordOpenChoices(11, [{ memberId: 4, choice: 'against' }]).subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/resolutions/11/choices`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ entries: [{ member_id: 4, choice: 'against' }] });
    req.flush(detailApi);
    expect(out).toEqual(detailModel);
  });

  it('uploadRecording() posts multipart with the file field and maps the recording', () => {
    let out: unknown;
    const file = new File(['x'], 'a.mp3', { type: 'audio/mpeg' });
    service.uploadRecording(1, file).subscribe((v) => (out = v));
    const req = http.expectOne(`${RB}/meetings/1/recordings`);
    expect(req.request.method).toBe('POST');
    expect((req.request.body as FormData).get('file')).toBeInstanceOf(File);
    req.flush(recordingApi);
    expect(out).toEqual(recordingModel);
  });

  it('uploadRecording() propagates a 413 error', () => {
    let err: { status?: number } = {};
    service.uploadRecording(1, new File(['x'], 'a.mp3')).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${RB}/meetings/1/recordings`)
      .flush({ detail: 'big' }, { status: 413, statusText: 'Too Large' });
    expect(err.status).toBe(413);
  });

  it('downloadRecording() and downloadPdf() GET blobs', () => {
    let rec: unknown;
    let pdf: unknown;
    service.downloadRecording(2).subscribe((v) => (rec = v));
    const r1 = http.expectOne(`${RB}/recordings/2/download`);
    expect(r1.request.method).toBe('GET');
    expect(r1.request.responseType).toBe('blob');
    const b1 = new Blob(['a']);
    r1.flush(b1);
    expect(rec).toBe(b1);

    service.downloadPdf(1).subscribe((v) => (pdf = v));
    const r2 = http.expectOne(`${RB}/meetings/1/export.pdf`);
    expect(r2.request.responseType).toBe('blob');
    const b2 = new Blob(['b']);
    r2.flush(b2);
    expect(pdf).toBe(b2);
  });
});

describe('resolution-book display helpers', () => {
  it('localizeDigits converts to Bangla digits only for bn', () => {
    expect(localizeDigits(2026, 'bn')).toBe('২০২৬');
    expect(localizeDigits('a1', 'en')).toBe('a1');
  });

  it('formatRbDate handles empty, invalid, date-only and ISO values', () => {
    expect(formatRbDate(null, 'en')).toBe('');
    expect(formatRbDate('garbage', 'en')).toBe('');
    expect(formatRbDate('2026-08-01', 'en')).toContain('2026');
    expect(formatRbDate('2026-08-01T10:00:00', 'bn')).not.toBe('');
  });

  it('formatRbTime returns the value or an empty string', () => {
    expect(formatRbTime('10:30')).toBe('10:30');
    expect(formatRbTime(null)).toBe('');
  });

  it('meetingTypeLabel is bilingual', () => {
    expect(meetingTypeLabel('online', 'bn')).toBe('অনলাইন');
    expect(meetingTypeLabel('offline', 'bn')).toBe('অফলাইন');
    expect(meetingTypeLabel('online', 'en')).toBe('Online');
    expect(meetingTypeLabel('offline', 'en')).toBe('Offline');
  });

  it('councilTypeLabel is bilingual', () => {
    expect(councilTypeLabel('agm', 'bn')).toBe('বার্ষিক সাধারণ সভা');
    expect(councilTypeLabel('emergency', 'en')).toBe('Emergency');
  });

  it('voteModeLabel handles null, open and secret', () => {
    expect(voteModeLabel(null, 'bn')).toBe('সাধারণ');
    expect(voteModeLabel(null, 'en')).toBe('Plain');
    expect(voteModeLabel('open', 'bn')).toBe('প্রকাশ্য');
    expect(voteModeLabel('secret', 'bn')).toBe('গোপন');
    expect(voteModeLabel('open', 'en')).toBe('Open');
    expect(voteModeLabel('secret', 'en')).toBe('Secret');
  });

  it('status labels are bilingual', () => {
    expect(meetingStatusLabel('scheduled', 'bn')).toBe('নির্ধারিত');
    expect(meetingStatusLabel('cancelled', 'en')).toBe('Cancelled');
    expect(resolutionStatusLabel('in_progress', 'bn')).toBe('চলমান');
    expect(resolutionStatusLabel('done', 'en')).toBe('Done');
    expect(attendanceStatusLabel('present', 'bn')).toBe('উপস্থিত');
    expect(attendanceStatusLabel('absent', 'bn')).toBe('অনুপস্থিত');
    expect(attendanceStatusLabel('present', 'en')).toBe('Present');
    expect(attendanceStatusLabel('absent', 'en')).toBe('Absent');
  });

  it('recordingTypeLabel is bilingual', () => {
    expect(recordingTypeLabel('chat_log', 'bn')).toBe('চ্যাট লগ');
    expect(recordingTypeLabel('screenshot', 'en')).toBe('Screenshot');
  });

  it('formatFileSize picks the unit and localizes digits', () => {
    expect(formatFileSize(512, 'en')).toBe('512 B');
    expect(formatFileSize(2048, 'en')).toBe('2 KB');
    expect(formatFileSize(1536, 'en')).toBe('1.5 KB');
    expect(formatFileSize(5 * 1024 * 1024, 'en')).toBe('5 MB');
    expect(formatFileSize(10, 'bn')).toBe('১০ বাইট');
  });
});
