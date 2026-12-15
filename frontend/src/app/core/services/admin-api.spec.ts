import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import {
  toApplicableDoc,
  toAuditLogEntry,
  toConfigListItem,
  toFeeSetting,
  toFeeType,
  toFileUrl,
  toMember,
  toMemberProfile,
  toNominee,
  toSubmissionDetail,
  toSubmissionProperty,
  toSubmissionSummary,
  uploadsOrigin,
  type SubmissionDetailApiModel,
} from './admin-api';
import { MediaTokenService } from './media-token.service';

describe('uploadsOrigin', () => {
  it('strips the /api suffix from the API base URL', () => {
    expect(uploadsOrigin).toBe(environment.apiBaseUrl.replace(/\/api\/?$/, ''));
  });
});

describe('toFileUrl', () => {
  let http: HttpTestingController;
  let mediaTokens: MediaTokenService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    mediaTokens = TestBed.inject(MediaTokenService);
  });
  afterEach(() => {
    mediaTokens.clear();
    http.verify();
  });

  it('is undefined for null and empty paths', () => {
    expect(toFileUrl(null)).toBeUndefined();
    expect(toFileUrl('')).toBeUndefined();
  });

  it('builds an /uploads URL without a query when no media token exists', () => {
    mediaTokens.clear();
    expect(toFileUrl('photos/member_1/a.jpg')).toBe(
      `${uploadsOrigin}/uploads/photos/member_1/a.jpg`,
    );
  });

  it('appends the short-lived media token as ?t=', () => {
    let done = false;
    mediaTokens.start().subscribe(() => (done = true));
    http
      .expectOne(`${environment.apiBaseUrl}/media-token`)
      .flush({ media_token: 'tok', expires_in: 1800 });
    expect(done).toBe(true);
    expect(toFileUrl('photos/a.jpg')).toBe(`${uploadsOrigin}/uploads/photos/a.jpg?t=tok`);
  });

  it('percent-encodes each path segment individually (Bengali, spaces, %, #, ?)', () => {
    mediaTokens.clear();
    expect(toFileUrl('documents/x/খাজনা-কর রশিদ/a.pdf')).toBe(
      `${uploadsOrigin}/uploads/documents/x/${encodeURIComponent('খাজনা-কর রশিদ')}/a.pdf`,
    );
    expect(toFileUrl('docs/50% discount/file#1.pdf')).toBe(
      `${uploadsOrigin}/uploads/docs/50%25%20discount/file%231.pdf`,
    );
    // Slashes are preserved as separators, not encoded.
    expect(toFileUrl('a/b/c.txt')).toContain('/uploads/a/b/c.txt');
  });
});

