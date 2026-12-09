import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import {
  PaymentAccountsService,
  toAccount,
  type PaymentAccountApi,
} from './payment-accounts.service';

const URL = `${environment.apiBaseUrl}/payment-accounts`;

const bankApi: PaymentAccountApi = {
  id: 1,
  type: 'bank',
  method: 'bank',
  display_order: 2,
  label: 'Main bank',
  bank_name: 'Bank',
  branch_name: 'Main',
  account_name: 'Society',
  account_number: '123',
  routing_number: '456',
  provider: null,
  mfs_number: null,
  account_kind: null,
  account_holder: 'Treasurer',
  instructions: 'deposit',
  qr_image_url: null,
};
const bankModel = {
  id: 1,
  type: 'bank',
  method: 'bank',
  displayOrder: 2,
  label: 'Main bank',
  bankName: 'Bank',
  branchName: 'Main',
  accountName: 'Society',
  accountNumber: '123',
  routingNumber: '456',
  provider: null,
  mfsNumber: null,
  accountKind: null,
  accountHolder: 'Treasurer',
  instructions: 'deposit',
  qrImageUrl: null,
};

describe('PaymentAccountsService', () => {
  let http: HttpTestingController;
  let service: PaymentAccountsService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(PaymentAccountsService);
  });
  afterEach(() => http.verify());

  it('toAccount() maps snake_case to camelCase and builds the QR URL', () => {
    expect(toAccount(bankApi)).toEqual(bankModel);
    expect(toAccount({ ...bankApi, qr_image_url: 'qr/a b.png' }).qrImageUrl).toContain(
      '/uploads/qr/a%20b.png',
    );
  });

  it('getActiveAccounts() GETs and maps the accounts', () => {
    let out: unknown;
    service.getActiveAccounts().subscribe((v) => (out = v));
    const req = http.expectOne(URL);
    expect(req.request.method).toBe('GET');
    req.flush([bankApi]);
    expect(out).toEqual([bankModel]);
  });

  it('getActiveAccounts() shares one request between concurrent and later callers', () => {
    const results: unknown[] = [];
    service.getActiveAccounts().subscribe((v) => results.push(v));
    service.getActiveAccounts().subscribe((v) => results.push(v));
    http.expectOne(URL).flush([bankApi]);
    service.getActiveAccounts().subscribe((v) => results.push(v));
    expect(results).toEqual([[bankModel], [bankModel], [bankModel]]);
  });

  it('invalidate() makes the next call hit the server again', () => {
    service.getActiveAccounts().subscribe();
    http.expectOne(URL).flush([bankApi]);
    service.invalidate();
    let out: unknown;
    service.getActiveAccounts().subscribe((v) => (out = v));
    http.expectOne(URL).flush([]);
    expect(out).toEqual([]);
  });

  it('getActiveAccounts() propagates a 500 error', () => {
    let err: { status?: number } = {};
    service.getActiveAccounts().subscribe({ error: (e) => (err = e) });
    http.expectOne(URL).flush({ detail: 'x' }, { status: 500, statusText: 'Err' });
    expect(err.status).toBe(500);
  });
});
