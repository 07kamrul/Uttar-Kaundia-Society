import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { FundControlsService } from './fund-controls.service';

const ADMIN = `${environment.apiBaseUrl}/admin/fund-controls`;
const MEMBER = `${environment.apiBaseUrl}/member`;

const settingsApi = {
  expense_two_person_threshold: '50000.00',
  threshold_is_default: true,
  income_sources: [{ key: 'donation', bn: 'দান', en: 'Donation', requires_justification: true }],
};
const settingsModel = {
  expenseTwoPersonThreshold: 50000,
  thresholdIsDefault: true,
  incomeSources: settingsApi.income_sources,
};
const signatoryApi = {
  id: 1,
  member_id: 2,
  member_name: 'Rahim',
  member_display_id: 'M-2',
  committee_term_id: 3,
  committee_post_bn: 'সভাপতি',
  bank_name: 'Bank',
  branch: 'Main',
  account_name: 'Society',
  account_number_masked: '****1234',
  authority_scope: 'all',
  valid_from: '2026-01-01',
  valid_to: null,
  is_active: true,
};
const signatoryModel = {
  id: 1,
  memberId: 2,
  memberName: 'Rahim',
  memberDisplayId: 'M-2',
  committeeTermId: 3,
  committeePostBn: 'সভাপতি',
  bankName: 'Bank',
  branch: 'Main',
  accountName: 'Society',
  accountNumberMasked: '****1234',
  authorityScope: 'all',
  validFrom: '2026-01-01',
  validTo: null,
  isActive: true,
};
const auditApi = {
  id: 5,
  fiscal_year: '2025-26',
  report_date: '2026-07-01',
  summary_text: 's',
  has_file: true,
  original_name: 'a.pdf',
  published_notice_id: null,
  published_at: null,
  created_at: '2026-07-02',
};
const auditModel = {
  id: 5,
  fiscalYear: '2025-26',
  reportDate: '2026-07-01',
  summaryText: 's',
  hasFile: true,
  originalName: 'a.pdf',
  publishedNoticeId: null,
  publishedAt: null,
  createdAt: '2026-07-02',
};
const welfareApi = {
  id: 9,
  request_no: 'W-9',
  member_id: 2,
  member_name: 'Rahim',
  member_display_id: 'M-2',
  request_type: 'medical',
  amount_requested: '2000.00',
  reason: 'r',
  status: 'approved',
  committee_reason: 'ok',
  approved_amount: '1500.00',
  decided_at: '2026-08-01',
  disbursed_at: null,
  transaction_id: null,
  created_at: '2026-07-30',
};
const welfareModel = {
  id: 9,
  requestNo: 'W-9',
  memberId: 2,
  memberName: 'Rahim',
  memberDisplayId: 'M-2',
  requestType: 'medical',
  amountRequested: 2000,
  reason: 'r',
  status: 'approved',
  committeeReason: 'ok',
  approvedAmount: 1500,
  decidedAt: '2026-08-01',
  disbursedAt: null,
  transactionId: null,
  createdAt: '2026-07-30',
};

