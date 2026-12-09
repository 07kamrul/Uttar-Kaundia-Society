import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { AdminService } from './admin.service';

const ADMIN = `${environment.apiBaseUrl}/admin`;

const submissionDetailApi = {
  id: 5,
  member_id: null,
  status: 'pending',
  full_name: 'Test User',
  mobile: '01700000000',
  created_at: '2026-01-01T00:00:00Z',
  father_or_husband: 'F',
  mother: 'M',
  dob: '1990-01-01',
  nationality: 'Bangladeshi',
  occupation: 'Job',
  nid: '123',
  gender: 'male',
  email: 'a@b.c',
  permanent_house: null,
  permanent_road: null,
  permanent_post_office: null,
  permanent_upazila: null,
  permanent_district: null,
  permanent_division: null,
  current_house: null,
  current_road: null,
  current_post_office: null,
  current_upazila: null,
  current_district: null,
  current_division: null,
  urgent_contact_name: null,
  urgent_contact_relation: null,
  urgent_contact_mobile: null,
  urgent_contact_address: null,
  admission_fee: '1000',
  subscription: '500',
  receipt_no: 'R',
  payment_method: 'Cash',
  payment_account_snapshot: null,
  member_signature: null,
  member_photo_path: null,
  receipt_photo_path: null,
  rejection_reason: null,
  properties: [],
  nominees: [],
};

const feeTypeApi = {
  key: 'picnic',
  label_bn: 'পিকনিক',
  label_en: 'Picnic',
  calculation_type: 'picnic',
  unit: 'taka',
  is_recurring: false,
  is_pay_once: false,
  fee_category: 'other',
  is_active: true,
  sort_order: 3,
  created_at: '2026-01-01',
  current_version: { values: { head_fee: 300 }, unit: 'taka', start_date: '2026-01-01' },
  payment_count: 7,
};
const feeTypeModel = {
  key: 'picnic',
  labelBn: 'পিকনিক',
  labelEn: 'Picnic',
  calculationType: 'picnic',
  unit: 'taka',
  isRecurring: false,
  isPayOnce: false,
  feeCategory: 'other',
  isActive: true,
  sortOrder: 3,
  createdAt: '2026-01-01',
  currentVersion: { values: { head_fee: 300 }, unit: 'taka', startDate: '2026-01-01' },
  paymentCount: 7,
};
const versionApi = {
  start_date: '2026-01-01',
  end_date: null,
  status: 1,
  values: { head_fee: 300 },
};
const versionModel = {
  startDate: '2026-01-01',
  endDate: null,
  status: 1,
  values: { head_fee: 300 },
};

const propertyRequestApi = {
  id: 12,
  action: 'add',
  property_id: null,
  payload: {
    property_type: ['residential'],
    property_type_other: 'shed',
    khatian_no: 'K1',
    dag_no_cs: '10',
    dag_no_rs: '20',
    holding_number: 'H1',
    land_quantity: '5',
    my_share_quantity: '2',
    ownership: 'owner',
    co_owners: [{ owner_name: 'Co', owner_phone: '017' }],
    docs: [{ doc_type: 'deed', keep_path: 'p/a.pdf' }],
  },
  status: 'pending',
  cancel_reason: null,
  reviewed_at: null,
  created_at: '2026-02-01',
  member_name: 'Rahim',
  member_code: 'M-1',
};

