import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { RegistersService } from './registers.service';

const ADMIN = `${environment.apiBaseUrl}/admin`;
const MEMBER = `${environment.apiBaseUrl}/member`;

const assetApi = {
  id: 1,
  asset_code: 'A-001',
  name: 'Chair',
  description: 'Steel',
  category: 'furniture',
  acquisition_date: '2026-01-02',
  value: '1500.50',
  condition: 'good',
  location: 'Hall',
  notes: null,
  is_active: true,
  created_at: '2026-01-03',
};
const assetModel = {
  id: 1,
  assetCode: 'A-001',
  name: 'Chair',
  description: 'Steel',
  category: 'furniture',
  acquisitionDate: '2026-01-02',
  value: 1500.5,
  condition: 'good',
  location: 'Hall',
  notes: null,
  isActive: true,
  createdAt: '2026-01-03',
};
const activityApi = {
  id: 7,
  activity_date: '2026-02-01',
  title: 'Training',
  activity_type: 'training',
  participants_count: 12,
  participant_notes: 'n',
  outcome: 'ok',
  organizer: 'Org',
  notes: null,
  created_at: '2026-02-02',
};
const activityModel = {
  id: 7,
  activityDate: '2026-02-01',
  title: 'Training',
  activityType: 'training',
  participantsCount: 12,
  participantNotes: 'n',
  outcome: 'ok',
  organizer: 'Org',
  notes: null,
  createdAt: '2026-02-02',
};

