import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import {
  RoadmapService,
  currentTimeframeIndex,
  formatRoadmapDate,
  localizeDigits,
  timeframeName,
  timeframeWindow,
  toRoadmap,
  type Roadmap,
  type RoadmapApi,
  type RoadmapTimeframe,
} from './roadmap.service';

const BASE = environment.apiBaseUrl;
const ADMIN = `${BASE}/admin/roadmap`;

const itemApi = {
  id: 3,
  timeframe_id: 1,
  text: 'Build road',
  status: 'in_progress',
  target_date: '2026-12-01',
  owner: 'Committee',
  note: 'n',
  sort_order: 2,
  completed_at: null,
  updated_at: '2026-03-01',
};
const itemModel = {
  id: 3,
  timeframeId: 1,
  text: 'Build road',
  status: 'in_progress',
  targetDate: '2026-12-01',
  owner: 'Committee',
  note: 'n',
  sortOrder: 2,
  completedAt: null,
  updatedAt: '2026-03-01',
};
const roadmapApi: RoadmapApi = {
  last_updated: '2026-03-02',
  totals: { total: 4, done: 1, in_progress: 2, planned: 1, percent: 25 },
  timeframes: [
    {
      id: 1,
      key: 'short',
      name_bn: 'স্বল্প',
      name_en: 'Short',
      target_window_bn: '০-৬ মাস',
      target_window_en: '0-6 months',
      sort_order: 1,
      total: 4,
      done: 1,
      in_progress: 2,
      planned: 1,
      percent: 25,
      items: [itemApi as never],
    },
  ],
};
const roadmapModel = {
  lastUpdated: '2026-03-02',
  totals: { total: 4, done: 1, inProgress: 2, planned: 1, percent: 25 },
  timeframes: [
    {
      id: 1,
      key: 'short',
      nameBn: 'স্বল্প',
      nameEn: 'Short',
      windowBn: '০-৬ মাস',
      windowEn: '0-6 months',
      sortOrder: 1,
      total: 4,
      done: 1,
      inProgress: 2,
      planned: 1,
      percent: 25,
      items: [itemModel],
    },
  ],
};

