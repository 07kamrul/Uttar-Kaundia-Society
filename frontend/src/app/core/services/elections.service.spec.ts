import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { ElectionsService } from './elections.service';

const EL = `${environment.apiBaseUrl}/elections`;

const electionApi = {
  id: 1,
  title: 'EC 2026',
  nomination_start: '2026-01-01',
  nomination_end: '2026-01-10',
  voting_start: '2026-01-15',
  voting_end: '2026-01-16',
  status: 'draft',
  confirmed_at: null,
  created_at: '2025-12-01',
  eligible_voters: 120,
};
const electionModel = {
  id: 1,
  title: 'EC 2026',
  nominationStart: '2026-01-01',
  nominationEnd: '2026-01-10',
  votingStart: '2026-01-15',
  votingEnd: '2026-01-16',
  status: 'draft',
  confirmedAt: null,
  createdAt: '2025-12-01',
  eligibleVoters: 120,
};

describe('ElectionsService', () => {
  let http: HttpTestingController;
  let service: ElectionsService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(ElectionsService);
  });
  afterEach(() => http.verify());

  it('createElection() POSTs the snake_case dates and maps the election', () => {
    let out: unknown;
    service
      .createElection({
        title: 'EC 2026',
        nominationStart: '2026-01-01',
        nominationEnd: '2026-01-10',
        votingStart: '2026-01-15',
        votingEnd: '2026-01-16',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(EL);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      title: 'EC 2026',
      nomination_start: '2026-01-01',
      nomination_end: '2026-01-10',
      voting_start: '2026-01-15',
      voting_end: '2026-01-16',
    });
    req.flush(electionApi);
    expect(out).toEqual(electionModel);
  });

  it('createElection() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service
      .createElection({
        title: '',
        nominationStart: 'a',
        nominationEnd: 'b',
        votingStart: 'c',
        votingEnd: 'd',
      })
      .subscribe({ error: (e) => (err = e) });
    http.expectOne(EL).flush({ detail: 'bad' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });

  it('listElections() maps items and keeps today; eligible_voters defaults to null', () => {
    let out: { items: { eligibleVoters: unknown }[]; today: string } = { items: [], today: '' };
    const { eligible_voters: _drop, ...noVoters } = electionApi;
    service.listElections().subscribe((v) => (out = v as never));
    const req = http.expectOne(EL);
    expect(req.request.method).toBe('GET');
    req.flush({ items: [noVoters], today: '2026-01-05' });
    expect(out.today).toBe('2026-01-05');
    expect(out.items[0].eligibleVoters).toBeNull();
  });

  it.each([
    ['openNominations', 'open-nominations'],
    ['closeNominations', 'close-nominations'],
    ['openVoting', 'open-voting'],
    ['tabulate', 'tabulate'],
    ['confirmResults', 'confirm'],
    ['cancelElection', 'cancel'],
  ] as const)('%s() POSTs an empty body to /%s', (method, path) => {
    let out: unknown;
    service[method](1).subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/1/${path}`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush(electionApi);
    expect(out).toEqual(electionModel);
  });

  it('openVoting() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.openVoting(1).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${EL}/1/open-voting`)
      .flush({ detail: 'state' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('decideNomination() POSTs approved and maps the result', () => {
    let out: unknown;
    service.decideNomination(7, true).subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/nominations/7/decide`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ approved: true });
    req.flush({ id: 7, status: 'approved', post_key: 'president', member_id: 3 });
    expect(out).toEqual({ id: 7, status: 'approved', postKey: 'president', memberId: 3 });
  });

  it('adminDetail() maps nominations, counts and complaints', () => {
    let out: unknown;
    service.adminDetail(1).subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/1/admin`);
    expect(req.request.method).toBe('GET');
    req.flush({
      ...electionApi,
      nominations: [
        {
          id: 7,
          post_key: 'president',
          member_id: 3,
          member_name: 'Karim',
          status: 'pending',
          statement: 's',
          created_at: '2026-01-02',
        },
      ],
      counts: {
        president: {
          candidates: [
            { nomination_id: 7, member_id: 3, votes: 40, name: 'Karim' },
            { nomination_id: 8, member_id: 4, votes: 2 },
          ],
          votes_total: 42,
        },
      },
      complaints: [
        {
          id: 2,
          complainant_member_id: 5,
          against: 'x',
          subject: 'subj',
          details: 'det',
          status: 'submitted',
          resolution: null,
          created_at: '2026-01-03',
        },
      ],
    });
    expect(out).toEqual({
      ...electionModel,
      nominations: [
        {
          id: 7,
          postKey: 'president',
          memberId: 3,
          memberName: 'Karim',
          status: 'pending',
          statement: 's',
          createdAt: '2026-01-02',
        },
      ],
      counts: [
        {
          postKey: 'president',
          candidates: [
            { nominationId: 7, memberId: 3, votes: 40, name: 'Karim' },
            { nominationId: 8, memberId: 4, votes: 2, name: null },
          ],
          votesTotal: 42,
        },
      ],
      complaints: [
        {
          id: 2,
          complainantMemberId: 5,
          against: 'x',
          subject: 'subj',
          details: 'det',
          status: 'submitted',
          resolution: null,
          createdAt: '2026-01-03',
        },
      ],
    });
  });

  it('adminDetail() tolerates a bucket without candidates', () => {
    let out: { counts: { candidates: unknown[] }[] } = { counts: [] };
    service.adminDetail(1).subscribe((v) => (out = v as never));
    http.expectOne(`${EL}/1/admin`).flush({
      ...electionApi,
      nominations: [],
      counts: { vp: { votes_total: 0 } },
      complaints: [],
    });
    expect(out.counts[0].candidates).toEqual([]);
  });

  it('adminDetail() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service.adminDetail(9).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${EL}/9/admin`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('resultSheetPdf() GETs a blob', () => {
    let out: unknown;
    service.resultSheetPdf(1).subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/1/result-sheet.pdf`);
    expect(req.request.responseType).toBe('blob');
    const blob = new Blob(['x']);
    req.flush(blob);
    expect(out).toBe(blob);
  });

  it('decideComplaint() POSTs status and resolution and returns the response unchanged', () => {
    let out: unknown;
    service.decideComplaint(2, 'resolved', 'done').subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/complaints/2/decide`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ status: 'resolved', resolution: 'done' });
    req.flush({ id: 2, status: 'resolved' });
    expect(out).toEqual({ id: 2, status: 'resolved' });
  });

  it('myElection() maps voter-facing fields with candidates and results', () => {
    let out: unknown;
    service.myElection(1).subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/1/me`);
    expect(req.request.method).toBe('GET');
    req.flush({
      ...electionApi,
      today: '2026-01-15',
      eligible: true,
      eligibility_source: 'snapshot',
      my_nominations: [{ id: 7, post_key: 'president', status: 'approved' }],
      voted_posts: ['secretary'],
      candidates: [
        { post_key: 'president', candidates: [{ nomination_id: 7, member_id: 3, name: 'Karim' }] },
      ],
      results: {
        president: { candidates: [{ nomination_id: 7, member_id: 3, votes: 9 }], votes_total: 9 },
      },
    });
    expect(out).toEqual({
      ...electionModel,
      today: '2026-01-15',
      eligible: true,
      eligibilitySource: 'snapshot',
      myNominations: [{ id: 7, postKey: 'president', status: 'approved' }],
      votedPosts: ['secretary'],
      candidates: [
        { postKey: 'president', candidates: [{ nominationId: 7, memberId: 3, name: 'Karim' }] },
      ],
      results: [
        {
          postKey: 'president',
          candidates: [{ nominationId: 7, memberId: 3, votes: 9, name: null }],
          votesTotal: 9,
        },
      ],
    });
  });

  it('myElection() keeps null candidates and results', () => {
    let out: { candidates: unknown; results: unknown } = { candidates: 1, results: 1 };
    service.myElection(1).subscribe((v) => (out = v));
    http.expectOne(`${EL}/1/me`).flush({
      ...electionApi,
      today: 't',
      eligible: false,
      eligibility_source: 'live',
      my_nominations: [],
      voted_posts: [],
      candidates: null,
      results: null,
    });
    expect(out.candidates).toBeNull();
    expect(out.results).toBeNull();
  });

  it('nominateSelf() POSTs the statement, null when empty', () => {
    let out: unknown;
    service.nominateSelf(1, 'president', 'hello').subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/1/nominations`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ post_key: 'president', statement: 'hello' });
    req.flush({ id: 7, post_key: 'president', status: 'pending' });
    expect(out).toEqual({ id: 7, postKey: 'president', status: 'pending' });

    service.nominateSelf(1, 'vp', '').subscribe();
    const second = http.expectOne(`${EL}/1/nominations`);
    expect(second.request.body).toEqual({ post_key: 'vp', statement: null });
    second.flush({ id: 8, post_key: 'vp', status: 'pending' });
  });

  it('nominateSelf() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.nominateSelf(1, 'p', '').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${EL}/1/nominations`)
      .flush({ detail: 'dup' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('castVote() POSTs post_key and nomination_id', () => {
    let out: unknown;
    service.castVote(1, 'president', 7).subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/1/vote`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ post_key: 'president', nomination_id: 7 });
    req.flush({ voted: true, post_key: 'president' });
    expect(out).toEqual({ voted: true, postKey: 'president' });
  });

  it('castVote() propagates a 403 error', () => {
    let err: { status?: number } = {};
    service.castVote(1, 'p', 1).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${EL}/1/vote`)
      .flush({ detail: 'no' }, { status: 403, statusText: 'Forbidden' });
    expect(err.status).toBe(403);
  });

  it('fileComplaint() POSTs the complaint with against or null', () => {
    let out: unknown;
    service.fileComplaint(1, 's', 'd', 'someone').subscribe((v) => (out = v));
    const req = http.expectOne(`${EL}/1/complaints`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ subject: 's', details: 'd', against: 'someone' });
    req.flush({ id: 3, status: 'submitted' });
    expect(out).toEqual({ id: 3, status: 'submitted' });

    service.fileComplaint(1, 's', 'd').subscribe();
    const second = http.expectOne(`${EL}/1/complaints`);
    expect(second.request.body).toEqual({ subject: 's', details: 'd', against: null });
    second.flush({ id: 4, status: 'submitted' });
  });
});
