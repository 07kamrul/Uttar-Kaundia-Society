import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import type { PolygonGeometry } from '../models/plot-boundary.model';
import { PlotMapService } from './plot-map.service';

const MEMBER = `${environment.apiBaseUrl}/member`;
const ADMIN = `${environment.apiBaseUrl}/admin`;

const geometry: PolygonGeometry = {
  type: 'Polygon',
  coordinates: [
    [
      [90, 23],
      [90.1, 23],
      [90.1, 23.1],
      [90, 23],
    ],
  ],
};

const myApi = {
  id: 5,
  property_id: 8,
  has_pending: true,
  review_status: 'pending',
  status: 'pending',
  geometry,
  computed_area_sqm: 100.5,
  computed_area_shotangsho: 2.5,
  current_version: 2,
  review_note: null,
  live_review_status: 'approved',
  live_geometry: geometry,
  rs_dag: '12',
  cs_dag: '34',
  land_quantity: '5',
  warnings: ['overlap'],
};
const myModel = {
  id: 5,
  propertyId: 8,
  hasPending: true,
  reviewStatus: 'pending',
  geometry,
  computedAreaSqm: 100.5,
  computedAreaShotangsho: 2.5,
  currentVersion: 2,
  reviewNote: null,
  liveReviewStatus: 'approved',
  liveGeometry: geometry,
  rsDag: '12',
  csDag: '34',
  landQuantity: '5',
  warnings: ['overlap'],
};
const versionApi = {
  id: 1,
  version: 1,
  geometry,
  computed_area_sqm: 90,
  review_status: 'approved',
  status: 'approved',
  change_type: 'create',
  submitted_by_role: 'member',
  changed_by_member_id: 3,
  changed_by_admin_id: null,
  reviewed_at: '2026-05-01',
  review_note: 'ok',
  note: null,
  created_at: '2026-04-30',
};
const versionModel = {
  id: 1,
  version: 1,
  geometry,
  computedAreaSqm: 90,
  reviewStatus: 'approved',
  changeType: 'create',
  submittedByRole: 'member',
  changedByMemberId: 3,
  changedByAdminId: null,
  reviewedAt: '2026-05-01',
  reviewNote: 'ok',
  note: null,
  createdAt: '2026-04-30',
};
const adminApi = {
  id: 5,
  property_id: 8,
  status: 'pending',
  geometry,
  computed_area_sqm: 100.5,
  computed_area_shotangsho: 2.5,
  current_version: 2,
  live_version_id: 1,
  pending_version_id: 2,
  live_review_status: 'approved',
  pending_review_status: 'pending',
  is_disputed: false,
  review_note: null,
  is_deleted: false,
  deleted_reason: null,
  deleted_at: null,
  rs_dag: '12',
  cs_dag: '34',
  land_quantity: '5',
  khatian_no: 'K1',
  member_name: 'Rahim',
  member_mobile: '017',
  rs_plot_no: 'P1',
  rs_match_pct: 88,
};
const adminModel = {
  id: 5,
  propertyId: 8,
  status: 'pending',
  geometry,
  computedAreaSqm: 100.5,
  computedAreaShotangsho: 2.5,
  currentVersion: 2,
  liveVersionId: 1,
  pendingVersionId: 2,
  liveReviewStatus: 'approved',
  pendingReviewStatus: 'pending',
  isDisputed: false,
  reviewNote: null,
  isDeleted: false,
  deletedReason: null,
  deletedAt: null,
  rsDag: '12',
  csDag: '34',
  landQuantity: '5',
  khatianNo: 'K1',
  memberName: 'Rahim',
  memberMobile: '017',
  rsPlotNo: 'P1',
  rsMatchPct: 88,
};
const disputeApi = {
  id: 3,
  boundary_id: 5,
  other_boundary_id: 6,
  overlap_area_sqm: 12.5,
  note: 'n',
  status: 'open',
  resolution_note: null,
};
const disputeModel = {
  id: 3,
  boundaryId: 5,
  otherBoundaryId: 6,
  overlapAreaSqm: 12.5,
  note: 'n',
  status: 'open',
  resolutionNote: null,
};