describe('RoadmapService', () => {
  let http: HttpTestingController;
  let service: RoadmapService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(RoadmapService);
  });
  afterEach(() => http.verify());

  it('getRoadmap() GETs and maps the roadmap', () => {
    let out: unknown;
    service.getRoadmap().subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}/roadmap`);
    expect(req.request.method).toBe('GET');
    req.flush(roadmapApi);
    expect(out).toEqual(roadmapModel);
  });

  it('getRoadmap() propagates a 500 error', () => {
    let err: { status?: number } = {};
    service.getRoadmap().subscribe({ error: (e) => (err = e) });
    http.expectOne(`${BASE}/roadmap`).flush({ detail: 'x' }, { status: 500, statusText: 'Err' });
    expect(err.status).toBe(500);
  });

  it('toRoadmap() maps directly', () => {
    expect(toRoadmap(roadmapApi)).toEqual(roadmapModel);
  });

  it('downloadPdf() GETs a blob', () => {
    let out: unknown;
    service.downloadPdf().subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}/roadmap/export.pdf`);
    expect(req.request.responseType).toBe('blob');
    const blob = new Blob(['x']);
    req.flush(blob);
    expect(out).toBe(blob);
  });

  it('createItem() POSTs the full snake_case body', () => {
    let out: unknown;
    service
      .createItem({
        timeframeId: 1,
        text: 'Build',
        status: 'done',
        targetDate: '2026-12-01',
        owner: 'C',
        note: 'n',
        notify: false,
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/items`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      timeframe_id: 1,
      text: 'Build',
      status: 'done',
      target_date: '2026-12-01',
      owner: 'C',
      note: 'n',
      notify: false,
    });
    req.flush(roadmapApi);
    expect(out).toEqual(roadmapModel);
  });

  it('createItem() applies defaults and nulls blank optionals', () => {
    service
      .createItem({ timeframeId: 2, text: 't', targetDate: '', owner: '', note: null })
      .subscribe();
    const req = http.expectOne(`${ADMIN}/items`);
    expect(req.request.body).toEqual({
      timeframe_id: 2,
      text: 't',
      status: 'planned',
      target_date: null,
      owner: null,
      note: null,
      notify: true,
    });
    req.flush(roadmapApi);
  });

  it('createItem() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service.createItem({ timeframeId: 1, text: '' }).subscribe({ error: (e) => (err = e) });
    http.expectOne(`${ADMIN}/items`).flush({ detail: 'x' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });

  it('updateItem() PUTs only provided fields, nulling blank ones', () => {
    let out: unknown;
    service
      .updateItem(3, { timeframeId: 2, text: 'New', targetDate: '', owner: '', note: '' })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/items/3`);
    expect(req.request.method).toBe('PUT');
    expect(req.request.body).toEqual({
      timeframe_id: 2,
      text: 'New',
      target_date: null,
      owner: null,
      note: null,
    });
    req.flush(roadmapApi);
    expect(out).toEqual(roadmapModel);
  });

  it('updateItem() keeps real values and sends an empty body for no changes', () => {
    service.updateItem(3, { targetDate: '2027-01-01', owner: 'O', note: 'N' }).subscribe();
    const first = http.expectOne(`${ADMIN}/items/3`);
    expect(first.request.body).toEqual({ target_date: '2027-01-01', owner: 'O', note: 'N' });
    first.flush(roadmapApi);

    service.updateItem(3, {}).subscribe();
    const second = http.expectOne(`${ADMIN}/items/3`);
    expect(second.request.body).toEqual({});
    second.flush(roadmapApi);
  });

  it('setStatus() POSTs status and notify (default true)', () => {
    let out: unknown;
    service.setStatus(3, 'done').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/items/3/status`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ status: 'done', notify: true });
    req.flush(roadmapApi);
    expect(out).toEqual(roadmapModel);

    service.setStatus(3, 'planned', false).subscribe();
    const second = http.expectOne(`${ADMIN}/items/3/status`);
    expect(second.request.body).toEqual({ status: 'planned', notify: false });
    second.flush(roadmapApi);
  });

  it('deleteItem() sends DELETE and maps the roadmap', () => {
    let out: unknown;
    service.deleteItem(3).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/items/3`);
    expect(req.request.method).toBe('DELETE');
    req.flush(roadmapApi);
    expect(out).toEqual(roadmapModel);
  });

  it('deleteItem() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service.deleteItem(99).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/items/99`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('reorder() POSTs timeframe_id and item_ids', () => {
    let out: unknown;
    service.reorder(1, [3, 2, 1]).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/reorder`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ timeframe_id: 1, item_ids: [3, 2, 1] });
    req.flush(roadmapApi);
    expect(out).toEqual(roadmapModel);
  });

  it('archive() POSTs a null body with only_done as a query param', () => {
    let out: unknown;
    service.archive(true).subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${ADMIN}/archive`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toBeNull();
    expect(req.request.params.get('only_done')).toBe('true');
    req.flush({ archived: 5 });
    expect(out).toEqual({ archived: 5 });

    service.archive(false).subscribe();
    const second = http.expectOne((r) => r.url === `${ADMIN}/archive`);
    expect(second.request.params.get('only_done')).toBe('false');
    second.flush({ archived: 0 });
  });

  it('getArchive() maps archived cycles', () => {
    let out: unknown;
    service.getArchive().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/archive`);
    expect(req.request.method).toBe('GET');
    req.flush([{ archived_at: '2026-06-01', total: 2, done: 1, items: [itemApi] }]);
    expect(out).toEqual([{ archivedAt: '2026-06-01', total: 2, done: 1, items: [itemModel] }]);
  });
});

describe('roadmap helpers', () => {
  const tf = (over: Partial<RoadmapTimeframe>): RoadmapTimeframe =>
    ({
      ...roadmapModel.timeframes[0],
      ...over,
    }) as RoadmapTimeframe;

  it('localizeDigits() converts digits only for bn', () => {
    expect(localizeDigits(2026, 'bn')).toBe('২০২৬');
    expect(localizeDigits('12', 'en')).toBe('12');
  });

  it('formatRoadmapDate() handles empty, invalid and valid dates', () => {
    expect(formatRoadmapDate(null, 'en')).toBe('');
    expect(formatRoadmapDate('nope', 'bn')).toBe('');
    expect(formatRoadmapDate('2026-08-01', 'en')).toContain('2026');
    expect(formatRoadmapDate('2026-08-01T10:00:00', 'bn')).not.toBe('');
  });

  it('timeframeName() and timeframeWindow() pick the language', () => {
    const t = tf({});
    expect(timeframeName(t, 'bn')).toBe('স্বল্প');
    expect(timeframeName(t, 'en')).toBe('Short');
    expect(timeframeWindow(t, 'bn')).toBe('০-৬ মাস');
    expect(timeframeWindow(t, 'en')).toBe('0-6 months');
  });

  it('currentTimeframeIndex() finds the first unfinished non-empty timeframe', () => {
    const roadmap = {
      ...roadmapModel,
      timeframes: [tf({ total: 0, done: 0 }), tf({ total: 3, done: 3 }), tf({ total: 3, done: 1 })],
    } as Roadmap;
    expect(currentTimeframeIndex(roadmap)).toBe(2);
  });

  it('currentTimeframeIndex() falls back to the last timeframe, or 0 when none', () => {
    const allDone = {
      ...roadmapModel,
      timeframes: [tf({ total: 1, done: 1 }), tf({ total: 2, done: 2 })],
    } as Roadmap;
    expect(currentTimeframeIndex(allDone)).toBe(1);
    expect(currentTimeframeIndex({ ...roadmapModel, timeframes: [] } as Roadmap)).toBe(0);
  });
});
