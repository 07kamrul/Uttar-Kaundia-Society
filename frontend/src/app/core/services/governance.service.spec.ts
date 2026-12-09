import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { Observable } from 'rxjs';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { GovernanceService } from './governance.service';

const BASE = environment.apiBaseUrl;

interface JsonCase {
  name: string;
  call: (s: GovernanceService) => Observable<unknown>;
  method: 'GET' | 'POST';
  path: string;
  body?: unknown;
}

const payload = { id: 1, marker: 'unchanged', nested: { a: [1, 2] } };

// JSON endpoints: verb, URL and body asserted, response returned unchanged.
const JSON_CASES: JsonCase[] = [
  { name: 'constants', call: (s) => s.constants(), method: 'GET', path: '/governance/constants' },
  {
    name: 'complaintConstants',
    call: (s) => s.complaintConstants(),
    method: 'GET',
    path: '/complaints/constants',
  },
  {
    name: 'serviceStandard',
    call: (s) => s.serviceStandard(),
    method: 'GET',
    path: '/governance/service-standard',
  },
  {
    name: 'myApplications',
    call: (s) => s.myApplications(),
    method: 'GET',
    path: '/member/membership-applications',
  },
  {
    name: 'submitApplication',
    call: (s) => s.submitApplication({ full_name: 'A', consent: true }),
    method: 'POST',
    path: '/member/membership-applications',
    body: { full_name: 'A', consent: true },
  },
  {
    name: 'adminApplication',
    call: (s) => s.adminApplication(4),
    method: 'GET',
    path: '/admin/membership-applications/4',
  },
  {
    name: 'startReview',
    call: (s) => s.startReview(4),
    method: 'POST',
    path: '/admin/membership-applications/4/start-review',
    body: {},
  },
  {
    name: 'approveApplication',
    call: (s) => s.approveApplication(4, 'general'),
    method: 'POST',
    path: '/admin/membership-applications/4/approve',
    body: { member_class: 'general' },
  },
  {
    name: 'rejectApplication',
    call: (s) => s.rejectApplication(4, 'incomplete'),
    method: 'POST',
    path: '/admin/membership-applications/4/reject',
    body: { reason: 'incomplete' },
  },
  { name: 'myWaivers', call: (s) => s.myWaivers(), method: 'GET', path: '/member/fee-waivers' },
  {
    name: 'applyWaiver',
    call: (s) => s.applyWaiver({ type: 'waiver', reason: 'r', months: 3 }),
    method: 'POST',
    path: '/member/fee-waivers',
    body: { type: 'waiver', reason: 'r', months: 3 },
  },
  {
    name: 'decideWaiver',
    call: (s) => s.decideWaiver(5, 'approved', 'ok'),
    method: 'POST',
    path: '/admin/fee-waivers/5/decide',
    body: { status: 'approved', note: 'ok' },
  },
  {
    name: 'myActions',
    call: (s) => s.myActions(),
    method: 'GET',
    path: '/member/membership-actions',
  },
  {
    name: 'respondToAction',
    call: (s) => s.respondToAction(6, 'my reply'),
    method: 'POST',
    path: '/member/membership-actions/6/response',
    body: { response: 'my reply' },
  },
  {
    name: 'suspensionNotice',
    call: (s) => s.suspensionNotice(7, 'arrears'),
    method: 'POST',
    path: '/admin/member-governance/7/suspension-notice',
    body: { reason: 'arrears' },
  },
  {
    name: 'suspendMember',
    call: (s) => s.suspendMember(7, 'arrears'),
    method: 'POST',
    path: '/admin/member-governance/7/suspend',
    body: { reason: 'arrears' },
  },
  {
    name: 'noticeAction',
    call: (s) => s.noticeAction(6),
    method: 'POST',
    path: '/admin/membership-actions/6/notice',
    body: {},
  },
  {
    name: 'decideAction',
    call: (s) => s.decideAction(6, 'terminate', true),
    method: 'POST',
    path: '/admin/membership-actions/6/decide',
    body: { decision: 'terminate', confirm_action: true },
  },
  {
    name: 'cancelAction',
    call: (s) => s.cancelAction(6),
    method: 'POST',
    path: '/admin/membership-actions/6/cancel',
    body: {},
  },
  { name: 'myAppeals', call: (s) => s.myAppeals(), method: 'GET', path: '/member/appeals' },
  {
    name: 'fileAppeal',
    call: (s) => s.fileAppeal({ membership_action_id: 6, grounds: 'g' }),
    method: 'POST',
    path: '/member/appeals',
    body: { membership_action_id: 6, grounds: 'g' },
  },
  {
    name: 'assignAppeal',
    call: (s) => s.assignAppeal(8, 2),
    method: 'POST',
    path: '/admin/appeals/8/assign',
    body: { reviewer_admin_id: 2 },
  },
  {
    name: 'decideAppeal',
    call: (s) => s.decideAppeal(8, 'upheld', 'reasons'),
    method: 'POST',
    path: '/admin/appeals/8/decide',
    body: { status: 'upheld', decision: 'reasons' },
  },
  {
    name: 'myCorrections',
    call: (s) => s.myCorrections(),
    method: 'GET',
    path: '/member/data-correction-requests',
  },
  {
    name: 'requestCorrection',
    call: (s) => s.requestCorrection({ field: 'mobile', requested_value: '017', reason: 'typo' }),
    method: 'POST',
    path: '/member/data-correction-requests',
    body: { field: 'mobile', requested_value: '017', reason: 'typo' },
  },
  {
    name: 'decideCorrection',
    call: (s) => s.decideCorrection(9, 'applied', 'done'),
    method: 'POST',
    path: '/admin/data-correction-requests/9/decide',
    body: { status: 'applied', admin_note: 'done' },
  },
  {
    name: 'membersArrears',
    call: (s) => s.membersArrears(),
    method: 'GET',
    path: '/admin/members-arrears',
  },
  {
    name: 'myDocuments',
    call: (s) => s.myDocuments(),
    method: 'GET',
    path: '/member/my-documents',
  },
  {
    name: 'createComplaint',
    call: (s) =>
      s.createComplaint({ category: 'c', subject: 's', details: 'd', accused_admin_id: 3 }),
    method: 'POST',
    path: '/member/complaints',
    body: { category: 'c', subject: 's', details: 'd', accused_admin_id: 3 },
  },
  {
    name: 'myComplaints',
    call: (s) => s.myComplaints(),
    method: 'GET',
    path: '/member/complaints',
  },
  {
    name: 'myComplaint',
    call: (s) => s.myComplaint(3),
    method: 'GET',
    path: '/member/complaints/3',
  },
  {
    name: 'adminComplaint',
    call: (s) => s.adminComplaint(3),
    method: 'GET',
    path: '/admin/complaints/3',
  },
  {
    name: 'acknowledgeComplaint',
    call: (s) => s.acknowledgeComplaint(3),
    method: 'POST',
    path: '/admin/complaints/3/acknowledge',
    body: {},
  },
  {
    name: 'assignComplaint',
    call: (s) => s.assignComplaint(3, 2),
    method: 'POST',
    path: '/admin/complaints/3/assign',
    body: { admin_id: 2 },
  },
  {
    name: 'updateComplaint',
    call: (s) => s.updateComplaint(3, 'progress'),
    method: 'POST',
    path: '/admin/complaints/3/update',
    body: { note: 'progress' },
  },
  {
    name: 'resolveComplaint',
    call: (s) => s.resolveComplaint(3, 'fixed'),
    method: 'POST',
    path: '/admin/complaints/3/resolve',
    body: { resolution_note: 'fixed' },
  },
  {
    name: 'closeComplaint',
    call: (s) => s.closeComplaint(3),
    method: 'POST',
    path: '/admin/complaints/3/close',
    body: {},
  },
];

