import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { environment } from '../../../environments/environment';
import type { FormDataModel } from '../../core/models/registration.model';
import { RegistrationService } from '../../core/services/registration.service';
import {
  ApplicantService,
  toApplicationFormValue,
  type ApplicantApplication,
  type ApplicantDetailApi,
} from './applicant.service';

const BASE = `${environment.apiBaseUrl}/applicant/application`;

function detail(overrides: Record<string, unknown> = {}): ApplicantDetailApi {
  return {
    id: 7,
    full_name: 'Rahim',
    email: 'r@example.com',
    status: 'rejected',
    father_or_husband: 'F',
    mother: 'M',
    dob: '1990-01-01',
    nationality: 'BD',
    occupation: 'Teacher',
    nid: '1234567890',
    mobile: '01712345678',
    gender: 'male',
    permanent_house: '1',
    permanent_division: 'Dhaka',
    properties: [],
    nominees: [],
    member_photo_path: null,
    receipt_photo_path: null,
    ...overrides,
  } as unknown as ApplicantDetailApi;
}

function envelope(app: ApplicantDetailApi, extra: Record<string, unknown> = {}) {
  return {
    application: app,
    can_edit: true,
    rejection_reason: 'blurry photo',
    correction_fields: ['photo', 'nid'],
    reviews: [],
    ...extra,
  };
}

describe('ApplicantService', () => {
  let service: ApplicantService;
  let http: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    service = TestBed.inject(ApplicantService);
    http = TestBed.inject(HttpTestingController);
  });

  afterEach(() => http.verify());

  describe('getApplication', () => {
    it('GETs the applicant application and maps it', () => {
      let result!: ApplicantApplication;
      service.getApplication().subscribe((r) => (result = r));
      const req = http.expectOne(BASE);
      expect(req.request.method).toBe('GET');
      req.flush(envelope(detail({ resubmission_count: 2 })));

      expect(result.id).toBe('7');
      expect(result.fullName).toBe('Rahim');
      expect(result.status).toBe('rejected');
      expect(result.canEdit).toBe(true);
      expect(result.rejectionReason).toBe('blurry photo');
      expect(result.correctionFields).toEqual(['photo', 'nid']);
      expect(result.resubmissionCount).toBe(2);
      expect(result.photoUrl).toBeNull();
    });

    it('maps submittedAt/resubmittedAt from created_at/resubmitted_at', () => {
      let result!: ApplicantApplication;
      service.getApplication().subscribe((r) => (result = r));
      http
        .expectOne(BASE)
        .flush(
          envelope(
            detail({ created_at: '2026-11-01T10:00:00', resubmitted_at: '2026-11-09T12:00:00' }),
          ),
        );
      expect(result.submittedAt).toBe('2026-11-01T10:00:00');
      expect(result.resubmittedAt).toBe('2026-11-09T12:00:00');
    });

    it('defaults submittedAt/resubmittedAt to null and resubmissionCount to 0 when absent', () => {
      let result!: ApplicantApplication;
      service.getApplication().subscribe((r) => (result = r));
      http.expectOne(BASE).flush(envelope(detail()));
      expect(result.submittedAt).toBeNull();
      expect(result.resubmittedAt).toBeNull();
      expect(result.resubmissionCount).toBe(0);
    });

    it('drops unknown correction field keys from a newer backend', () => {
      let result!: ApplicantApplication;
      service.getApplication().subscribe((r) => (result = r));
      http.expectOne(BASE).flush(envelope(detail(), { correction_fields: ['photo', 'mystery'] }));
      expect(result.correctionFields).toEqual(['photo']);
    });

    it('builds a photo URL when a member photo exists', () => {
      let result!: ApplicantApplication;
      service.getApplication().subscribe((r) => (result = r));
      http.expectOne(BASE).flush(envelope(detail({ member_photo_path: 'photos/a b.jpg' })));
      expect(result.photoUrl).toContain('photos/a%20b.jpg');
      expect(result.formValue['memberPhoto']).toBe('stored:photos/a b.jpg');
    });

    it('maps reviews and keeps an empty list', () => {
      let result!: ApplicantApplication;
      service.getApplication().subscribe((r) => (result = r));
      http.expectOne(BASE).flush(
        envelope(detail(), {
          reviews: [
            {
              id: 3,
              round: 1,
              decision: 'rejected',
              reason: 'r',
              correction_fields: ['photo', 'unknown'],
              created_at: '2026-11-02T00:00:00',
            },
          ],
        }),
      );
      expect(result.reviews).toHaveLength(1);
      expect(result.reviews[0].id).toBe('3');
      expect(result.reviews[0].correctionFields).toEqual(['photo']);
    });

    it('propagates HTTP errors', () => {
      let status = 0;
      service.getApplication().subscribe({ error: (e: { status: number }) => (status = e.status) });
      http.expectOne(BASE).flush({ detail: 'nope' }, { status: 403, statusText: 'Forbidden' });
      expect(status).toBe(403);
    });
  });

  describe('update', () => {
    it('PUTs the multipart body built by RegistrationService and maps the response', () => {
      const body = new FormData();
      body.append('payload', '{}');
      const build = vi
        .spyOn(TestBed.inject(RegistrationService), 'buildMultipart')
        .mockReturnValue(body);
      const form = { fullName: 'Rahim' } as unknown as FormDataModel;

      let result!: ApplicantApplication;
      service.update(form).subscribe((r) => (result = r));
      const req = http.expectOne(BASE);
      expect(req.request.method).toBe('PUT');
      expect(req.request.body).toBe(body);
      expect(build).toHaveBeenCalledWith(form);
      req.flush(envelope(detail({ full_name: 'Karim' })));
      expect(result.fullName).toBe('Karim');
    });

    it('propagates validation errors', () => {
      vi.spyOn(TestBed.inject(RegistrationService), 'buildMultipart').mockReturnValue(
        new FormData(),
      );
      let status = 0;
      service
        .update({} as FormDataModel)
        .subscribe({ error: (e: { status: number }) => (status = e.status) });
      http.expectOne(BASE).flush({ detail: 'bad' }, { status: 422, statusText: 'Unprocessable' });
      expect(status).toBe(422);
    });
  });

  describe('resubmit', () => {
    it('POSTs an empty body to /resubmit and camel-cases the result', () => {
      let result: unknown;
      service.resubmit().subscribe((r) => (result = r));
      const req = http.expectOne(`${BASE}/resubmit`);
      expect(req.request.method).toBe('POST');
      expect(req.request.body).toEqual({});
      req.flush({ status: 'pending', resubmission_count: 3 });
      expect(result).toEqual({ status: 'pending', resubmissionCount: 3 });
    });

    it('propagates HTTP errors', () => {
      let status = 0;
      service.resubmit().subscribe({ error: (e: { status: number }) => (status = e.status) });
      http
        .expectOne(`${BASE}/resubmit`)
        .flush({ detail: 'x' }, { status: 409, statusText: 'Conflict' });
      expect(status).toBe(409);
    });
  });
});