describe('PlotMapService (member)', () => {
  let http: HttpTestingController;
  let service: PlotMapService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(PlotMapService);
  });
  afterEach(() => http.verify());

  it('listFeatures() sends bbox and maps the page', () => {
    let out: unknown;
    service.listFeatures('90,23,91,24').subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${MEMBER}/plot-map`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.get('bbox')).toBe('90,23,91,24');
    req.flush({
      disclaimer_en: 'en',
      disclaimer_bn: 'bn',
      count: 1,
      features: [
        {
          boundary_id: 5,
          property_id: 8,
          rs_dag: '12',
          cs_dag: null,
          review_status: 'approved',
          status: 'approved',
          is_mine: true,
          is_disputed: true,
          geometry,
        },
      ],
    });
    expect(out).toEqual({
      disclaimerEn: 'en',
      disclaimerBn: 'bn',
      count: 1,
      features: [
        {
          boundaryId: 5,
          propertyId: 8,
          rsDag: '12',
          csDag: null,
          reviewStatus: 'approved',
          isMine: true,
          isDisputed: true,
          geometry,
        },
      ],
    });
  });

  it('listFeatures() tolerates a missing features array', () => {
    let out: { features: unknown[] } = { features: [1] };
    service.listFeatures('b').subscribe((v) => (out = v));
    http
      .expectOne((r) => r.url === `${MEMBER}/plot-map`)
      .flush({ disclaimer_en: '', disclaimer_bn: '', count: 0 });
    expect(out.features).toEqual([]);
  });

  it('listFeatures() propagates a 400 error', () => {
    let err: { status?: number } = {};
    service.listFeatures('bad').subscribe({ error: (e) => (err = e) });
    http
      .expectOne((r) => r.url === `${MEMBER}/plot-map`)
      .flush({ detail: 'bbox' }, { status: 400, statusText: 'Bad' });
    expect(err.status).toBe(400);
  });

  it('getOwner() maps the owner', () => {
    let out: unknown;
    service.getOwner(5).subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/plot-map/5/owner`);
    expect(req.request.method).toBe('GET');
    req.flush({
      boundary_id: 5,
      owner_name: 'Rahim',
      mobile: null,
      contact_hidden: true,
      rs_dag: '12',
      cs_dag: null,
      land_quantity: '5',
      computed_area_sqm: 100,
      computed_area_shotangsho: 2,
      review_status: 'approved',
      status: 'approved',
      is_disputed: true,
    });
    expect(out).toEqual({
      boundaryId: 5,
      ownerName: 'Rahim',
      mobile: null,
      contactHidden: true,
      rsDag: '12',
      csDag: null,
      landQuantity: '5',
      computedAreaSqm: 100,
      computedAreaShotangsho: 2,
      reviewStatus: 'approved',
      isDisputed: true,
    });
  });

  it('getOwner() falls back to the legacy status alias and defaults is_disputed', () => {
    let out: { reviewStatus: string; isDisputed: boolean } = { reviewStatus: '', isDisputed: true };
    service.getOwner(5).subscribe((v) => (out = v));
    http.expectOne(`${MEMBER}/plot-map/5/owner`).flush({
      boundary_id: 5,
      owner_name: 'x',
      mobile: null,
      contact_hidden: false,
      rs_dag: null,
      cs_dag: null,
      land_quantity: null,
      computed_area_sqm: 0,
      computed_area_shotangsho: 0,
      status: 'rejected',
    });
    expect(out).toMatchObject({ reviewStatus: 'rejected', isDisputed: false });
  });

  it('listMine() maps rows', () => {
    let out: unknown;
    service.listMine().subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/plot-boundaries/mine`);
    expect(req.request.method).toBe('GET');
    req.flush([myApi]);
    expect(out).toEqual([myModel]);
  });

  it('my boundary mapping applies defaults for missing optional fields', () => {
    let out: Record<string, unknown>[] = [];
    const bare: Record<string, unknown> = { ...myApi };
    delete bare['has_pending'];
    delete bare['review_status'];
    delete bare['live_review_status'];
    delete bare['live_geometry'];
    delete bare['warnings'];
    service.listMine().subscribe((v) => (out = v as never));
    http.expectOne(`${MEMBER}/plot-boundaries/mine`).flush([bare]);
    expect(out[0]).toMatchObject({
      hasPending: false,
      reviewStatus: 'pending',
      liveReviewStatus: null,
      liveGeometry: null,
      warnings: [],
    });
  });

  it('create() POSTs property_id and geometry', () => {
    let out: unknown;
    service.create(8, geometry).subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/plot-boundaries`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ property_id: 8, geometry });
    req.flush(myApi);
    expect(out).toEqual(myModel);
  });

  it('create() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.create(8, geometry).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${MEMBER}/plot-boundaries`)
      .flush({ detail: 'dup' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('update() PUTs the geometry', () => {
    let out: unknown;
    service.update(5, geometry).subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/plot-boundaries/5`);
    expect(req.request.method).toBe('PUT');
    expect(req.request.body).toEqual({ geometry });
    req.flush(myApi);
    expect(out).toEqual(myModel);
  });

  it('withdraw() POSTs an empty body', () => {
    let out: unknown;
    service.withdraw(5).subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/plot-boundaries/5/withdraw`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush(myApi);
    expect(out).toEqual(myModel);
  });

  it('listVersions() maps versions', () => {
    let out: unknown;
    service.listVersions(5).subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/plot-boundaries/5/versions`);
    expect(req.request.method).toBe('GET');
    req.flush([versionApi]);
    expect(out).toEqual([versionModel]);
  });

  it('version mapping defaults role to member and nullable review fields', () => {
    let out: Record<string, unknown>[] = [];
    const bare: Record<string, unknown> = { ...versionApi };
    delete bare['submitted_by_role'];
    delete bare['reviewed_at'];
    delete bare['review_note'];
    delete bare['review_status'];
    service.listVersions(5).subscribe((v) => (out = v as never));
    http.expectOne(`${MEMBER}/plot-boundaries/5/versions`).flush([bare]);
    expect(out[0]).toMatchObject({
      submittedByRole: 'member',
      reviewedAt: null,
      reviewNote: null,
      reviewStatus: 'approved',
    });
  });

  it('report() POSTs the note and returns the response unchanged', () => {
    let out: unknown;
    service.report(5, 'wrong').subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/plot-boundaries/5/report`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ note: 'wrong' });
    req.flush({ received: true, dispute_id: 3 });
    expect(out).toEqual({ received: true, dispute_id: 3 });
  });
});