describe('RegistersService', () => {
  let http: HttpTestingController;
  let service: RegistersService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(RegistersService);
  });
  afterEach(() => http.verify());

  it('assets() GETs with no params by default and maps rows', () => {
    let out: unknown;
    service.assets().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/assets`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush([assetApi]);
    expect(out).toEqual([assetModel]);
  });

  it('assets() sends include_inactive and search params', () => {
    service.assets({ includeInactive: true, search: 'chair' }).subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/assets`);
    expect(req.request.params.get('include_inactive')).toBe('true');
    expect(req.request.params.get('search')).toBe('chair');
    req.flush([]);
  });

  it('createAsset() POSTs snake_case body and maps the response', () => {
    let out: unknown;
    service
      .createAsset({
        name: 'Chair',
        description: 'Steel',
        category: 'furniture',
        acquisitionDate: '2026-01-02',
        value: 1500.5,
        condition: 'good',
        location: 'Hall',
        notes: null,
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/assets`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      name: 'Chair',
      description: 'Steel',
      category: 'furniture',
      acquisition_date: '2026-01-02',
      value: 1500.5,
      condition: 'good',
      location: 'Hall',
      notes: null,
    });
    req.flush(assetApi);
    expect(out).toEqual(assetModel);
  });

  it('createAsset() omits undefined optional fields', () => {
    service
      .createAsset({ name: 'x', category: 'c', acquisitionDate: 'd', value: 1, condition: 'fair' })
      .subscribe();
    const req = http.expectOne(`${ADMIN}/assets`);
    expect(Object.keys(req.request.body as object).sort()).toEqual([
      'acquisition_date',
      'category',
      'condition',
      'name',
      'value',
    ]);
    req.flush(assetApi);
  });

  it('createAsset() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service
      .createAsset({ name: '', category: 'c', acquisitionDate: 'd', value: 1, condition: 'fair' })
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/assets`)
      .flush({ detail: 'bad' }, { status: 422, statusText: 'Unprocessable' });
    expect(err.status).toBe(422);
  });

  it('updateAsset() PATCHes only the changed fields plus is_active', () => {
    let out: unknown;
    service
      .updateAsset(3, { name: 'New', isActive: false, location: undefined })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/assets/3`);
    expect(req.request.method).toBe('PATCH');
    expect(req.request.body).toEqual({ name: 'New', is_active: false });
    req.flush(assetApi);
    expect(out).toEqual(assetModel);
  });

  it('updateAsset() maps null-able fields to null', () => {
    service.updateAsset(3, { description: null, location: null, notes: null }).subscribe();
    const req = http.expectOne(`${ADMIN}/assets/3`);
    expect(req.request.body).toEqual({ description: null, location: null, notes: null });
    req.flush(assetApi);
  });

  it('updateAsset() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service.updateAsset(9, { name: 'x' }).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/assets/9`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('deactivateAsset() sends DELETE with a reason body', () => {
    service.deactivateAsset(4, 'lost').subscribe();
    const req = http.expectOne(`${ADMIN}/assets/4`);
    expect(req.request.method).toBe('DELETE');
    expect(req.request.body).toEqual({ reason: 'lost' });
    req.flush(null);
  });

  it('downloadRegisterPdf() GETs a blob', () => {
    let out: unknown;
    service.downloadRegisterPdf().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/assets/register.pdf`);
    expect(req.request.method).toBe('GET');
    expect(req.request.responseType).toBe('blob');
    const blob = new Blob(['pdf']);
    req.flush(blob);
    expect(out).toBe(blob);
  });

  it('activities() sends no params by default and maps rows', () => {
    let out: unknown;
    service.activities().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/welfare-activities`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush([activityApi]);
    expect(out).toEqual([activityModel]);
  });

  it('activities() sends filter params', () => {
    service
      .activities({ activityType: 'welfare', dateFrom: '2026-01-01', dateTo: '2026-02-01' })
      .subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/welfare-activities`);
    expect(req.request.params.get('activity_type')).toBe('welfare');
    expect(req.request.params.get('date_from')).toBe('2026-01-01');
    expect(req.request.params.get('date_to')).toBe('2026-02-01');
    req.flush([]);
  });

  it('createActivity() POSTs the snake_case body', () => {
    let out: unknown;
    service
      .createActivity({
        activityDate: '2026-02-01',
        title: 'Training',
        activityType: 'training',
        participantsCount: 12,
        participantNotes: 'n',
        outcome: 'ok',
        organizer: 'Org',
        notes: null,
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/welfare-activities`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      activity_date: '2026-02-01',
      title: 'Training',
      activity_type: 'training',
      participants_count: 12,
      participant_notes: 'n',
      outcome: 'ok',
      organizer: 'Org',
      notes: null,
    });
    req.flush(activityApi);
    expect(out).toEqual(activityModel);
  });

  it('createActivity() propagates a 400 error', () => {
    let err: { status?: number } = {};
    service
      .createActivity({
        activityDate: 'd',
        title: 't',
        activityType: 'other',
        participantsCount: 0,
      })
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/welfare-activities`)
      .flush({ detail: 'x' }, { status: 400, statusText: 'Bad' });
    expect(err.status).toBe(400);
  });

  it('updateActivity() PATCHes only provided fields, nulling nullable ones', () => {
    let out: unknown;
    service.updateActivity(7, { title: 'T2', outcome: null }).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/welfare-activities/7`);
    expect(req.request.method).toBe('PATCH');
    expect(req.request.body).toEqual({ title: 'T2', outcome: null });
    req.flush(activityApi);
    expect(out).toEqual(activityModel);
  });

  it('deleteActivity() sends DELETE', () => {
    service.deleteActivity(7).subscribe();
    const req = http.expectOne(`${ADMIN}/welfare-activities/7`);
    expect(req.request.method).toBe('DELETE');
    req.flush(null);
  });

  it('downloadActivitiesPdf() GETs a blob', () => {
    service.downloadActivitiesPdf().subscribe();
    const req = http.expectOne(`${ADMIN}/welfare-activities/list.pdf`);
    expect(req.request.method).toBe('GET');
    expect(req.request.responseType).toBe('blob');
    req.flush(new Blob(['x']));
  });

  it('memberActivities() defaults limit to 20', () => {
    let out: unknown;
    service.memberActivities().subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${MEMBER}/welfare-activities`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.get('limit')).toBe('20');
    req.flush([activityApi]);
    expect(out).toEqual([activityModel]);
  });

  it('memberActivities() honours a custom limit', () => {
    service.memberActivities(5).subscribe();
    const req = http.expectOne((r) => r.url === `${MEMBER}/welfare-activities`);
    expect(req.request.params.get('limit')).toBe('5');
    req.flush([]);
  });
});
