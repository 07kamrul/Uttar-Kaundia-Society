import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import {
  FinanceService,
  formatFinanceAmount,
  formatPercent,
  formatTaka,
  formatTakaCompact,
} from './finance.service';

const MEMBER = `${environment.apiBaseUrl}/member/finance`;
const ADMIN = `${environment.apiBaseUrl}/admin/finance`;

const txnApi = {
  id: 1,
  txn_date: '2026-03-01',
  type: 'income',
  category_id: 2,
  category_label: 'Donation',
  amount: '1500.50',
  description: 'desc',
  reference_no: 'REF',
  attachment_url: null,
  status: 'approved',
  approved_by_name: 'Admin',
  approved_at: '2026-03-02',
  reversal_of_id: null,
  created_at: '2026-03-01',
  internal_notes: 'n',
  rejection_reason: null,
  linked_payment_type: 'installment',
  linked_payment_id: 9,
  created_by_name: 'Clerk',
  is_active: false,
  income_source: 'donation',
  income_justification: 'j',
  is_foreign_funding: true,
  government_approval_ref: 'G-1',
  requires_secondary: true,
  second_approved_by_name: 'Boss',
  second_approved_at: '2026-03-03',
};
const txnModel = {
  id: 1,
  txnDate: '2026-03-01',
  type: 'income',
  categoryId: 2,
  categoryLabel: 'Donation',
  amount: 1500.5,
  description: 'desc',
  referenceNo: 'REF',
  attachmentUrl: null,
  status: 'approved',
  approvedByName: 'Admin',
  approvedAt: '2026-03-02',
  reversalOfId: null,
  createdAt: '2026-03-01',
  internalNotes: 'n',
  rejectionReason: null,
  linkedPaymentType: 'installment',
  linkedPaymentId: 9,
  createdByName: 'Clerk',
  isActive: false,
  incomeSource: 'donation',
  incomeJustification: 'j',
  isForeignFunding: true,
  governmentApprovalRef: 'G-1',
  requiresSecondary: true,
  secondApprovedByName: 'Boss',
  secondApprovedAt: '2026-03-03',
};
const ledgerApi = {
  items: [txnApi],
  total: 1,
  totals: { income: '1500.50', expense: '200', net: '1300.50' },
};
const ledgerModel = {
  items: [txnModel],
  total: 1,
  totals: { income: 1500.5, expense: 200, net: 1300.5 },
};
const breakdownApi = { category_id: 2, category: 'Donation', amount: '100.5', share: '55.5' };
const breakdownModel = { categoryId: 2, category: 'Donation', amount: 100.5, share: 55.5 };