describe('toApplicationFormValue', () => {
  it('maps nullable fields to safe defaults', () => {
    const v = toApplicationFormValue(detail());
    expect(v['hasWhatsapp']).toBe(false);
    expect(v['currentAddressAbroad']).toBe(false);
    expect(v['currentCountry']).toBe('');
    expect(v['urgentContactName']).toBe('');
    expect(v['paymentAccountId']).toBeNull();
    expect(v['memberPhoto']).toBe('');
    expect(v['receiptFileName']).toBe('');
    expect(v['propertyCount']).toBeNull();
    expect(v['declarationAccepted']).toBe(false);
    expect(v['permanentAddress']).toMatchObject({ house: '1', division: 'Dhaka', road: '' });
  });

  it('defaults submissionDate to today (ISO date) when the API has none', () => {
    expect(toApplicationFormValue(detail())['submissionDate']).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    expect(
      toApplicationFormValue(detail({ submission_date: '2026-01-02' }))['submissionDate'],
    ).toBe('2026-01-02');
  });

  it('maps properties with documents as stored files, and nominees', () => {
    const v = toApplicationFormValue(
      detail({
        receipt_photo_path: 'receipts/r.png',
        properties: [
          {
            property_type: ['land'],
            khatian_no: 'K1',
            dag_no_cs: '10',
            joint_owner_count: 2,
            applicable_docs: [{ doc_type: 'deed', file_path: 'docs/deed.pdf' }],
          },
        ],
        nominees: [{ name: 'N', relation: 'son', mobile: '017', address: null }],
      }),
    );
    expect(v['propertyCount']).toBe(1);
    const prop = (v['properties'] as Record<string, unknown>[])[0];
    expect(prop['khatianNo']).toBe('K1');
    expect(prop['dagNo']).toEqual({ cs: '10', rs: '' });
    expect(prop['applicableDocs']).toEqual([
      { type: 'deed', fileName: 'deed.pdf', fileDataUrl: 'stored:docs/deed.pdf' },
    ]);
    expect(v['nominees']).toEqual([{ name: 'N', relation: 'son', mobile: '017', address: '' }]);
    expect(v['receiptFileName']).toBe('r.png');
    expect(v['receiptFileDataUrl']).toBe('stored:receipts/r.png');
  });
});
