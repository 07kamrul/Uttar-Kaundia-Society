import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { OtherFeesService, toFeeType } from './other-fees.service';

const BASE = `${environment.apiBaseUrl}/member/other-fees`;

const typeApi = {
  key: 'picnic',
  label: 'Picnic',
  calculation: 'picnic',
  amount: null,
  unit: 'head',
  pay_once: false,
  already_paid: null,
  head_fee: 300,
  additional_head_fee: 200,
};
const typeModel = {
  key: 'picnic',
  label: 'Picnic',
  calculation: 'picnic',
  amount: null,
  unit: 'head',
  payOnce: false,
  alreadyPaid: null,
  headFee: 300,
  additionalHeadFee: 200,
};
const paymentApi = {
  id: 5,
  source: 'picnic',
  fee_type: 'picnic',
  amount: '900.50',
  payment_date: '2026-10-10',
  additional_heads: 2,
  receipt_no: 'R1',
  payment_method: 'bkash',
  note: 'n',
  created_at: '2026-10-10T10:00:00',
  status: 'pending',
  rejection_reason: null,
  proof_url: null,
};
const paymentModel = {
  id: 5,
  source: 'picnic',
  feeType: 'picnic',
  amount: 900.5,
  paymentDate: '2026-10-10',
  additionalHeads: 2,
  receiptNo: 'R1',
  paymentMethod: 'bkash',
  note: 'n',
  createdAt: '2026-10-10T10:00:00',
  status: 'pending',
  rejectionReason: null,
  proofUrl: null,
};

describe('OtherFeesService (endpoints)', () => {
  let http: HttpTestingController;
  let service: OtherFeesService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(OtherFeesService);
  });
  afterEach(() => http.verify());

  it('toFeeType() maps snake_case fields', () => {
    expect(toFeeType(typeApi)).toEqual(typeModel);
  });

  it('getFeeTypes() sends no params without a date and maps rows', () => {
    let out: unknown;
    service.getFeeTypes().subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}/types`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush([typeApi]);
    expect(out).toEqual([typeModel]);
  });

  it('getFeeTypes() sends payment_date when given', () => {
    service.getFeeTypes('2026-10-10').subscribe();
    const req = http.expectOne((r) => r.url === `${BASE}/types`);
    expect(req.request.params.get('payment_date')).toBe('2026-10-10');
    req.flush([]);
  });

  it('getFeeTypes() propagates a 500 error', () => {
    let err: { status?: number } = {};
    service.getFeeTypes().subscribe({ error: (e) => (err = e) });
    http.expectOne(`${BASE}/types`).flush({ detail: 'x' }, { status: 500, statusText: 'Err' });
    expect(err.status).toBe(500);
  });

  it('getPayments() sends no params for empty filters and maps the page', () => {
    let out: unknown;
    service.getPayments({}).subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}/payments`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush({
      items: [paymentApi],
      total: 1,
      page: 1,
      page_size: 20,
      summary: { total_paid: 900.5, by_type: { picnic: 900.5 } },
    });
    expect(out).toEqual({
      items: [paymentModel],
      total: 1,
      page: 1,
      pageSize: 20,
      summary: { totalPaid: 900.5, byType: { picnic: 900.5 } },
    });
  });

  it('getPayments() sends every filter as a query param', () => {
    service
      .getPayments({
        feeType: 'picnic',
        dateFrom: '2026-01-01',
        dateTo: '2026-12-31',
        page: 0,
        pageSize: 50,
      })
      .subscribe();
    const req = http.expectOne((r) => r.url === `${BASE}/payments`);
    expect(req.request.params.get('fee_type')).toBe('picnic');
    expect(req.request.params.get('date_from')).toBe('2026-01-01');
    expect(req.request.params.get('date_to')).toBe('2026-12-31');
    expect(req.request.params.get('page')).toBe('0');
    expect(req.request.params.get('page_size')).toBe('50');
    req.flush({
      items: [],
      total: 0,
      page: 0,
      page_size: 50,
      summary: { total_paid: 0, by_type: {} },
    });
  });

  it('payment mapping builds the proof URL from a stored path', () => {
    let out: { items: { proofUrl: string | null }[] } = { items: [] };
    service.getPayments({}).subscribe((v) => (out = v));
    http.expectOne(`${BASE}/payments`).flush({
      items: [{ ...paymentApi, proof_url: 'proofs/a b.png' }],
      total: 1,
      page: 1,
      page_size: 20,
      summary: { total_paid: 0, by_type: {} },
    });
    expect(out.items[0].proofUrl).toContain('/uploads/proofs/a%20b.png');
  });

  it('createPayment() POSTs the full snake_case body', () => {
    let out: unknown;
    service
      .createPayment({
        feeType: 'picnic',
        paymentDate: '2026-10-10',
        paymentMethod: 'bkash',
        paymentAccountId: 4,
        receiptNo: 'R1',
        note: 'n',
        amount: 100,
        additionalHeads: 2,
        additionalPeople: [{ name: 'A', relation: 'son' }],
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${BASE}/payments`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      fee_type: 'picnic',
      payment_date: '2026-10-10',
      payment_method: 'bkash',
      payment_account_id: 4,
      receipt_no: 'R1',
      note: 'n',
      amount: 100,
      additional_heads: 2,
      additional_people: [{ name: 'A', relation: 'son' }],
    });
    req.flush(paymentApi);
    expect(out).toEqual(paymentModel);
  });

  it('createPayment() nulls omitted and empty optionals', () => {
    service
      .createPayment({
        feeType: 'x',
        paymentDate: 'd',
        paymentMethod: '',
        receiptNo: '',
        note: '',
        additionalPeople: [],
      })
      .subscribe();
    const req = http.expectOne(`${BASE}/payments`);
    expect(req.request.body).toEqual({
      fee_type: 'x',
      payment_date: 'd',
      payment_method: null,
      payment_account_id: null,
      receipt_no: null,
      note: null,
      amount: null,
      additional_heads: null,
      additional_people: null,
    });
    req.flush(paymentApi);
  });

  it('createPayment() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service
      .createPayment({ feeType: 'x', paymentDate: 'd' })
      .subscribe({ error: (e) => (err = e) });
    http.expectOne(`${BASE}/payments`).flush({ detail: 'bad' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });

  it('uploadProof() returns the response unchanged and propagates a 413 error', () => {
    let out: unknown;
    service.uploadProof(5, new File(['x'], 'p.png')).subscribe((v) => (out = v));
    http.expectOne(`${BASE}/payments/5/proof`).flush({ ok: true });
    expect(out).toEqual({ ok: true });

    let err: { status?: number } = {};
    service.uploadProof(6, new File(['x'], 'p.png')).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${BASE}/payments/6/proof`)
      .flush({ detail: 'big' }, { status: 413, statusText: 'Large' });
    expect(err.status).toBe(413);
  });
});