interface ListCase {
  name: string;
  call: (s: GovernanceService, status?: string) => Observable<unknown>;
  path: string;
}

const LIST_CASES: ListCase[] = [
  {
    name: 'adminApplications',
    call: (s, st) => s.adminApplications(st),
    path: '/admin/membership-applications',
  },
  { name: 'adminWaivers', call: (s, st) => s.adminWaivers(st), path: '/admin/fee-waivers' },
  { name: 'adminActions', call: (s, st) => s.adminActions(st), path: '/admin/membership-actions' },
  { name: 'adminAppeals', call: (s, st) => s.adminAppeals(st), path: '/admin/appeals' },
  {
    name: 'adminCorrections',
    call: (s, st) => s.adminCorrections(st),
    path: '/admin/data-correction-requests',
  },
  { name: 'adminComplaints', call: (s, st) => s.adminComplaints(st), path: '/admin/complaints' },
];

const BLOB_CASES: {
  name: string;
  call: (s: GovernanceService) => Observable<Blob>;
  path: string;
}[] = [
  {
    name: 'applicationLetter',
    call: (s) => s.applicationLetter(4),
    path: '/admin/membership-applications/4/letter.pdf',
  },
  {
    name: 'landFormPdf',
    call: (s) => s.landFormPdf(3),
    path: '/member/complaints/3/land-form.pdf',
  },
  {
    name: 'complaintLetter',
    call: (s) => s.complaintLetter(3),
    path: '/admin/complaints/3/letter.pdf',
  },
];