describe('FinanceService (member)', () => {
  let http: HttpTestingController;
  let service: FinanceService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(FinanceService);
  });
  afterEach(() => http.verify());

  const summaryApi = {
    period: { type: 'custom', date_from: '2026-01-01', date_to: '2026-03-01' },
    totals: { income: '10', expense: '4', net: '6' },
    balance: '99.5',
    previous: { income: '1', expense: '2', net: '-1' },
    income_by_category: [breakdownApi],
    expense_by_category: [breakdownApi],
    previous_income_by_category: [breakdownApi],
    previous_expense_by_category: [breakdownApi],
    series: [{ label: '2026-03', income: '10', expense: '4', net: '6' }],
    granularity: 'month',
    transaction_count: 7,
    last_updated: '2026-03-05',
  };

  it('getSummary() sends the dates only for the custom period and maps numbers', () => {
    let out: unknown;
    service.getSummary('custom', '2026-01-01', '2026-03-01').subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${MEMBER}/summary`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.get('period')).toBe('custom');
    expect(req.request.params.get('date_from')).toBe('2026-01-01');
    expect(req.request.params.get('date_to')).toBe('2026-03-01');
    req.flush(summaryApi);
    expect(out).toEqual({
      period: { type: 'custom', dateFrom: '2026-01-01', dateTo: '2026-03-01' },
      totals: { income: 10, expense: 4, net: 6 },
      balance: 99.5,
      previous: { income: 1, expense: 2, net: -1 },
      incomeByCategory: [breakdownModel],
      expenseByCategory: [breakdownModel],
      previousIncomeByCategory: [breakdownModel],
      previousExpenseByCategory: [breakdownModel],
      series: [{ label: '2026-03', income: 10, expense: 4, net: 6 }],
      granularity: 'month',
      transactionCount: 7,
      lastUpdated: '2026-03-05',
    });
  });

  it('getSummary() ignores dates for non-custom periods and keeps a null previous', () => {
    let out: { previous: unknown } = { previous: 1 };
    service.getSummary('month', '2026-01-01', '2026-03-01').subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${MEMBER}/summary`);
    expect(req.request.params.get('period')).toBe('month');
    expect(req.request.params.has('date_from')).toBe(false);
    expect(req.request.params.has('date_to')).toBe(false);
    req.flush({ ...summaryApi, previous: null });
    expect(out.previous).toBeNull();
  });

  it('getSummary() custom without dates sends only the period', () => {
    service.getSummary('custom').subscribe();
    const req = http.expectOne((r) => r.url === `${MEMBER}/summary`);
    expect(req.request.params.keys()).toEqual(['period']);
    req.flush(summaryApi);
  });

  it('getSummary() propagates a 500 error', () => {
    let err: { status?: number } = {};
    service.getSummary('year').subscribe({ error: (e) => (err = e) });
    http
      .expectOne((r) => r.url === `${MEMBER}/summary`)
      .flush({ detail: 'x' }, { status: 500, statusText: 'Err' });
    expect(err.status).toBe(500);
  });

  it('getTransactions() sends no params by default and maps the ledger', () => {
    let out: unknown;
    service.getTransactions().subscribe((v) => (out = v));
    const req = http.expectOne(`${MEMBER}/transactions`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush(ledgerApi);
    expect(out).toEqual(ledgerModel);
  });

  it('getTransactions() sends every filter as a query param', () => {
    service
      .getTransactions({
        type: 'expense',
        categoryId: 0,
        dateFrom: '2026-01-01',
        dateTo: '2026-02-01',
        minAmount: 0,
        maxAmount: 500,
        reference: 'R',
        approvedBy: 3,
        search: 's',
        limit: 25,
        offset: 50,
      })
      .subscribe();
    const req = http.expectOne((r) => r.url === `${MEMBER}/transactions`);
    const p = req.request.params;
    expect(p.get('type')).toBe('expense');
    expect(p.get('category_id')).toBe('0');
    expect(p.get('date_from')).toBe('2026-01-01');
    expect(p.get('date_to')).toBe('2026-02-01');
    expect(p.get('min_amount')).toBe('0');
    expect(p.get('max_amount')).toBe('500');
    expect(p.get('reference')).toBe('R');
    expect(p.get('approved_by')).toBe('3');
    expect(p.get('search')).toBe('s');
    expect(p.get('limit')).toBe('25');
    expect(p.get('offset')).toBe('50');
    req.flush(ledgerApi);
  });

  it('transaction mapping defaults optional fields and builds the attachment URL', () => {
    let out: Record<string, unknown>[] = [];
    const bare: Record<string, unknown> = { ...txnApi, attachment_url: 'finance/a b.pdf' };
    for (const k of [
      'internal_notes',
      'rejection_reason',
      'linked_payment_type',
      'linked_payment_id',
      'created_by_name',
      'is_active',
      'income_source',
      'income_justification',
      'is_foreign_funding',
      'government_approval_ref',
      'requires_secondary',
      'second_approved_by_name',
      'second_approved_at',
    ]) {
      delete bare[k];
    }
    service.getTransactions().subscribe((v) => (out = v.items as never));
    http.expectOne(`${MEMBER}/transactions`).flush({ ...ledgerApi, items: [bare] });
    expect(out[0]).toMatchObject({
      internalNotes: null,
      rejectionReason: null,
      linkedPaymentType: null,
      linkedPaymentId: null,
      createdByName: null,
      isActive: true,
      incomeSource: null,
      incomeJustification: null,
      isForeignFunding: false,
      governmentApprovalRef: null,
      requiresSecondary: false,
      secondApprovedByName: null,
      secondApprovedAt: null,
    });
    expect(out[0]['attachmentUrl']).toContain('/uploads/finance/a%20b.pdf');
  });

  it('downloadReport() sends filters plus period and expects a blob', () => {
    let out: unknown;
    service
      .downloadReport({ period: 'year', type: 'income', search: 'x' })
      .subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${MEMBER}/report.pdf`);
    expect(req.request.method).toBe('GET');
    expect(req.request.responseType).toBe('blob');
    expect(req.request.params.get('period')).toBe('year');
    expect(req.request.params.get('type')).toBe('income');
    expect(req.request.params.get('search')).toBe('x');
    const blob = new Blob(['pdf']);
    req.flush(blob);
    expect(out).toBe(blob);
  });
});

describe('FinanceService (admin)', () => {
  let http: HttpTestingController;
  let service: FinanceService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(FinanceService);
  });
  afterEach(() => http.verify());

  it('adminTransactions() adds status and include_inactive to the filters', () => {
    let out: unknown;
    service
      .adminTransactions({ status: 'pending', includeInactive: true, type: 'income', limit: 10 })
      .subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${ADMIN}/transactions`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.get('status')).toBe('pending');
    expect(req.request.params.get('include_inactive')).toBe('true');
    expect(req.request.params.get('type')).toBe('income');
    expect(req.request.params.get('limit')).toBe('10');
    req.flush(ledgerApi);
    expect(out).toEqual(ledgerModel);
  });

  it('adminTransactions() sends no params for empty filters', () => {
    service.adminTransactions({}).subscribe();
    const req = http.expectOne(`${ADMIN}/transactions`);
    expect(req.request.params.keys()).toEqual([]);
    req.flush(ledgerApi);
  });

  it('createTransaction() POSTs the full snake_case body', () => {
    let out: unknown;
    service
      .createTransaction({
        txnDate: '2026-03-01',
        type: 'income',
        categoryId: 2,
        amount: 1500.5,
        description: 'desc',
        referenceNo: 'REF',
        internalNotes: 'n',
        status: 'pending',
        linkedPaymentType: 'cost_share',
        linkedPaymentId: 9,
        incomeSource: 'donation',
        incomeJustification: 'j',
        isForeignFunding: true,
        governmentApprovalRef: 'G-1',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/transactions`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      txn_date: '2026-03-01',
      type: 'income',
      category_id: 2,
      amount: 1500.5,
      description: 'desc',
      reference_no: 'REF',
      internal_notes: 'n',
      status: 'pending',
      linked_payment_type: 'cost_share',
      linked_payment_id: 9,
      income_source: 'donation',
      income_justification: 'j',
      is_foreign_funding: true,
      government_approval_ref: 'G-1',
    });
    req.flush(txnApi);
    expect(out).toEqual(txnModel);
  });

  it('createTransaction() omits undefined and nulls empty/nullish optionals', () => {
    service
      .createTransaction({
        txnDate: 'd',
        type: 'expense',
        categoryId: 1,
        amount: 1,
        description: 'x',
        referenceNo: '',
        internalNotes: '',
        linkedPaymentType: null,
        linkedPaymentId: null,
        incomeSource: null,
        incomeJustification: null,
        governmentApprovalRef: null,
      })
      .subscribe();
    const req = http.expectOne(`${ADMIN}/transactions`);
    expect(req.request.body).toEqual({
      txn_date: 'd',
      type: 'expense',
      category_id: 1,
      amount: 1,
      description: 'x',
      reference_no: null,
      internal_notes: null,
      linked_payment_type: null,
      linked_payment_id: null,
      income_source: null,
      income_justification: null,
      government_approval_ref: null,
    });
    req.flush(txnApi);
  });

  it('createTransaction() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service
      .createTransaction({
        txnDate: 'd',
        type: 'income',
        categoryId: 1,
        amount: 0,
        description: '',
      })
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/transactions`)
      .flush({ detail: 'x' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });

  it('updateTransaction() PATCHes only the provided fields', () => {
    let out: unknown;
    service.updateTransaction(1, { amount: 5, description: 'new' }).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/transactions/1`);
    expect(req.request.method).toBe('PATCH');
    expect(req.request.body).toEqual({ amount: 5, description: 'new' });
    req.flush(txnApi);
    expect(out).toEqual(txnModel);
  });

  it('uploadAttachment() PUTs multipart with the file field', () => {
    let out: unknown;
    service.uploadAttachment(1, new File(['x'], 'a.pdf')).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/transactions/1/attachment`);
    expect(req.request.method).toBe('PUT');
    expect((req.request.body as FormData).get('file')).toBeInstanceOf(File);
    req.flush(txnApi);
    expect(out).toEqual(txnModel);
  });

  it('uploadAttachment() propagates a 413 error', () => {
    let err: { status?: number } = {};
    service.uploadAttachment(1, new File(['x'], 'a.pdf')).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/transactions/1/attachment`)
      .flush({ detail: 'big' }, { status: 413, statusText: 'Large' });
    expect(err.status).toBe(413);
  });

  it.each([
    ['submitTransaction', 'submit'],
    ['approveTransaction', 'approve'],
    ['secondaryApproveTransaction', 'secondary-approve'],
  ] as const)('%s() POSTs an empty body to /%s', (method, path) => {
    let out: unknown;
    service[method](1).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/transactions/1/${path}`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush(txnApi);
    expect(out).toEqual(txnModel);
  });

  it.each([
    ['rejectTransaction', 'reject'],
    ['reverseTransaction', 'reverse'],
  ] as const)('%s() POSTs the reason to /%s', (method, path) => {
    let out: unknown;
    service[method](1, 'because').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/transactions/1/${path}`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ reason: 'because' });
    req.flush(txnApi);
    expect(out).toEqual(txnModel);
  });

  it('approveTransaction() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.approveTransaction(1).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/transactions/1/approve`)
      .flush({ detail: 'x' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('deleteTransaction() sends DELETE with a reason body', () => {
    service.deleteTransaction(1, 'dup').subscribe();
    const req = http.expectOne(`${ADMIN}/transactions/1`);
    expect(req.request.method).toBe('DELETE');
    expect(req.request.body).toEqual({ reason: 'dup' });
    req.flush(null);
  });

  it('categories() maps rows', () => {
    let out: unknown;
    service.categories().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/categories`);
    expect(req.request.method).toBe('GET');
    req.flush([{ id: 1, type: 'income', label: 'Donation', is_active: true }]);
    expect(out).toEqual([{ id: 1, type: 'income', label: 'Donation', isActive: true }]);
  });

  it('overview() maps numbers and recent transactions', () => {
    let out: unknown;
    service.overview().subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/overview`);
    expect(req.request.method).toBe('GET');
    req.flush({
      pending_count: 3,
      month_income: '10',
      month_expense: '4',
      month_net: '6',
      balance: '50.5',
      recent: [txnApi],
    });
    expect(out).toEqual({
      pendingCount: 3,
      monthIncome: 10,
      monthExpense: 4,
      monthNet: 6,
      balance: 50.5,
      recent: [txnModel],
    });
  });

  it('unlinkedPayments() defaults limit to 50 and maps rows', () => {
    let out: unknown;
    service.unlinkedPayments().subscribe((v) => (out = v));
    const req = http.expectOne((r) => r.url === `${ADMIN}/unlinked-payments`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.get('limit')).toBe('50');
    expect(req.request.params.has('source_type')).toBe(false);
    expect(req.request.params.has('search')).toBe(false);
    req.flush([
      {
        source_type: 'picnic_payment',
        source_id: 4,
        member_name: 'Rahim',
        member_display_id: 'M-1',
        amount: '300.25',
        paid_on: '2026-03-01',
        receipt_no: null,
        detail: 'picnic',
      },
    ]);
    expect(out).toEqual([
      {
        sourceType: 'picnic_payment',
        sourceId: 4,
        memberName: 'Rahim',
        memberDisplayId: 'M-1',
        amount: 300.25,
        paidOn: '2026-03-01',
        receiptNo: null,
        detail: 'picnic',
      },
    ]);
  });

  it('unlinkedPayments() sends source_type, search and a custom limit', () => {
    service.unlinkedPayments('installment', 'rahim', 10).subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/unlinked-payments`);
    expect(req.request.params.get('source_type')).toBe('installment');
    expect(req.request.params.get('search')).toBe('rahim');
    expect(req.request.params.get('limit')).toBe('10');
    req.flush([]);
  });

  it('publishReportNotice() POSTs the period with nullable dates', () => {
    let out: unknown;
    service.publishReportNotice('custom', '2026-01-01', '2026-02-01').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/publish-report-notice`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      period: 'custom',
      date_from: '2026-01-01',
      date_to: '2026-02-01',
    });
    req.flush({ id: 9, title: 't' });
    expect(out).toEqual({ id: 9, title: 't' });

    service.publishReportNotice('year').subscribe();
    const second = http.expectOne(`${ADMIN}/publish-report-notice`);
    expect(second.request.body).toEqual({ period: 'year', date_from: null, date_to: null });
    second.flush({ id: 10, title: 'u' });
  });

  it('publishReportNotice() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.publishReportNotice('year').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/publish-report-notice`)
      .flush({ detail: 'dup' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });
});

describe('finance formatters', () => {
  it('formatFinanceAmount() groups in Indian style and localizes digits for bn', () => {
    expect(formatFinanceAmount(1234567.5, 'en')).toBe('12,34,567.50');
    expect(formatFinanceAmount(12.3, 'bn')).toBe('১২.৩০');
  });

  it('formatFinanceAmount() treats non-finite values as zero', () => {
    expect(formatFinanceAmount(Number.NaN, 'en')).toBe('0.00');
    expect(formatFinanceAmount(Number.POSITIVE_INFINITY, 'en')).toBe('0.00');
  });

  it('formatTaka() prefixes the taka sign', () => {
    expect(formatTaka(1500, 'en')).toBe('৳ 1,500.00');
    expect(formatTaka(5, 'bn')).toBe('৳ ৫.০০');
  });

  it('formatTakaCompact() rounds and handles non-finite values', () => {
    expect(formatTakaCompact(1500.6, 'en')).toBe('৳ 1,501');
    expect(formatTakaCompact(1500.4, 'bn')).toBe('৳ ১,৫০০');
    expect(formatTakaCompact(Number.NaN, 'en')).toBe('৳ 0');
  });

  it('formatPercent() uses one decimal and handles non-finite values', () => {
    expect(formatPercent(12.345, 'en')).toBe('12.3%');
    expect(formatPercent(7, 'bn')).toBe('৭.০%');
    expect(formatPercent(Number.NaN, 'en')).toBe('0.0%');
  });
});
