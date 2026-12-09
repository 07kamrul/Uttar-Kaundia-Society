import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, Router } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import {
  AttachmentMissingError,
  AttachmentService,
} from '../../../../core/services/attachment.service';
import type { SubmissionDetail } from '../../../../core/models/admin.model';
import { SubmissionDetailComponent } from './submission-detail.component';

const submission: SubmissionDetail = {
  id: '1',
  status: 'pending',
  fullName: 'JANE DOE',
  mobile: '01711111111',
  createdAt: '2026-01-01T00:00:00Z',
  fatherOrHusband: 'John Doe',
  mother: 'Mary Doe',
  dob: '1990-01-01',
  nationality: 'Bangladeshi',
  occupation: 'Engineer',
  nid: '1234567890',
  gender: 'female',
  email: 'jane@example.com',
  urgentContactName: 'John Doe',
  urgentContactRelation: 'father',
  urgentContactMobile: '01711111111',
  urgentContactAddress: 'Dhaka',
  properties: [
    {
      id: 'p1',
      propertyType: ['residential'],
      propertyTypeOther: null,
      khatianNo: '10',
      dagNoCs: null,
      dagNoRs: null,
      holdingNumber: null,
      landQuantity: '1.5',
      ownership: 'যৌথ',
      jointOwnerCount: 3,
      applicableDocs: [],
    },
  ],
  nominees: [
    { id: 'n1', name: 'John Doe', relation: 'father', mobile: '01711111111', sharePercentage: 60 },
    { id: 'n2', name: 'Sam Doe', relation: 'son', mobile: '01933333333', sharePercentage: 40 },
  ],
  admissionFee: '500',
  subscription: '60',
  receiptNo: '1',
  paymentMethod: 'cash',
};