describe('PlotMapService (admin)', () => {
  let http: HttpTestingController;
  let service: PlotMapService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(PlotMapService);
  });
  afterEach(() => http.verify());

  it('adminList() sends no params by default and maps rows', () => {
    let out: unknown;
    service.adminList().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundaries`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush([adminApi]);
    expect(out).toEqual([adminModel]);
  });

  it('adminList() sends status, search and include_deleted', () => {
    service.adminList('pending', 'rahim', true).subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/plot-boundaries`);
    expect(req.request.params.get('status')).toBe('pending');
    expect(req.request.params.get('search')).toBe('rahim');
    expect(req.request.params.get('include_deleted')).toBe('true');
    req.flush([]);
  });

  it('admin boundary mapping defaults optional fields', () => {
    let out: Record<string, unknown>[] = [];
    const bare: Record<string, unknown> = { ...adminApi };
    for (const k of [
      'live_version_id',
      'pending_version_id',
      'live_review_status',
      'pending_review_status',
      'is_disputed',
      'is_deleted',
      'deleted_reason',
      'deleted_at',
      'rs_plot_no',
      'rs_match_pct',
    ]) {
      delete bare[k];
    }
    service.adminList().subscribe((v) => (out = v as never));
    http.expectOne(`${ADMIN}/plot-boundaries`).flush([bare]);
    expect(out[0]).toMatchObject({
      liveVersionId: null,
      pendingVersionId: null,
      liveReviewStatus: null,
      pendingReviewStatus: null,
      isDisputed: false,
      isDeleted: false,
      deletedReason: null,
      deletedAt: null,
      rsPlotNo: null,
      rsMatchPct: null,
    });
  });

  it('adminPendingCount() unwraps the count', () => {
    let out: unknown;
    service.adminPendingCount().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundaries/pending/count`);
    expect(req.request.method).toBe('GET');
    req.flush({ count: 7 });
    expect(out).toBe(7);
  });

  it('adminRsDagLayer() sends bbox and returns the collection unchanged', () => {
    let out: unknown;
    const fc = { type: 'FeatureCollection', features: [] };
    service.adminRsDagLayer('1,2,3,4').subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${ADMIN}/rs-dag-layer`);
    expect(req.request.params.get('bbox')).toBe('1,2,3,4');
    req.flush(fc);
    expect(out).toEqual(fc);
  });

  it('adminApprove() POSTs a note or null', () => {
    let out: unknown;
    service.adminApprove(2, 'fine').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundary-versions/2/approve`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ note: 'fine' });
    req.flush(adminApi);
    expect(out).toEqual(adminModel);

    service.adminApprove(2).subscribe();
    const second = http.expectOne(`${ADMIN}/plot-boundary-versions/2/approve`);
    expect(second.request.body).toEqual({ note: null });
    second.flush(adminApi);
  });

  it('adminReject() POSTs the note', () => {
    let out: unknown;
    service.adminReject(2, 'bad').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundary-versions/2/reject`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ note: 'bad' });
    req.flush(adminApi);
    expect(out).toEqual(adminModel);
  });

  it('adminReject() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.adminReject(2, 'x').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/plot-boundary-versions/2/reject`)
      .flush({ detail: 'state' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('adminCreate() POSTs member, property, geometry and overlap flag', () => {
    let out: unknown;
    service.adminCreate(3, 8, geometry).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundaries`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      member_id: 3,
      property_id: 8,
      geometry,
      confirm_overlap: false,
    });
    req.flush(adminApi);
    expect(out).toEqual(adminModel);

    service.adminCreate(3, 8, geometry, true).subscribe();
    const second = http.expectOne(`${ADMIN}/plot-boundaries`);
    expect(second.request.body).toMatchObject({ confirm_overlap: true });
    second.flush(adminApi);
  });

  it('adminEdit() PUTs geometry and overlap flag', () => {
    let out: unknown;
    service.adminEdit(5, geometry, true).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundaries/5`);
    expect(req.request.method).toBe('PUT');
    expect(req.request.body).toEqual({ geometry, confirm_overlap: true });
    req.flush(adminApi);
    expect(out).toEqual(adminModel);

    service.adminEdit(5, geometry).subscribe();
    const second = http.expectOne(`${ADMIN}/plot-boundaries/5`);
    expect(second.request.body).toEqual({ geometry, confirm_overlap: false });
    second.flush(adminApi);
  });

  it('adminDelete() sends DELETE with a reason body', () => {
    let out: unknown;
    service.adminDelete(5, 'dup').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundaries/5`);
    expect(req.request.method).toBe('DELETE');
    expect(req.request.body).toEqual({ reason: 'dup' });
    req.flush(adminApi);
    expect(out).toEqual(adminModel);
  });

  it('adminVersions() maps versions', () => {
    let out: unknown;
    service.adminVersions(5).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundaries/5/versions`);
    expect(req.request.method).toBe('GET');
    req.flush([versionApi]);
    expect(out).toEqual([versionModel]);
  });

  it('evidence() returns the payload unchanged', () => {
    let out: unknown;
    service.evidence(5).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/plot-boundaries/5/evidence`);
    expect(req.request.method).toBe('GET');
    req.flush({ any: 'thing' });
    expect(out).toEqual({ any: 'thing' });
  });

  it('listDisputes() sends no params by default and maps rows', () => {
    let out: unknown;
    service.listDisputes().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/boundary-disputes`);
    expect(req.request.params.keys()).toEqual([]);
    req.flush([disputeApi]);
    expect(out).toEqual([disputeModel]);
  });

  it('listDisputes(status) sends the status param', () => {
    service.listDisputes('open').subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/boundary-disputes`);
    expect(req.request.params.get('status')).toBe('open');
    req.flush([]);
  });

  it('resolveDispute() POSTs the resolution and dismiss flag', () => {
    let out: unknown;
    service.resolveDispute(3, 'settled', true).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/boundary-disputes/3/resolve`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ resolution_note: 'settled', dismiss: true });
    req.flush({ ...disputeApi, status: 'dismissed', resolution_note: 'settled' });
    expect(out).toEqual({ ...disputeModel, status: 'dismissed', resolutionNote: 'settled' });
  });

  it('resolveDispute() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service.resolveDispute(9, 'x', false).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/boundary-disputes/9/resolve`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });
});