describe('FundControlsService', () => {
  let http: HttpTestingController;
  let service: FundControlsService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(FundControlsService);
  });
  afterEach(() => http.verify());

  it('settings() GETs and converts the threshold to a number', () => {
    let out: unknown;
    service.settings().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/settings`);
    expect(req.request.method).toBe('GET');
    req.flush(settingsApi);
    expect(out).toEqual(settingsModel);
  });

  it('updateThreshold() PUTs the threshold and maps the response', () => {
    let out: unknown;
    service.updateThreshold(75000).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/settings`);
    expect(req.request.method).toBe('PUT');
    expect(req.request.body).toEqual({ expense_two_person_threshold: 75000 });
    req.flush({
      ...settingsApi,
      expense_two_person_threshold: '75000',
      threshold_is_default: false,
    });
    expect(out).toEqual({
      ...settingsModel,
      expenseTwoPersonThreshold: 75000,
      thresholdIsDefault: false,
    });
  });

  it('updateThreshold() propagates a 403 error', () => {
    let err: { status?: number } = {};
    service.updateThreshold(1).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/settings`)
      .flush({ detail: 'no' }, { status: 403, statusText: 'Forbidden' });
    expect(err.status).toBe(403);
  });

  it('signatories() sends no params by default', () => {
    let out: unknown;
    service.signatories().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/signatories`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush([signatoryApi]);
    expect(out).toEqual([signatoryModel]);
  });

  it('signatories(true) sends include_inactive', () => {
    service.signatories(true).subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/signatories`);
    expect(req.request.params.get('include_inactive')).toBe('true');
    req.flush([]);
  });

  it('createSignatory() POSTs the snake_case body with null defaults', () => {
    let out: unknown;
    service
      .createSignatory({
        memberId: 2,
        bankName: 'Bank',
        branch: 'Main',
        accountName: 'Society',
        accountNumberLast4: '1234',
        validFrom: '2026-01-01',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/signatories`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      member_id: 2,
      committee_term_id: null,
      bank_name: 'Bank',
      branch: 'Main',
      account_name: 'Society',
      account_number_last4: '1234',
      authority_scope: null,
      valid_from: '2026-01-01',
      valid_to: null,
    });
    req.flush(signatoryApi);
    expect(out).toEqual(signatoryModel);
  });

  it('createSignatory() passes optional fields through', () => {
    service
      .createSignatory({
        memberId: 2,
        committeeTermId: 3,
        bankName: 'B',
        branch: 'b',
        accountName: 'a',
        accountNumberLast4: '0000',
        authorityScope: 'x',
        validFrom: '2026-01-01',
        validTo: '2027-01-01',
      })
      .subscribe();
    const req = http.expectOne(`${ADMIN}/signatories`);
    expect(req.request.body).toMatchObject({
      committee_term_id: 3,
      authority_scope: 'x',
      valid_to: '2027-01-01',
    });
    req.flush(signatoryApi);
  });

  it('createSignatory() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service
      .createSignatory({
        memberId: 1,
        bankName: '',
        branch: '',
        accountName: '',
        accountNumberLast4: 'x',
        validFrom: 'd',
      })
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/signatories`)
      .flush({ detail: 'x' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });

  it('updateSignatory() sends every changed field in snake_case', () => {
    let out: unknown;
    service
      .updateSignatory(1, {
        committeeTermId: null,
        bankName: 'B2',
        branch: 'br',
        accountName: 'an',
        accountNumberLast4: '9999',
        authorityScope: null,
        validFrom: '2026-02-01',
        validTo: null,
        isActive: false,
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/signatories/1`);
    expect(req.request.method).toBe('PATCH');
    expect(req.request.body).toEqual({
      committee_term_id: null,
      bank_name: 'B2',
      branch: 'br',
      account_name: 'an',
      account_number_last4: '9999',
      authority_scope: null,
      valid_from: '2026-02-01',
      valid_to: null,
      is_active: false,
    });
    req.flush(signatoryApi);
    expect(out).toEqual(signatoryModel);
  });

  it('updateSignatory() with no changes sends an empty body', () => {
    service.updateSignatory(1, {}).subscribe();
    const req = http.expectOne(`${ADMIN}/signatories/1`);
    expect(req.request.body).toEqual({});
    req.flush(signatoryApi);
  });

  it('deactivateSignatory() sends DELETE with a reason', () => {
    service.deactivateSignatory(1, 'left').subscribe();
    const req = http.expectOne(`${ADMIN}/signatories/1`);
    expect(req.request.method).toBe('DELETE');
    expect(req.request.body).toEqual({ reason: 'left' });
    req.flush(null);
  });

  it('downloadBankLetter() GETs a blob', () => {
    let out: unknown;
    service.downloadBankLetter().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/signatories/bank-letter.pdf`);
    expect(req.request.responseType).toBe('blob');
    const blob = new Blob(['x']);
    req.flush(blob);
    expect(out).toBe(blob);
  });

  it('auditReports() maps rows', () => {
    let out: unknown;
    service.auditReports().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/audit-reports`);
    expect(req.request.method).toBe('GET');
    req.flush([auditApi]);
    expect(out).toEqual([auditModel]);
  });

  it('uploadAuditReport() posts multipart with summary text', () => {
    let out: unknown;
    const file = new File(['x'], 'a.pdf', { type: 'application/pdf' });
    service.uploadAuditReport(file, '2025-26', '2026-07-01', 'sum').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/audit-reports`);
    expect(req.request.method).toBe('POST');
    const fd = req.request.body as FormData;
    expect(fd.get('file')).toBeInstanceOf(File);
    expect(fd.get('fiscal_year')).toBe('2025-26');
    expect(fd.get('report_date')).toBe('2026-07-01');
    expect(fd.get('summary_text')).toBe('sum');
    req.flush(auditApi);
    expect(out).toEqual(auditModel);
  });

  it('uploadAuditReport() omits summary_text when not provided', () => {
    service.uploadAuditReport(new File(['x'], 'a.pdf'), '2025-26', '2026-07-01').subscribe();
    const req = http.expectOne(`${ADMIN}/audit-reports`);
    expect((req.request.body as FormData).has('summary_text')).toBe(false);
    req.flush(auditApi);
  });

  it('uploadAuditReport() propagates a 413 error', () => {
    let err: { status?: number } = {};
    service
      .uploadAuditReport(new File(['x'], 'a.pdf'), 'fy', 'd')
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/audit-reports`)
      .flush({ detail: 'big' }, { status: 413, statusText: 'Too Large' });
    expect(err.status).toBe(413);
  });

  it('updateAuditSummary() PATCHes the summary', () => {
    let out: unknown;
    service.updateAuditSummary(5, 'new').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/audit-reports/5/summary`);
    expect(req.request.method).toBe('PATCH');
    expect(req.request.body).toEqual({ summary_text: 'new' });
    req.flush(auditApi);
    expect(out).toEqual(auditModel);
  });

  it('publishAuditReport() POSTs an empty body', () => {
    let out: unknown;
    service.publishAuditReport(5).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/audit-reports/5/publish`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush(auditApi);
    expect(out).toEqual(auditModel);
  });

  it('publishAuditReport() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.publishAuditReport(5).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/audit-reports/5/publish`)
      .flush({ detail: 'dup' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('auditReminder() maps the reminder shape', () => {
    let out: unknown;
    service.auditReminder().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/audit-reminder`);
    expect(req.request.method).toBe('GET');
    req.flush({
      fiscal_year: '2025-26',
      current_fy_report_exists: false,
      reminder_window_active: true,
    });
    expect(out).toEqual({
      fiscalYear: '2025-26',
      currentFyReportExists: false,
      reminderWindowActive: true,
    });
  });

  it('downloadAuditFile() GETs a blob', () => {
    service.downloadAuditFile(5).subscribe();
    const req = http.expectOne(`${ADMIN}/audit-reports/5/file`);
    expect(req.request.responseType).toBe('blob');
    req.flush(new Blob(['x']));
  });

  it('memberAuditReports() reads the member endpoint', () => {
    let out: unknown;
    service.memberAuditReports().subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/fund-controls/audit-reports`);
    expect(req.request.method).toBe('GET');
    req.flush([auditApi]);
    expect(out).toEqual([auditModel]);
  });

  it('downloadMemberAuditFile() GETs a blob', () => {
    service.downloadMemberAuditFile(5).subscribe();
    const req = http.expectOne(`${MEMBER}/fund-controls/audit-reports/5/file`);
    expect(req.request.responseType).toBe('blob');
    req.flush(new Blob(['x']));
  });

  it('welfareRequests() sends no params without a status and converts amounts', () => {
    let out: unknown;
    service.welfareRequests().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/welfare-requests`);
    expect(req.request.params.keys()).toEqual([]);
    req.flush([welfareApi]);
    expect(out).toEqual([welfareModel]);
  });

  it('welfareRequests(status) sends the status param', () => {
    service.welfareRequests('submitted').subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/welfare-requests`);
    expect(req.request.params.get('status')).toBe('submitted');
    req.flush([]);
  });

  it('welfare mapping keeps a null approved_amount as null', () => {
    let out: { approvedAmount: number | null }[] = [];
    service.welfareRequests().subscribe((v) => (out = v));
    http.expectOne(`${ADMIN}/welfare-requests`).flush([{ ...welfareApi, approved_amount: null }]);
    expect(out[0].approvedAmount).toBeNull();
  });

  it('startWelfareReview() POSTs an empty body', () => {
    let out: unknown;
    service.startWelfareReview(9).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/welfare-requests/9/start-review`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush(welfareApi);
    expect(out).toEqual(welfareModel);
  });

  it('decideWelfareRequest() sends decision, reason and approved amount', () => {
    service.decideWelfareRequest(9, 'approved', 'ok', 1500).subscribe();
    const req = http.expectOne(`${ADMIN}/welfare-requests/9/decide`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      decision: 'approved',
      committee_reason: 'ok',
      approved_amount: 1500,
    });
    req.flush(welfareApi);
  });

  it('decideWelfareRequest() defaults approved_amount to null', () => {
    service.decideWelfareRequest(9, 'rejected', 'no').subscribe();
    const req = http.expectOne(`${ADMIN}/welfare-requests/9/decide`);
    expect(req.request.body).toEqual({
      decision: 'rejected',
      committee_reason: 'no',
      approved_amount: null,
    });
    req.flush(welfareApi);
  });

  it('decideWelfareRequest() propagates a 400 error', () => {
    let err: { status?: number } = {};
    service.decideWelfareRequest(9, 'approved', 'x').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/welfare-requests/9/decide`)
      .flush({ detail: 'x' }, { status: 400, statusText: 'Bad' });
    expect(err.status).toBe(400);
  });

  it('disburseWelfareRequest() sends transaction_id or null', () => {
    service.disburseWelfareRequest(9, 44).subscribe();
    const first = http.expectOne(`${ADMIN}/welfare-requests/9/disburse`);
    expect(first.request.method).toBe('POST');
    expect(first.request.body).toEqual({ transaction_id: 44 });
    first.flush(welfareApi);

    service.disburseWelfareRequest(9).subscribe();
    const second = http.expectOne(`${ADMIN}/welfare-requests/9/disburse`);
    expect(second.request.body).toEqual({ transaction_id: null });
    second.flush(welfareApi);
  });

  it('myWelfareRequests() reads the member list', () => {
    let out: unknown;
    service.myWelfareRequests().subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/welfare-fund/requests`);
    expect(req.request.method).toBe('GET');
    req.flush([welfareApi]);
    expect(out).toEqual([welfareModel]);
  });

  it('applyForWelfareFund() POSTs the application', () => {
    let out: unknown;
    service.applyForWelfareFund('medical', 2000, 'r').subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/welfare-fund/requests`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      request_type: 'medical',
      amount_requested: 2000,
      reason: 'r',
    });
    req.flush(welfareApi);
    expect(out).toEqual(welfareModel);
  });

  it('applyForWelfareFund() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service.applyForWelfareFund('other', 0, '').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${MEMBER}/welfare-fund/requests`)
      .flush({ detail: 'x' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });

  it('downloadDecisionLetter() GETs a blob', () => {
    service.downloadDecisionLetter(9).subscribe();
    const req = http.expectOne(`${MEMBER}/welfare-fund/requests/9/decision-letter.pdf`);
    expect(req.request.responseType).toBe('blob');
    req.flush(new Blob(['x']));
  });
});
