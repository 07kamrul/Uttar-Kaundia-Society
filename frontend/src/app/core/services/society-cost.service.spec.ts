import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { SocietyCostService } from './society-cost.service';

const ADMIN = `${environment.apiBaseUrl}/admin`;
const MEMBER = `${environment.apiBaseUrl}/member`;

const shareApi = {
  id: 1,
  cost_split_id: 2,
  member_id: 3,
  member_name: 'Rahim',
  member_display_id: 'M-3',
  cost_title: 'Road',
  cost_incurred_date: '2026-03-01',
  cost_category: 'infra',
  amount_due: '500.00',
  amount_paid: 100,
  status: 'partial',
  paid_at: null,
  payment_method_id: 4,
  payment_method_label: 'bKash',
  receipt_no: 'R-1',
};
const shareModel = {
  id: 1,
  costSplitId: 2,
  memberId: 3,
  memberName: 'Rahim',
  memberDisplayId: 'M-3',
  costTitle: 'Road',
  costIncurredDate: '2026-03-01',
  costCategory: 'infra',
  amountDue: 500,
  amountPaid: 100,
  status: 'partial',
  paidAt: null,
  paymentMethodId: 4,
  paymentMethodLabel: 'bKash',
  receiptNo: 'R-1',
};
const costApi = {
  id: 9,
  title: 'Road repair',
  description: 'd',
  category_id: 2,
  category_label: 'Infra',
  total_amount: '10000.00',
  incurred_date: '2026-03-01',
  payment_source: 'member_billed',
  receipt_file_url: null,
  notes: null,
  created_by: 1,
  created_at: '2026-03-02',
  updated_at: '2026-03-03',
  split: {
    id: 2,
    society_cost_id: 9,
    split_method: 'equal',
    created_by: 1,
    created_at: '2026-03-04',
    shares: [shareApi],
  },
};
const costModel = {
  id: 9,
  title: 'Road repair',
  description: 'd',
  categoryId: 2,
  categoryLabel: 'Infra',
  totalAmount: 10000,
  incurredDate: '2026-03-01',
  paymentSource: 'member_billed',
  receiptFileUrl: undefined,
  notes: null,
  createdAt: '2026-03-02',
  updatedAt: '2026-03-03',
  split: {
    id: 2,
    societyCostId: 9,
    splitMethod: 'equal',
    createdAt: '2026-03-04',
    shares: [shareModel],
  },
};

