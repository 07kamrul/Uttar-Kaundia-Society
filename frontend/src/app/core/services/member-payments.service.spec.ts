import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { describe, expect, it, beforeEach, afterEach } from 'vitest';
import { environment } from '../../../environments/environment';
import { MemberPaymentsService } from './member-payments.service';

const BASE = `${environment.apiBaseUrl}/member/payments`;

describe('MemberPaymentsService', () => {
  let http: HttpTestingController;
  let service: MemberPaymentsService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(MemberPaymentsService);
  });
  afterEach(() => http.verify());

  it('maps the summary to numbers and camelCase', () => {
    let result: unknown;
    service.summary().subscribe((r) => (result = r));
    http.expectOne(`${BASE}/summary`).flush({
      currency: 'BDT',
      total_due: '1500.00',
      total_paid: '12000.00',
      pending_count: 1,
      pending_amount: '500.00',
      dues: [
        {
          kind: 'installment',
          ref_id: 41,
          title: 'জানুয়ারি ২০২৬',
          amount: '500.00',
          due_date: '2026-01-31',
          pending: false,
        },
      ],
      payable_fee_types: [
        {
          key: 'picnic',
          label: 'পিকনিক',
          calculation: 'picnic',
          amount: null,
          unit: null,
          pay_once: true,
          already_paid: false,
          head_fee: 300,
          additional_head_fee: 200,
        },
      ],
      accounts: [
        {
          id: 4,
          type: 'mfs',
          method: 'bkash',
          display_order: 1,
          label: 'বিকাশ 01711000000',
          bank_name: null,
          branch_name: null,
          account_name: null,
          account_number: null,
          routing_number: null,
          provider: 'bkash',
          mfs_number: '01711000000',
          account_kind: 'personal',
          account_holder: null,
          instructions: null,
          qr_image_url: null,
        },
      ],
    });
    expect(result).toMatchObject({
      totalDue: 1500,
      totalPaid: 12000,
      pendingCount: 1,
      pendingAmount: 500,
      dues: [
        { kind: 'installment', refId: 41, amount: 500, dueDate: '2026-01-31', pending: false },
      ],
      payableFeeTypes: [{ key: 'picnic', headFee: 300, additionalHeadFee: 200 }],
      accounts: [{ id: 4, method: 'bkash', mfsNumber: '01711000000', label: 'বিকাশ 01711000000' }],
    });
  });

  it('sends only the chosen filters to the history endpoint and maps rows', () => {
    let result: unknown;
    service
      .history({ kind: 'cost_share', status: 'pending', page: 2 })
      .subscribe((r) => (result = r));
    const req = http.expectOne((r) => r.url === `${BASE}/history`);
    expect(req.request.params.get('kind')).toBe('cost_share');
    expect(req.request.params.get('status')).toBe('pending');
    expect(req.request.params.get('page')).toBe('2');
    expect(req.request.params.has('page_size')).toBe(false);
    req.flush({
      items: [
        {
          kind: 'installment',
          id: 3,
          title: 'জুলাই',
          amount: '200.00',
          method: 'bkash',
          reference: 'TX1',
          date: '2026-07-02',
          status: 'pending',
          rejection_reason: null,
          proof_url: null,
        },
      ],
      total: 1,
      page: 2,
      page_size: 20,
    });
    expect(result).toMatchObject({
      total: 1,
      page: 2,
      pageSize: 20,
      items: [{ kind: 'installment', amount: 200, reference: 'TX1', status: 'pending' }],
    });
  });

  it('sends page_size and history defaults to no params', () => {
    service.history({ pageSize: 5 }).subscribe();
    const req = http.expectOne((r) => r.url === `${BASE}/history`);
    expect(req.request.params.get('page_size')).toBe('5');
    expect(req.request.params.keys()).toEqual(['page_size']);
    req.flush({ items: [], total: 0, page: 1, page_size: 5 });
    expect(req.request.params.has('kind')).toBe(false);
    expect(req.request.params.has('status')).toBe(false);

    service.history().subscribe();
    const defaultReq = http.expectOne(`${BASE}/history`);
    expect(defaultReq.request.params.keys()).toEqual([]);
    defaultReq.flush({ items: [], total: 0, page: 1, page_size: 20 });
  });

  it('maps proof_url through toFileUrl and keeps null as null', () => {
    let result: unknown;
    service.history().subscribe((r) => (result = r));
    http.expectOne(`${BASE}/history`).flush({
      items: [
        {
          kind: 'other_fee',
          id: 8,
          title: 'পিকনিক',
          amount: '300',
          method: 'bkash',
          reference: null,
          date: '2026-08-01',
          status: 'approved',
          rejection_reason: 'late',
          proof_url: 'documents/p/proof x.jpg',
        },
        {
          kind: 'installment',
          id: 9,
          title: 'ফেব্রুয়ারি',
          amount: '0',
          method: null,
          reference: null,
          date: '2026-09-01',
          status: 'rejected',
          rejection_reason: null,
          proof_url: null,
        },
      ],
      total: 2,
      page: 1,
      page_size: 20,
    });
    const items = (
      result as { items: { proofUrl: string | null; rejectionReason: string | null }[] }
    ).items;
    expect(items[0].proofUrl).toContain('/uploads/documents/p/proof%20x.jpg');
    expect(items[0].proofUrl).not.toContain('?t=');
    expect(items[0].rejectionReason).toBe('late');
    expect(items[1].proofUrl).toBeNull();
    expect(items[1].rejectionReason).toBeNull();
  });

  it('propagates HTTP errors from the summary endpoint', () => {
    let err: { status?: number } = {};
    service.summary().subscribe({ error: (e) => (err = e) });
    http.expectOne(`${BASE}/summary`).flush({ detail: 'x' }, { status: 500, statusText: 'Err' });
    expect(err.status).toBe(500);
  });

  it('submits a cost-share payment as multipart form data', () => {
    const proof = new File(['x'], 'p.jpg', { type: 'image/jpeg' });
    service
      .submitCostShare({
        shareId: 7,
        amount: 250,
        method: 'bkash',
        transactionRef: ' TX99 ',
        paidOn: '2026-10-13',
        proof,
      })
      .subscribe();
    const req = http.expectOne(`${BASE}/cost-shares`);
    const body = req.request.body as FormData;
    expect(body.get('share_id')).toBe('7');
    expect(body.get('amount')).toBe('250');
    expect(body.get('transaction_ref')).toBe('TX99');
    expect(body.get('proof')).toBeInstanceOf(File);
    expect(body.has('sender_account')).toBe(false);
    expect(body.has('note')).toBe(false);
    req.flush({
      kind: 'cost_share',
      id: 1,
      title: 'x',
      amount: '250.00',
      method: 'bkash',
      reference: 'TX99',
      date: '2026-10-13',
      status: 'pending',
      rejection_reason: null,
      proof_url: null,
    });
  });

  it('appends optional sender account, note and proof when provided and trims them', () => {
    service
      .submitCostShare({
        shareId: 2,
        amount: 100,
        method: 'nagad',
        transactionRef: 'T2',
        paidOn: '2026-11-01',
        senderAccount: ' 01711000000 ',
        note: ' পিকনিক ',
        proof: new File(['y'], 'n.jpg'),
      })
      .subscribe();
    const req = http.expectOne(`${BASE}/cost-shares`);
    const body = req.request.body as FormData;
    expect(body.get('sender_account')).toBe('01711000000');
    expect(body.get('note')).toBe('পিকনিক');
    expect(body.get('proof')).toBeInstanceOf(File);
    req.flush({
      kind: 'cost_share',
      id: 2,
      title: 'y',
      amount: '100.00',
      method: 'nagad',
      reference: 'T2',
      date: '2026-11-01',
      status: 'pending',
      rejection_reason: null,
      proof_url: 'documents/c/shot.png',
    });
  });

  it('skips blank optional fields and maps the returned proof_url', () => {
    let result: unknown;
    service
      .submitCostShare({
        shareId: 3,
        amount: 50,
        method: 'bkash',
        transactionRef: 'T3',
        paidOn: '2026-12-01',
        senderAccount: '   ',
        note: '',
        proof: null,
      })
      .subscribe((r) => (result = r));
    const req = http.expectOne(`${BASE}/cost-shares`);
    const body = req.request.body as FormData;
    expect(body.has('sender_account')).toBe(false);
    expect(body.has('note')).toBe(false);
    expect(body.has('proof')).toBe(false);
    req.flush({
      kind: 'cost_share',
      id: 3,
      title: 'z',
      amount: '50.00',
      method: 'bkash',
      reference: 'T3',
      date: '2026-12-01',
      status: 'approved',
      rejection_reason: null,
      proof_url: 'documents/c/z.pdf',
    });
    expect((result as { proofUrl: string | null }).proofUrl).toContain(
      '/uploads/documents/c/z.pdf',
    );
  });
});