describe('scalar mappers', () => {
  it('toAuditLogEntry() stringifies ids and keeps null actor/detail', () => {
    expect(
      toAuditLogEntry({
        id: 7,
        actor_admin_id: null,
        action: 'approve',
        entity_type: 'submission',
        entity_id: '3',
        detail: null,
        created_at: '2026-03-01T00:00:00Z',
      }),
    ).toEqual({
      id: '7',
      actorAdminId: null,
      action: 'approve',
      entityType: 'submission',
      entityId: '3',
      detail: null,
      createdAt: '2026-03-01T00:00:00Z',
    });

    expect(
      toAuditLogEntry({
        id: 8,
        actor_admin_id: 2,
        action: 'login',
        entity_type: 'admin',
        entity_id: '2',
        detail: 'ok',
        created_at: '2026-03-02T00:00:00Z',
      }).actorAdminId,
    ).toBe('2');
  });

  it('toMember() maps snake_case to the domain model', () => {
    expect(
      toMember({
        id: 5,
        member_id: 'M-0005',
        status: 'approved',
        full_name: 'রহিম',
        mobile: '01711000000',
        email: 'r@example.com',
        due_installments: 2,
      }),
    ).toEqual({
      id: '5',
      memberId: 'M-0005',
      status: 'approved',
      fullName: 'রহিম',
      mobile: '01711000000',
      email: 'r@example.com',
      dueInstallments: 2,
    });
  });

  it('toFeeSetting() turns null unit/end_date into undefined', () => {
    const mapped = toFeeSetting({
      id: 1,
      key: 'admission_fee',
      value: 500,
      unit: null,
      start_date: '2026-01-01',
      end_date: null,
      status: 1,
    });
    expect(mapped).toEqual({
      id: '1',
      key: 'admission_fee',
      value: 500,
      unit: undefined,
      startDate: '2026-01-01',
      endDate: undefined,
      status: 1,
    });
    expect('unit' in mapped && mapped.unit === undefined).toBe(true);
  });

  it('toFeeType() keeps the current version and its nullable unit', () => {
    const base = {
      key: 'picnic',
      label_bn: 'পিকনিক',
      label_en: 'Picnic',
      calculation_type: 'fixed' as const,
      unit: 'person',
      is_recurring: false,
      is_pay_once: true,
      fee_category: 'other' as const,
      is_active: true,
      sort_order: 3,
      created_at: '2026-01-01T00:00:00Z',
      payment_count: 4,
    };
    expect(toFeeType({ ...base, current_version: null })).toEqual({
      key: 'picnic',
      labelBn: 'পিকনিক',
      labelEn: 'Picnic',
      calculationType: 'fixed',
      unit: 'person',
      isRecurring: false,
      isPayOnce: true,
      feeCategory: 'other',
      isActive: true,
      sortOrder: 3,
      createdAt: '2026-01-01T00:00:00Z',
      currentVersion: null,
      paymentCount: 4,
    });

    const withVersion = toFeeType({
      ...base,
      current_version: { values: { per_head: 300 }, unit: null, start_date: '2026-02-01' },
    });
    expect(withVersion.currentVersion).toEqual({
      values: { per_head: 300 },
      unit: null,
      startDate: '2026-02-01',
    });
  });

  it('toConfigListItem() maps is_active 1/0 to booleans', () => {
    const base = { id: 2, category: 'relations', value: 'a', label: 'A', sort_order: 1 };
    expect(toConfigListItem({ ...base, is_active: 1 })).toMatchObject({ id: '2', isActive: true });
    expect(toConfigListItem({ ...base, id: 3, is_active: 0 })).toMatchObject({
      id: '3',
      isActive: false,
    });
  });

  it('toSubmissionSummary() defaults needs_dag/resubmission_count', () => {
    expect(
      toSubmissionSummary({
        id: 9,
        member_id: null,
        status: 'pending',
        full_name: 'করিম',
        mobile: '01811000000',
        created_at: '2026-03-01T00:00:00Z',
      }),
    ).toEqual({
      id: '9',
      fullName: 'করিম',
      mobile: '01811000000',
      status: 'pending',
      createdAt: '2026-03-01T00:00:00Z',
      needsDag: false,
      resubmissionCount: 0,
    });
    expect(
      toSubmissionSummary({
        id: 10,
        member_id: null,
        status: 'pending',
        full_name: 'x',
        mobile: 'y',
        created_at: 'z',
        needs_dag: true,
        resubmission_count: 3,
      }),
    ).toMatchObject({ needsDag: true, resubmissionCount: 3 });
  });
});

