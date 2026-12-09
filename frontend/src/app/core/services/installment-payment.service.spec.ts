import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { InstallmentPaymentService } from './installment-payment.service';

const MEMBER = `${environment.apiBaseUrl}/member/installment-payments`;
const ADMIN = `${environment.apiBaseUrl}/admin/installment-payments`;

const paymentApi = {
  id: 11,
  method: 'bkash',
  payment_account_snapshot: 'bKash 017',
  transaction_ref: 'TX1',
  sender_account: '018',
  amount: '1200.50',
  paid_on: '2026-03-01',
  proof_url: null,
  note: 'n',
  status: 'pending',
  rejection_reason: null,
  reviewed_at: null,
  created_at: '2026-03-01T10:00:00',
  installments: [
    { id: 1, year: 2026, month: 3, amount: '600.25' },
    { id: 2, year: 2026, month: 4, amount: 600.25 },
  ],
};
const paymentModel = {
  id: 11,
  method: 'bkash',
  paymentAccountSnapshot: 'bKash 017',
  transactionRef: 'TX1',
  senderAccount: '018',
  amount: 1200.5,
  paidOn: '2026-03-01',
  proofUrl: null,
  note: 'n',
  status: 'pending',
  rejectionReason: null,
  reviewedAt: null,
  createdAt: '2026-03-01T10:00:00',
  installments: [
    { id: 1, year: 2026, month: 3, amount: 600.25 },
    { id: 2, year: 2026, month: 4, amount: 600.25 },
  ],
};
const adminApi = { ...paymentApi, member_id: 3, member_name: 'Rahim', member_display_id: 'M-3' };
const adminModel = { ...paymentModel, memberId: 3, memberName: 'Rahim', memberDisplayId: 'M-3' };
const accountApi = {
  id: 1,
  type: 'mfs',
  method: 'bkash',
  display_order: 1,
  label: 'bKash',
  bank_name: null,
  branch_name: null,
  account_name: null,
  account_number: null,
  routing_number: null,
  provider: 'bKash',
  mfs_number: '017',
  account_kind: 'personal',
  account_holder: 'Society',
  instructions: 'send money',
  qr_image_url: null,
};

describe('InstallmentPaymentService', () => {
  let http: HttpTestingController;
  let service: InstallmentPaymentService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(InstallmentPaymentService);
  });
  afterEach(() => http.verify());

  it('getPayable() maps dues, accounts and payments', () => {
    let out:
      | {
          due: unknown;
          pendingInstallmentIds: unknown;
          totalDue: unknown;
          payments: unknown;
          accounts: { id: number }[];
        }
      | undefined;
    service.getPayable().subscribe((v) => (out = v as never));
    const req = http.expectOne(`${MEMBER}/payable`);
    expect(req.request.method).toBe('GET');
    req.flush({
      due: [{ id: 1, year: 2026, month: 3, amount: '600.25' }],
      pending_installment_ids: [2],
      total_due: '600.25',
      accounts: [accountApi],
      payments: [paymentApi],
    });
    expect(out?.due).toEqual([{ id: 1, year: 2026, month: 3, amount: 600.25 }]);
    expect(out?.pendingInstallmentIds).toEqual([2]);
    expect(out?.totalDue).toBe(600.25);
    expect(out?.payments).toEqual([paymentModel]);
    expect(out?.accounts[0]).toMatchObject({
      id: 1,
      mfsNumber: '017',
      displayOrder: 1,
      qrImageUrl: null,
    });
  });

  it('getPayable() propagates a 403 error', () => {
    let err: { status?: number } = {};
    service.getPayable().subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${MEMBER}/payable`)
      .flush({ detail: 'no' }, { status: 403, statusText: 'Forbidden' });
    expect(err.status).toBe(403);
  });

  it('payment mapping builds the proof URL from a stored path', () => {
    let out: { proofUrl: string | null }[] = [];
    service.listForAdmin().subscribe((v) => (out = v));
    http.expectOne(ADMIN).flush([{ ...adminApi, proof_url: 'proofs/a b.png' }]);
    expect(out[0].proofUrl).toContain('/uploads/proofs/a%20b.png');
  });

  it('submit() posts multipart with trimmed fields and the proof file', () => {
    let out: unknown;
    const proof = new File(['x'], 'p.png', { type: 'image/png' });
    service
      .submit({
        installmentIds: [1, 2],
        method: 'bkash',
        paymentAccountId: 5,
        transactionRef: '  TX1 ',
        paidOn: '2026-03-01',
        senderAccount: ' 018 ',
        note: ' hello ',
        proof,
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(MEMBER);
    expect(req.request.method).toBe('POST');
    const fd = req.request.body as FormData;
    expect(fd.get('installment_ids')).toBe('1,2');
    expect(fd.get('method')).toBe('bkash');
    expect(fd.get('payment_account_id')).toBe('5');
    expect(fd.get('transaction_ref')).toBe('TX1');
    expect(fd.get('paid_on')).toBe('2026-03-01');
    expect(fd.get('sender_account')).toBe('018');
    expect(fd.get('note')).toBe('hello');
    expect(fd.get('proof')).toBeInstanceOf(File);
    req.flush(paymentApi);
    expect(out).toEqual(paymentModel);
  });

  it('submit() omits optional fields when absent or blank', () => {
    service
      .submit({
        installmentIds: [7],
        method: 'cash',
        paymentAccountId: null,
        transactionRef: 'T',
        paidOn: 'd',
        senderAccount: '   ',
        note: '',
        proof: null,
      })
      .subscribe();
    const req = http.expectOne(MEMBER);
    const fd = req.request.body as FormData;
    expect(fd.has('payment_account_id')).toBe(false);
    expect(fd.has('sender_account')).toBe(false);
    expect(fd.has('note')).toBe(false);
    expect(fd.has('proof')).toBe(false);
    req.flush(paymentApi);
  });

  it('submit() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service
      .submit({ installmentIds: [], method: 'm', transactionRef: 't', paidOn: 'd' })
      .subscribe({ error: (e) => (err = e) });
    http.expectOne(MEMBER).flush({ detail: 'bad' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });

  it('listForAdmin() sends no params without a status and maps admin rows', () => {
    let out: unknown;
    service.listForAdmin().subscribe((v) => (out = v));
    const req = http.expectOne(ADMIN);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush([adminApi]);
    expect(out).toEqual([adminModel]);
  });

  it('listForAdmin() sends the status param', () => {
    service.listForAdmin('approved').subscribe();
    const req = http.expectOne((r) => r.url === ADMIN);
    expect(req.request.params.get('status')).toBe('approved');
    req.flush([]);
  });

  it('pendingCount() unwraps the count', () => {
    let out: unknown;
    service.pendingCount().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/pending-count`);
    expect(req.request.method).toBe('GET');
    req.flush({ count: 4 });
    expect(out).toBe(4);
  });

  it('approve() POSTs an empty body and maps the admin payment', () => {
    let out: unknown;
    service.approve(11).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/11/approve`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush({ ...adminApi, status: 'approved' });
    expect(out).toEqual({ ...adminModel, status: 'approved' });
  });

  it('approve() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.approve(11).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/11/approve`)
      .flush({ detail: 'x' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('reject() POSTs the reason', () => {
    let out: unknown;
    service.reject(11, 'bad ref').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/11/reject`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ reason: 'bad ref' });
    req.flush({ ...adminApi, status: 'rejected', rejection_reason: 'bad ref' });
    expect(out).toEqual({ ...adminModel, status: 'rejected', rejectionReason: 'bad ref' });
  });
});