describe('SubmissionDetailComponent (OnPush + memoized derived values)', () => {
  const attachmentLoad = vi.fn();
  const attachmentDownload = vi.fn();

  beforeAll(() => {
    // jsdom has no blob object URLs; previews created from fetched files need one.
    (URL as unknown as Record<string, unknown>)['createObjectURL'] = vi.fn(() => 'blob:preview');
    (URL as unknown as Record<string, unknown>)['revokeObjectURL'] = vi.fn();
  });

  beforeEach(() => {
    attachmentLoad.mockReset();
    attachmentDownload.mockReset();
  });

  function create() {
    TestBed.configureTestingModule({
      imports: [SubmissionDetailComponent],
      providers: [
        provideTranslateService(),
        {
          provide: ActivatedRoute,
          useValue: { snapshot: { paramMap: new Map([['id', '1']]) } },
        },
        { provide: Router, useValue: { navigate: vi.fn() } },
        {
          provide: AdminService,
          useValue: { getSubmission: () => of(submission), getReviewHistory: () => of([]) },
        },
        {
          provide: AttachmentService,
          useValue: { load: attachmentLoad, download: attachmentDownload },
        },
      ],
    });
    const fixture = TestBed.createComponent(SubmissionDetailComponent);
    fixture.detectChanges();
    fixture.detectChanges();
    return fixture;
  }

  it('renders the loaded submission', () => {
    const fixture = create();
    const text: string = fixture.nativeElement.textContent;
    expect(fixture.componentInstance.submission).not.toBeNull();
    expect(text).toContain('JANE DOE');
  });

  it('derives initials and emergency-contact facts from the submission', () => {
    const component = create().componentInstance;
    expect(component.applicantInitials).toBe('JD');
    expect(component.emergencyContact?.name).toBe('John Doe');
    // The emergency contact shares the applicant's mobile, which `samePerson`
    // treats as a match, and also appears among the nominees.
    expect(component.emergencyIsApplicant).toBe(true);
    expect(component.emergencyAlsoNominee).toBe(true);
    expect(component.nomineeShareTotal).toBe(100);
    expect(component.nomineeShareDeclared).toBe(true);
    expect(component.nomineeShareWarning).toBe(false);
  });

  it('shows every mobile through the phone link: international text, tel:+E.164 and a WhatsApp link', () => {
    const fixture = create();
    const root = fixture.nativeElement as HTMLElement;
    const links = root.querySelectorAll('app-phone-link');
    // applicant meta row + emergency contact + two nominees
    expect(links.length).toBe(4);
    const tel = [...root.querySelectorAll<HTMLAnchorElement>('app-phone-link a[href^="tel:"]')].map(
      (a) => a.getAttribute('href'),
    );
    expect(tel).toContain('tel:+8801711111111');
    expect(tel).toContain('tel:+8801933333333');
    expect(root.querySelector('a[href="https://wa.me/8801933333333"]')).not.toBeNull();
    expect(root.textContent).not.toContain('01711111111');
  });

  it('copies the E.164 number from the phone link, not the raw stored value', async () => {
    const writeText = vi.fn().mockResolvedValue(undefined);
    Object.defineProperty(navigator, 'clipboard', { value: { writeText }, configurable: true });
    try {
      const fixture = create();
      const button = fixture.nativeElement.querySelector(
        'app-phone-link button.phone-link-copy',
      ) as HTMLButtonElement;
      button.click();
      await fixture.whenStable();
      expect(writeText).toHaveBeenCalledWith('+8801711111111');
    } finally {
      Reflect.deleteProperty(navigator, 'clipboard');
    }
  });

  it('returns identical references for repeated derived reads', () => {
    const component = create().componentInstance;
    const first = component.emergencyContact;
    expect(component.emergencyContact).toBe(first);
    expect(component.nomineeShareTotal).toBe(component.nomineeShareTotal);
    expect(component.nomineeShareTotal).toBe(100);

    const property = component.submission!.properties[0];
    expect(component.propertySummary(property)).toBe(component.propertySummary(property));
  });

  it('sanitizes the preview frame URL only once per preview target', async () => {
    attachmentLoad.mockResolvedValue(new Blob(['%PDF'], { type: 'application/pdf' }));
    const component = create().componentInstance;
    const first = component.previewFrameUrl;
    expect(component.previewFrameUrl).toBe(first);

    component.openDocPreview({ id: 'd1', docType: 'deed', fileUrl: '/uploads/a.pdf' });
    await vi.waitFor(() => expect(component.previewImageUrl).toBe('blob:preview'));

    const next = component.previewFrameUrl;
    expect(next).not.toBe(first);
    expect(component.previewFrameUrl).toBe(next);
  });

  it('shows the app error UI when a PDF preview is missing, instead of the raw 404', async () => {
    const url = 'https://api.example.com/uploads/documents/member_1/missing.pdf';
    attachmentLoad.mockRejectedValue(new AttachmentMissingError(url));
    const component = create().componentInstance;

    component.openDocPreview({ id: 'd1', docType: 'deed', fileUrl: url });
    expect(component.previewLoading).toBe(true);

    await vi.waitFor(() => expect(component.previewError).not.toBe(''));
    expect(component.previewImageUrl).toBeNull();
    expect(component.isFileBroken(url)).toBe(true);
  });

  it('keeps image previews on <img> and reports a broken one through the error UI', () => {
    const url = 'https://api.example.com/uploads/photos/member_1/photo.jpg';
    const component = create().componentInstance;

    component.openDocPreview({ id: 'd1', docType: 'photo', fileUrl: url });
    expect(component.previewImageUrl).toBe(url);
    // Images never wait on a fetch: the <img> error event is the 404 signal.
    expect(attachmentLoad).not.toHaveBeenCalled();

    component.onPreviewImageError();
    expect(component.previewImageUrl).toBeNull();
    expect(component.previewError).not.toBe('');
    expect(component.isFileBroken(url)).toBe(true);
  });

  it('downloads through the attachment service and falls back in-app on a missing file', async () => {
    const url = 'https://api.example.com/uploads/documents/member_1/abc.pdf';
    attachmentDownload.mockRejectedValue(new AttachmentMissingError(url));
    const component = create().componentInstance;

    component.downloadDoc({ id: 'd1', docType: 'খাজনা/কর রশিদ', fileUrl: url });
    expect(attachmentDownload).toHaveBeenCalledWith(url, 'খাজনা-কর রশিদ.pdf');

    await vi.waitFor(() => expect(component.attachmentError).not.toBe(''));
    expect(component.isFileBroken(url)).toBe(true);
  });

  it('clears a previous attachment error when a new download starts', async () => {
    const component = create().componentInstance;
    attachmentDownload.mockRejectedValueOnce(new AttachmentMissingError('https://a/x.pdf'));
    component.downloadDoc({ id: 'd1', docType: 'deed', fileUrl: 'https://a/x.pdf' });
    await vi.waitFor(() => expect(component.attachmentError).not.toBe(''));

    attachmentDownload.mockResolvedValue(undefined);
    component.downloadDoc({ id: 'd1', docType: 'deed', fileUrl: 'https://a/x.pdf' });
    expect(component.attachmentError).toBe('');
  });

  it('collapses and re-expands a property without recomputing derived state', () => {
    const fixture = create();
    const component = fixture.componentInstance;
    expect(component.isPropertyExpanded('p1')).toBe(true);
    component.toggleProperty('p1');
    expect(component.isPropertyExpanded('p1')).toBe(false);
    component.toggleProperty('p1');
    expect(component.isPropertyExpanded('p1')).toBe(true);
    fixture.detectChanges();
    expect(component.submission!.id).toBe('1');
  });
});

describe('SubmissionDetailComponent review mode (pending queue)', () => {
  const attachmentLoad = vi.fn();
  const attachmentDownload = vi.fn();

  function createWithStatus(status: SubmissionDetail['status']) {
    TestBed.configureTestingModule({
      imports: [SubmissionDetailComponent],
      providers: [
        provideTranslateService(),
        { provide: ActivatedRoute, useValue: { snapshot: { paramMap: new Map([['id', '1']]) } } },
        { provide: Router, useValue: { navigate: vi.fn() } },
        {
          provide: AdminService,
          useValue: {
            getSubmission: () => of({ ...submission, status }),
            getReviewHistory: () => of([]),
          },
        },
        {
          provide: AttachmentService,
          useValue: { load: attachmentLoad, download: attachmentDownload },
        },
      ],
    });
    const fixture = TestBed.createComponent(SubmissionDetailComponent);
    fixture.detectChanges();
    fixture.detectChanges();
    return fixture;
  }

  it('a pending submission shows the full review mode (approve + reject actions)', () => {
    const fixture = createWithStatus('pending');
    const html: string = fixture.nativeElement.innerHTML;
    expect(html).toContain('sd-actions');
    expect(html).toContain('admin.submissionDetail.approveButton');
    expect(html).toContain('admin.submissionDetail.returnButton');
  });

  it('an approved submission renders read-only, without the review action bar', () => {
    const fixture = createWithStatus('approved');
    const html: string = fixture.nativeElement.innerHTML;
    expect(html).not.toContain('sd-actions');
    expect(html).not.toContain('admin.submissionDetail.approveButton');
    expect(html).not.toContain('admin.submissionDetail.returnButton');
  });
});