describe('submission mappers', () => {
  const apiProperty = {
    id: 11,
    property_type: ['residential'],
    property_type_other: null,
    khatian_no: '12',
    dag_no_cs: 'CS-1',
    dag_no_rs: 'RS-2',
    holding_number: 'H-1',
    land_quantity: '5',
    my_share_quantity: '2.5',
    ownership: 'sole',
    joint_owner_count: null,
    dag_unknown: false,
    applicable_docs: [{ id: 21, doc_type: 'dag', file_path: 'docs/dag.pdf' }],
  };

  const apiDetail: SubmissionDetailApiModel = {
    id: 3,
    member_id: 'M-0003',
    status: 'approved',
    full_name: 'রহিম',
    mobile: '01711000000',
    created_at: '2026-03-01T00:00:00Z',
    father_or_husband: 'ফ',
    mother: 'ম',
    dob: '1990-01-01',
    nationality: 'বাংলাদেশি',
    occupation: 'কৃষক',
    nid: '123',
    gender: 'male',
    email: 'r@example.com',
    permanent_house: 'বাড়ি',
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
    admission_fee: '500',
    subscription: '100',
    receipt_no: 'R-1',
    payment_method: 'bkash',
    payment_account_snapshot: null,
    member_signature: null,
    member_photo_path: 'photos/me.jpg',
    receipt_photo_path: null,
    rejection_reason: null,
    notification_status: 'sent',
    needs_dag: true,
    resubmission_count: 1,
    resubmitted_at: '2026-03-02T00:00:00Z',
    properties: [apiProperty],
    nominees: [{ id: 31, name: 'ন', relation: 'ছেলে', mobile: '01911000000', address: null }],
  };

  it('toApplicableDoc() maps the file path through toFileUrl', () => {
    expect(toApplicableDoc({ id: 21, doc_type: 'dag', file_path: null })).toEqual({
      id: '21',
      docType: 'dag',
      fileUrl: null,
    });
    expect(toApplicableDoc({ id: 22, doc_type: 'khatian', file_path: 'docs/k.pdf' })).toEqual({
      id: '22',
      docType: 'khatian',
      fileUrl: `${uploadsOrigin}/uploads/docs/k.pdf`,
    });
  });

  it('toSubmissionProperty() maps nested docs and dag_unknown flag', () => {
    const mapped = toSubmissionProperty(apiProperty);
    expect(mapped).toMatchObject({
      id: '11',
      propertyType: ['residential'],
      propertyTypeOther: null,
      khatianNo: '12',
      dagNoCs: 'CS-1',
      dagNoRs: 'RS-2',
      holdingNumber: 'H-1',
      landQuantity: '5',
      myShareQuantity: '2.5',
      ownership: 'sole',
      jointOwnerCount: null,
      dagUnknown: false,
    });
    expect(mapped.applicableDocs).toEqual([
      { id: '21', docType: 'dag', fileUrl: `${uploadsOrigin}/uploads/docs/dag.pdf` },
    ]);
    expect(toSubmissionProperty({ ...apiProperty, dag_unknown: true }).dagUnknown).toBe(true);
  });

  it('toNominee() maps snake_case fields', () => {
    expect(
      toNominee({ id: 31, name: 'ন', relation: 'ছেলে', mobile: '01911000000', address: null }),
    ).toEqual({
      id: '31',
      name: 'ন',
      relation: 'ছেলে',
      mobile: '01911000000',
      address: null,
    });
  });

  it('toSubmissionDetail() nulls become undefined for optional address fields', () => {
    const mapped = toSubmissionDetail(apiDetail);
    expect(mapped).toMatchObject({
      id: '3',
      memberCode: 'M-0003',
      fullName: 'রহিম',
      status: 'approved',
      permanentHouse: 'বাড়ি',
      permanentRoad: undefined,
      currentHouse: undefined,
      memberPhotoUrl: `${uploadsOrigin}/uploads/photos/me.jpg`,
      receiptPhotoUrl: undefined,
      rejectionReason: undefined,
      notificationStatus: 'sent',
      needsDag: true,
      resubmissionCount: 1,
      resubmittedAt: '2026-03-02T00:00:00Z',
    });
    expect(mapped.properties.length).toBe(1);
    expect(mapped.nominees[0]).toMatchObject({ id: '31', name: 'ন' });
  });

  it('toSubmissionDetail() keeps a null member_id as memberCode null', () => {
    expect(toSubmissionDetail({ ...apiDetail, member_id: null }).memberCode).toBeNull();
  });

  it('toMemberProfile() extends the detail with member-only sections', () => {
    const mapped = toMemberProfile({
      ...apiDetail,
      updated_at: '2026-03-04T00:00:00Z',
      reviewed_at: null,
      reviewed_by_name: null,
      fee_summary: { due_count: 2, paid_count: 5, due_total: 300, paid_total: 900 },
      installments: [
        { id: 41, year: 2026, month: 1, amount: 500, status: 'due', paid_at: null },
        { id: 42, year: 2026, month: 2, amount: 500, status: 'paid', paid_at: '2026-02-03' },
      ],
      picnic_payments: [
        {
          id: 51,
          total: 300,
          additional_count: 1,
          payment_date: '2026-01-10',
          receipt_no: null,
          payment_method: 'bkash',
        },
      ],
      audit_trail: [
        { id: 61, action: 'approve', detail: null, actor_name: 'Admin', created_at: '2026-03-03' },
      ],
    });
    expect(mapped).toMatchObject({
      memberCode: 'M-0003',
      updatedAt: '2026-03-04T00:00:00Z',
      reviewedAt: undefined,
      reviewedByName: undefined,
      feeSummary: { dueCount: 2, paidCount: 5, dueTotal: 300, paidTotal: 900 },
    });
    expect(mapped.installments).toEqual([
      { id: '41', year: 2026, month: 1, amount: 500, status: 'due', paidAt: undefined },
      { id: '42', year: 2026, month: 2, amount: 500, status: 'paid', paidAt: '2026-02-03' },
    ]);
    expect(mapped.picnicPayments).toEqual([
      {
        id: 51,
        total: 300,
        additionalCount: 1,
        paymentDate: '2026-01-10',
        receiptNo: null,
        paymentMethod: 'bkash',
      },
    ]);
    expect(mapped.auditTrail).toEqual([
      { id: 61, action: 'approve', detail: null, actorName: 'Admin', createdAt: '2026-03-03' },
    ]);
    expect(mapped.reviewedAt).toBeUndefined();
  });

  it('toMemberProfile() keeps a reviewed_at timestamp', () => {
    const mapped = toMemberProfile({
      ...apiDetail,
      updated_at: 'u',
      reviewed_at: '2026-03-05T00:00:00Z',
      reviewed_by_name: 'Boss',
      fee_summary: { due_count: 0, paid_count: 0, due_total: 0, paid_total: 0 },
      installments: [],
      picnic_payments: [],
      audit_trail: [],
    });
    expect(mapped.reviewedAt).toBe('2026-03-05T00:00:00Z');
    expect(mapped.reviewedByName).toBe('Boss');
  });
});