describe('GovernanceService', () => {
  let http: HttpTestingController;
  let service: GovernanceService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(GovernanceService);
  });
  afterEach(() => http.verify());

  it.each(JSON_CASES)('$name() uses $method $path and returns the response unchanged', (c) => {
    let out: unknown;
    c.call(service).subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}${c.path}`);
    expect(req.request.method).toBe(c.method);
    if (c.method === 'POST') {
      expect(req.request.body).toEqual(c.body);
    }
    req.flush(payload);
    expect(out).toEqual(payload);
  });

  it.each(LIST_CASES)('$name() sends no params without a status', (c) => {
    let out: unknown;
    c.call(service).subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}${c.path}`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush([payload]);
    expect(out).toEqual([payload]);
  });

  it.each(LIST_CASES)('$name() sends status_filter when a status is given', (c) => {
    c.call(service, 'pending').subscribe();
    const req = http.expectOne((r) => r.url === `${BASE}${c.path}`);
    expect(req.request.params.get('status_filter')).toBe('pending');
    req.flush([]);
  });

  it.each(BLOB_CASES)('$name() GETs a blob', (c) => {
    let out: unknown;
    c.call(service).subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}${c.path}`);
    expect(req.request.method).toBe('GET');
    expect(req.request.responseType).toBe('blob');
    const blob = new Blob(['pdf']);
    req.flush(blob);
    expect(out).toBe(blob);
  });

  it('uploadApplicationDocuments() sends both documents as multipart', () => {
    const nid = new File(['n'], 'nid.png');
    const own = new File(['o'], 'own.pdf');
    service.uploadApplicationDocuments(4, nid, own).subscribe();
    const req = http.expectOne(`${BASE}/member/membership-applications/4/documents`);
    expect(req.request.method).toBe('POST');
    const fd = req.request.body as FormData;
    expect(fd.get('nid_document')).toBeInstanceOf(File);
    expect(fd.get('ownership_document')).toBeInstanceOf(File);
    req.flush({});
  });

  it('uploadApplicationDocuments() omits missing documents', () => {
    service.uploadApplicationDocuments(4, null, null).subscribe();
    const req = http.expectOne(`${BASE}/member/membership-applications/4/documents`);
    const fd = req.request.body as FormData;
    expect(fd.has('nid_document')).toBe(false);
    expect(fd.has('ownership_document')).toBe(false);
    req.flush({});
  });

  it('submitLandComplaint() posts JSON form_data plus evidence', () => {
    service.submitLandComplaint({ plot: '12' }, new File(['e'], 'e.jpg')).subscribe();
    const req = http.expectOne(`${BASE}/member/complaints/land-protection`);
    expect(req.request.method).toBe('POST');
    const fd = req.request.body as FormData;
    expect(fd.get('form_data')).toBe(JSON.stringify({ plot: '12' }));
    expect(fd.get('evidence')).toBeInstanceOf(File);
    req.flush({});
  });

  it('submitLandComplaint() omits evidence when null', () => {
    service.submitLandComplaint({}, null).subscribe();
    const req = http.expectOne(`${BASE}/member/complaints/land-protection`);
    expect((req.request.body as FormData).has('evidence')).toBe(false);
    req.flush({});
  });

  it('downloadDocument() prefixes the API base for relative paths', () => {
    let out: unknown;
    service.downloadDocument('/member/doc/1').subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}/member/doc/1`);
    expect(req.request.responseType).toBe('blob');
    const blob = new Blob(['x']);
    req.flush(blob);
    expect(out).toBe(blob);
  });

  it('downloadDocument() leaves a /api-prefixed path untouched', () => {
    service.downloadDocument('/api/member/doc/2').subscribe();
    const req = http.expectOne('/api/member/doc/2');
    expect(req.request.method).toBe('GET');
    req.flush(new Blob(['x']));
  });

  it('propagates a 403 error from a POST endpoint', () => {
    let err: { status?: number } = {};
    service.approveApplication(1, 'general').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${BASE}/admin/membership-applications/1/approve`)
      .flush({ detail: 'no' }, { status: 403, statusText: 'Forbidden' });
    expect(err.status).toBe(403);
  });

  it('propagates a 404 error from a GET endpoint', () => {
    let err: { status?: number } = {};
    service.myComplaint(99).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${BASE}/member/complaints/99`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('propagates a 422 error from a multipart endpoint', () => {
    let err: { status?: number } = {};
    service.submitLandComplaint({}, null).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${BASE}/member/complaints/land-protection`)
      .flush({ detail: 'bad' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });
});