describe('AdminService (additional endpoints)', () => {
  let http: HttpTestingController;
  let service: AdminService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(AdminService);
  });
  afterEach(() => http.verify());

  it('replaceDocument() PUTs multipart to the document endpoint and maps the detail', () => {
    let out: { fullName?: string } = {};
    const file = new File(['x'], 'deed.pdf');
    service.replaceDocument('5', '9', file).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/submissions/5/documents/9`);
    expect(req.request.method).toBe('PUT');
    expect((req.request.body as FormData).get('file')).toBeInstanceOf(File);
    req.flush(submissionDetailApi);
    expect(out.fullName).toBe('Test User');
  });

  it('replaceDocument() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service
      .replaceDocument('5', '9', new File(['x'], 'd.pdf'))
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/submissions/5/documents/9`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('resendApplicantLogin() POSTs an empty body and maps email_sent', () => {
    let out: unknown;
    service.resendApplicantLogin('5').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/submissions/5/resend-credentials`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush({ status: 'ok', email_sent: true });
    expect(out).toEqual({ emailSent: true });
  });

  it('getReviewHistory() maps rounds and drops unknown correction fields', () => {
    let out: unknown;
    service.getReviewHistory('5').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/submissions/5/reviews`);
    expect(req.request.method).toBe('GET');
    req.flush({
      reviews: [
        {
          id: 1,
          round: 1,
          decision: 'rejected',
          reason: 'blurry',
          correction_fields: ['photo', 'future_unknown_field'],
          created_at: '2026-01-02',
        },
      ],
    });
    expect(out).toEqual([
      {
        id: '1',
        round: 1,
        decision: 'rejected',
        reason: 'blurry',
        correctionFields: ['photo'],
        createdAt: '2026-01-02',
      },
    ]);
  });

  it('listPropertyRequests() without a status calls the bare URL and maps the payload', () => {
    let out: { id: number; action: string; status: string; payload: Record<string, unknown> }[] =
      [];
    service.listPropertyRequests().subscribe((v) => (out = v as never));
    const req = http.expectOne(`${ADMIN}/property-requests`);
    expect(req.request.method).toBe('GET');
    req.flush([propertyRequestApi]);
    expect(out[0]).toMatchObject({ id: 12, action: 'add', status: 'pending' });
    expect(out[0].payload).toMatchObject({
      propertyType: ['residential'],
      khatianNo: 'K1',
      dagNoCs: '10',
      dagNoRs: '20',
      holdingNumber: 'H1',
      landQuantity: '5',
      myShareQuantity: '2',
      ownership: 'owner',
      coOwners: [{ ownerName: 'Co', ownerPhone: '017' }],
      docs: [{ docType: 'deed', keepPath: 'p/a.pdf' }],
    });
  });

  it('listPropertyRequests(status) puts the status in the query string', () => {
    service.listPropertyRequests('pending').subscribe();
    const req = http.expectOne(`${ADMIN}/property-requests?status=pending`);
    expect(req.request.method).toBe('GET');
    req.flush([]);
  });

  it('property request mapping tolerates an empty payload', () => {
    let out: { payload: Record<string, unknown> }[] = [];
    service.listPropertyRequests().subscribe((v) => (out = v as never));
    http
      .expectOne(`${ADMIN}/property-requests`)
      .flush([{ ...propertyRequestApi, payload: undefined }]);
    expect(out[0].payload).toMatchObject({
      propertyType: [],
      coOwners: [],
      docs: [],
      khatianNo: null,
    });
  });

  it('approvePropertyRequest() POSTs an empty body', () => {
    let out: { id?: number } = {};
    service.approvePropertyRequest(12).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/property-requests/12/approve`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush({ ...propertyRequestApi, status: 'approved' });
    expect(out).toMatchObject({ id: 12, status: 'approved' });
  });

  it('cancelPropertyRequest() POSTs the reason', () => {
    let out: unknown;
    service.cancelPropertyRequest(12, 'dup').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/property-requests/12/cancel`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ reason: 'dup' });
    req.flush({ ...propertyRequestApi, status: 'cancelled', cancel_reason: 'dup' });
    expect(out).toMatchObject({ status: 'cancelled', cancelReason: 'dup' });
  });

  it('cancelPropertyRequest() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service.cancelPropertyRequest(12, 'x').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/property-requests/12/cancel`)
      .flush({ detail: 'x' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('resetMemberPassword() POSTs an empty body and returns the result unchanged', () => {
    let out: unknown;
    service.resetMemberPassword('3').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/members/3/reset-password`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({});
    req.flush({ member_id: '3', email_sent: false, temporary_password: 'Tmp#1' });
    expect(out).toEqual({ member_id: '3', email_sent: false, temporary_password: 'Tmp#1' });
  });

  it('getPicnicPayments() sends no params for empty filters and maps rows', () => {
    let out: unknown;
    service.getPicnicPayments({}).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/picnic-payments`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush({
      items: [
        {
          id: 1,
          member_id: 3,
          member_name: 'Rahim',
          head_price: 300,
          additional_price: 200,
          additional_count: 2,
          total: 700,
          payment_date: '2026-10-10',
          receipt_no: 'R1',
          payment_method: 'cash',
        },
      ],
      total_collected: 700,
      count: 1,
    });
    expect(out).toEqual({
      totalCollected: 700,
      count: 1,
      items: [
        {
          id: 1,
          memberId: 3,
          memberName: 'Rahim',
          headPrice: 300,
          additionalPrice: 200,
          additionalCount: 2,
          total: 700,
          paymentDate: '2026-10-10',
          receiptNo: 'R1',
          paymentMethod: 'cash',
        },
      ],
    });
  });

  it('getPicnicPayments() sends member and date filters', () => {
    service
      .getPicnicPayments({ memberId: 0, dateFrom: '2026-01-01', dateTo: '2026-12-31' })
      .subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/picnic-payments`);
    expect(req.request.params.get('member_id')).toBe('0');
    expect(req.request.params.get('date_from')).toBe('2026-01-01');
    expect(req.request.params.get('date_to')).toBe('2026-12-31');
    req.flush({ items: [], total_collected: 0, count: 0 });
  });

  it('getFeePayments() sends no params for empty filters and maps the page', () => {
    let out: unknown;
    service.getFeePayments({}).subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/other-fees/payments`);
    expect(req.request.method).toBe('GET');
    expect(req.request.params.keys()).toEqual([]);
    req.flush({
      items: [
        {
          id: 1,
          member_id: 3,
          member_name: 'Rahim',
          fee_type: 'picnic',
          amount: '700.50',
          payment_date: '2026-10-10',
          receipt_no: 'R1',
          payment_method: 'cash',
          note: 'n',
          additional_heads: 2,
          source: 'picnic',
        },
      ],
      total: 1,
      page: 1,
      page_size: 20,
      summary: { total_paid: 700.5, by_type: { picnic: 700.5 } },
    });
    expect(out).toEqual({
      totalCollected: 700.5,
      count: 1,
      page: 1,
      pageSize: 20,
      byType: { picnic: 700.5 },
      items: [
        {
          id: 1,
          memberId: 3,
          memberName: 'Rahim',
          feeType: 'picnic',
          amount: 700.5,
          paymentDate: '2026-10-10',
          receiptNo: 'R1',
          paymentMethod: 'cash',
          note: 'n',
          additionalHeads: 2,
          source: 'picnic',
        },
      ],
    });
  });

  it('getFeePayments() sends every filter as a query param', () => {
    service
      .getFeePayments({
        memberId: 3,
        feeType: 'picnic',
        dateFrom: '2026-01-01',
        dateTo: '2026-12-31',
        page: 2,
        pageSize: 50,
      })
      .subscribe();
    const req = http.expectOne((r) => r.url === `${ADMIN}/other-fees/payments`);
    const p = req.request.params;
    expect(p.get('member_id')).toBe('3');
    expect(p.get('fee_type')).toBe('picnic');
    expect(p.get('date_from')).toBe('2026-01-01');
    expect(p.get('date_to')).toBe('2026-12-31');
    expect(p.get('page')).toBe('2');
    expect(p.get('page_size')).toBe('50');
    req.flush({
      items: [],
      total: 0,
      page: 2,
      page_size: 50,
      summary: { total_paid: 0, by_type: {} },
    });
  });

  it('getFeePayments() propagates a 500 error', () => {
    let err: { status?: number } = {};
    service.getFeePayments({}).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/other-fees/payments`)
      .flush({ detail: 'x' }, { status: 500, statusText: 'Err' });
    expect(err.status).toBe(500);
  });

  it('createFeeType() POSTs the snake_case body with defaults', () => {
    let out: unknown;
    service
      .createFeeType({
        key: 'picnic',
        labelBn: 'পিকনিক',
        labelEn: 'Picnic',
        calculationType: 'picnic',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/fee-types`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      key: 'picnic',
      label_bn: 'পিকনিক',
      label_en: 'Picnic',
      calculation_type: 'picnic',
      unit: 'taka',
      is_recurring: false,
      is_pay_once: false,
      fee_category: 'other',
    });
    req.flush(feeTypeApi);
    expect(out).toEqual(feeTypeModel);
  });

  it('createFeeType() passes provided options through and a null current version', () => {
    let out: { currentVersion: unknown } = { currentVersion: 1 };
    service
      .createFeeType({
        key: 'k',
        labelBn: 'b',
        labelEn: 'e',
        calculationType: 'fixed',
        unit: 'percent',
        isRecurring: true,
        isPayOnce: true,
        feeCategory: 'installment',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/fee-types`);
    expect(req.request.body).toMatchObject({
      unit: 'percent',
      is_recurring: true,
      is_pay_once: true,
      fee_category: 'installment',
    });
    req.flush({ ...feeTypeApi, current_version: null });
    expect(out.currentVersion).toBeNull();
  });

  it('createFeeType() propagates a 409 error', () => {
    let err: { status?: number } = {};
    service
      .createFeeType({ key: 'k', labelBn: 'b', labelEn: 'e', calculationType: 'fixed' })
      .subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/fee-types`)
      .flush({ detail: 'dup' }, { status: 409, statusText: 'Conflict' });
    expect(err.status).toBe(409);
  });

  it('updateFeeType() PUTs only provided fields to an encoded key URL', () => {
    let out: unknown;
    service
      .updateFeeType('a b', {
        labelBn: 'বা',
        labelEn: 'En',
        unit: 'taka',
        isRecurring: true,
        isPayOnce: false,
        feeCategory: 'other',
        isActive: false,
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/fee-types/a%20b`);
    expect(req.request.method).toBe('PUT');
    expect(req.request.body).toEqual({
      label_bn: 'বা',
      label_en: 'En',
      unit: 'taka',
      is_recurring: true,
      is_pay_once: false,
      fee_category: 'other',
      is_active: false,
    });
    req.flush(feeTypeApi);
    expect(out).toEqual(feeTypeModel);
  });

  it('updateFeeType() with no changes sends an empty body', () => {
    service.updateFeeType('picnic', {}).subscribe();
    const req = http.expectOne(`${ADMIN}/fee-types/picnic`);
    expect(req.request.body).toEqual({});
    req.flush(feeTypeApi);
  });

  it('getFeeTypeVersions() maps versions and defaults a missing end_date to null', () => {
    let out: unknown;
    service.getFeeTypeVersions('a b').subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/fee-types/a%20b/versions`);
    expect(req.request.method).toBe('GET');
    const { end_date: _drop, ...noEnd } = versionApi;
    req.flush([noEnd, { ...versionApi, end_date: '2026-06-01', status: 0 }]);
    expect(out).toEqual([versionModel, { ...versionModel, endDate: '2026-06-01', status: 0 }]);
  });

  it('createFeeTypeVersion() POSTs the snake_case body and maps versions', () => {
    let out: unknown;
    service
      .createFeeTypeVersion('picnic', {
        value: 1,
        baseAmount: 2,
        additionalRate: 3,
        baseThreshold: 4,
        headFee: 5,
        additionalHeadFee: 6,
        minAmount: 7,
        maxAmount: 8,
        unit: 'taka',
        startDate: '2026-07-01',
      })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/fee-types/picnic/versions`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({
      value: 1,
      base_amount: 2,
      additional_rate: 3,
      base_threshold: 4,
      head_fee: 5,
      additional_head_fee: 6,
      min_amount: 7,
      max_amount: 8,
      unit: 'taka',
      start_date: '2026-07-01',
    });
    req.flush([versionApi]);
    expect(out).toEqual([versionModel]);
  });

  it('calculateFeeType() POSTs the inputs and converts the total', () => {
    let out: unknown;
    service
      .calculateFeeType('picnic', { landSize: 5, additionalHeads: 2, amount: 100 })
      .subscribe((v) => (out = v));
    const req = http.expectOne(`${ADMIN}/fee-types/picnic/calculate`);
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ land_size: 5, additional_heads: 2, amount: 100 });
    req.flush({ calculation_type: 'picnic', total: '700.50', breakdown: { head: 300 } });
    expect(out).toEqual({ calculationType: 'picnic', total: 700.5, breakdown: { head: 300 } });
  });

  it('calculateFeeType() keeps a null total as null', () => {
    let out: { total: unknown } = { total: 1 };
    service.calculateFeeType('x', {}).subscribe((v) => (out = v));
    http
      .expectOne(`${ADMIN}/fee-types/x/calculate`)
      .flush({ calculation_type: 'variable', total: null, breakdown: {} });
    expect(out.total).toBeNull();
  });

  it('calculateFeeType() propagates a 422 error', () => {
    let err: { status?: number } = {};
    service.calculateFeeType('x', {}).subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${ADMIN}/fee-types/x/calculate`)
      .flush({ detail: 'bad' }, { status: 422, statusText: 'Bad' });
    expect(err.status).toBe(422);
  });
});