describe('SocietyCostService', () => {
  let http: HttpTestingController;
  let service: SocietyCostService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(SocietyCostService);
  });
  afterEach(() => http.verify());

  it('listCosts() sends no params by default and maps costs with split and shares', () => {
    let out: unknown;
    service.listCosts().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/society-costs`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush([costApi]);
    expect(out).toEqual([costModel]);
  });

  it('listCosts() maps a cost without a split and builds the receipt URL', () => {
    let out: { split: unknown; receiptFileUrl: string | undefined }[] = [];
    service.listCosts().subscribe((v) => (out = v));
    http
      .expectOne(`${ADMIN}/society-costs`)
      .flush([{ ...costApi, split: null, receipt_file_url: 'receipts/a b.pdf' }]);
    expect(out[0].split).toBeNull();
    expect(out[0].receiptFileUrl).toContain('/uploads/receipts/a%20b.pdf');
  });

  it('listCosts() sends every filter as a query param', () => {
    service
      .listCosts({
        categoryId: 0,
        dateFrom: '2026-01-01',
        dateTo: '2026-12-31',
        paymentSource: 'society_fund',
        billed: false,
        search: 'road',
      })
      .subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/society-costs`);
    expect(req.request.params.get('category_id')).toBe('0');
    expect(req.request.params.get('date_from')).toBe('2026-01-01');
    expect(req.request.params.get('date_to')).toBe('2026-12-31');
    expect(req.request.params.get('payment_source')).toBe('society_fund');
    expect(req.request.params.get('billed')).toBe('false');
    expect(req.request.params.get('search')).toBe('road');
    req.flush([]);
  });

  it('createCost() POSTs the snake_case body', () => {
    let out: unknown;
    service
      .createCost({
        title: 'Road repair',
        description: 'd',
        categoryId: 2,
        totalAmount: 10000,
        incurredDate: '2026-03-01',
        paymentSource: 'member_billed',
        notes: 'n',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/society-costs`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      title: 'Road repair',
      description: 'd',
      category_id: 2,
      total_amount: 10000,
      incurred_date: '2026-03-01',
      payment_source: 'member_billed',
      notes: 'n',
    });
    req.flush(costApi);
    expect(out).toEqual(costModel);
  });

  it('createCost() nulls omitted optional fields', () => {
    service
      .createCost({ title: 't', totalAmount: 1, incurredDate: 'd', paymentSource: 'society_fund' })
      .subscribe();
    const req = http.expectOne(`${ADMIN}/society-costs`);
    expect(req.request.body).toMatchObject({ description: null, category_id: null, notes: null });
    req.flush(costApi);
  });

  it('createCost() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service
      .createCost({ title: '', totalAmount: 0, incurredDate: 'd', paymentSource: 'society_fund' })
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/society-costs`)
      .flush({ detail: 'bad' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });

  it('updateCost() PATCHes the body to the cost URL', () => {
    let out: unknown;
    service
      .updateCost(9, {
        title: 'New',
        totalAmount: 5,
        incurredDate: '2026-04-01',
        paymentSource: 'society_fund',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/society-costs/9`);
    expect(req.request.method).toBe('PATCH');
    expect(req.request.body).toEqual({
      title: 'New',
      description: null,
      category_id: null,
      total_amount: 5,
      incurred_date: '2026-04-01',
      payment_source: 'society_fund',
      notes: null,
    });
    req.flush(costApi);
    expect(out).toEqual(costModel);
  });

  it('updateCost() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service
      .updateCost(1, {
        title: 't',
        totalAmount: 1,
        incurredDate: 'd',
        paymentSource: 'society_fund',
      })
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/society-costs/1`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('deleteCost() sends DELETE', () => {
    service.deleteCost(9).subscribe();
    const req = http.expectOne(`${ADMIN}/society-costs/9`);
    expect(req.request.method).toBe('DELETE');
    req.flush(null);
  });

  it('uploadReceipt() PUTs multipart with the file field', () => {
    let out: unknown;
    const file = new File(['x'], 'r.png', { type: 'image/png' });
    service.uploadReceipt(9, file).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/society-costs/9/receipt`);
    expect(req.request.method).toBe('PUT');
    expect((req.request.body as FormData).get('file')).toBeInstanceOf(File);
    req.flush(costApi);
    expect(out).toEqual(costModel);
  });

  it('splitCost() maps a created cost response', () => {
    let out: unknown;
    const payload = {
      split_method: 'manual' as const,
      manual_shares: [{ member_id: 3, amount_due: 500 }],
      allow_mismatch: true,
      dry_run: false,
    };
    service.splitCost(9, payload).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/society-costs/9/split`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual(payload);
    req.flush(costApi);
    expect(out).toEqual(costModel);
  });

  it('splitCost() maps a dry-run preview array', () => {
    let out: unknown;
    service.splitCost(9, { split_method: 'equal', dry_run: true }).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/society-costs/9/split`);
    expect(req.request.body).toEqual({ split_method: 'equal', dry_run: true });
    req.flush([{ member_id: 3, member_name: 'Rahim', amount_due: '250.50' }]);
    expect(out).toEqual([{ memberId: 3, memberName: 'Rahim', amountDue: 250.5 }]);
  });

  it('splitCost() propagates a 400 error', () => {
    let err: { status?: number } = {};
    service.splitCost(9, { split_method: 'manual' }).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/society-costs/9/split`)
      .flush({ detail: 'mismatch' }, { status: 400, statusText: 'Bad' });
    expect(err.status).toBe(400);
  });

  it('recordSharePayment() PATCHes the payload and maps the share', () => {
    let out: unknown;
    service
      .recordSharePayment(1, { amount_paid: 200, receipt_no: 'R-2' })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/cost-split-shares/1`);
    expect(req.request.method).toBe('PATCH');
    expect(req.request.body).toEqual({ amount_paid: 200, receipt_no: 'R-2' });
    req.flush(shareApi);
    expect(out).toEqual(shareModel);
  });

  it('share mapping defaults optional cost fields to null', () => {
    let out: { costTitle: unknown; costIncurredDate: unknown; costCategory: unknown } = {
      costTitle: 1,
      costIncurredDate: 1,
      costCategory: 1,
    };
    const { cost_title: _a, cost_incurred_date: _b, cost_category: _c, ...bare } = shareApi;
    service.recordSharePayment(1, { amount_paid: 1 }).subscribe((v) => (out = v));
    http.expectOne(`${ADMIN}/cost-split-shares/1`).flush(bare);
    expect(out).toMatchObject({ costTitle: null, costIncurredDate: null, costCategory: null });
  });

  it('recordSharePayment() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.recordSharePayment(1, { amount_paid: 1 }).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/cost-split-shares/1`)
      .flush({ detail: 'x' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('getSummary() sends optional dates and converts amounts', () => {
    let out: unknown;
    service
      .getSummary({ dateFrom: '2026-01-01', dateTo: '2026-12-31' })
      .subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${ADMIN}/society-costs/summary`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.get('date_from')).toBe('2026-01-01');
    expect(req.request.params.get('date_to')).toBe('2026-12-31');
    req.flush({
      total_amount: '100.00',
      society_fund_total: '60.00',
      member_billed_total: '40.00',
      outstanding_total: '10.00',
      collected_total: '30.00',
      by_category: [{ category: 'infra', total: '100.00' }],
    });
    expect(out).toEqual({
      totalAmount: 100,
      societyFundTotal: 60,
      memberBilledTotal: 40,
      outstandingTotal: 10,
      collectedTotal: 30,
      byCategory: [{ category: 'infra', total: '100.00' }],
    });
  });

  it('getSummary() sends no params by default', () => {
    service.getSummary().subscribe();
    const req = http.expectOne(`${ADMIN}/society-costs/summary`);
    expect(req.request.params.keys()).toEqual([]);
    req.flush({
      total_amount: '0',
      society_fund_total: '0',
      member_billed_total: '0',
      outstanding_total: '0',
      collected_total: '0',
      by_category: [],
    });
  });

  it('myCostShares() reads the member endpoint', () => {
    let out: unknown;
    service.myCostShares().subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/cost-shares`);
    expect(req.request.method).toBe('GET');
    req.flush([shareApi]);
    expect(out).toEqual([shareModel]);
  });
});
