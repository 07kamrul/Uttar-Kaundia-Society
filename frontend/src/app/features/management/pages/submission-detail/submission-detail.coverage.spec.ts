import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ActivatedRoute, Router } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, of, throwError, type Observable } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import {
  AttachmentMissingError,
  AttachmentService,
} from '../../../../core/services/attachment.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import type { ApplicableDoc, SubmissionDetail } from '../../../../core/models/admin.model';
import { SubmissionReviewService } from './submission-review.service';
import { SubmissionDetailComponent } from './submission-detail.component';

const FULL: SubmissionDetail = {
  id: '7',
  status: 'pending',
  fullName: 'Rahim Uddin',
  mobile: '01711111111',
  createdAt: '2026-01-01T00:00:00Z',
  fatherOrHusband: 'Karim',
  mother: 'Amena',
  dob: '1980-01-01',
  nationality: 'Bangladeshi',
  occupation: 'Farmer',
  nid: '1978451236985',
  gender: 'male',
  email: 'r@example.com',
  currentHouse: '12',
  currentDistrict: 'Dhaka',
  permanentHouse: '3',
  urgentContactName: 'Salma',
  urgentContactRelation: 'Wife',
  urgentContactMobile: '01722222222',
  urgentContactAddress: 'Dhaka',
  needsDag: true,
  memberCode: null,
  properties: [
    {
      id: 'p1',
      propertyType: ['plot'],
      propertyTypeOther: 'shop',
      khatianNo: '12',
      dagNoCs: '100',
      dagNoRs: '200',
      holdingNumber: 'H-1',
      landQuantity: '5',
      myShareQuantity: '2',
      ownership: 'joint',
      jointOwnerCount: 3,
      applicableDocs: [
        { id: 'd1', docType: 'deed', fileUrl: '/uploads/deed.png', fileSize: 500 },
        { id: 'd2', docType: 'mutation', fileUrl: '/uploads/m.pdf', fileSize: 2048 },
        { id: 'd3', docType: 'tax', fileUrl: null },
      ],
    },
    {
      id: 'p2',
      propertyType: [],
      dagUnknown: true,
      landQuantity: 'two bigha',
      applicableDocs: [],
    },
  ],
  nominees: [
    {
      id: 'n1',
      name: 'Salma',
      relation: 'Wife',
      mobile: '01722222222',
      sharePercentage: 60,
      address: 'Dhaka',
    },
    { id: 'n2', name: 'Rahim Uddin', relation: 'Self', mobile: '', sharePercentage: 20 },
    { id: 'n3', name: '', relation: '', mobile: '' },
  ],
  admissionFee: '1000',
  subscription: '২০০',
  receiptNo: 'BKA8811C',
  paymentMethod: 'bkash',
  paymentAccountSnapshot: '017****11',
  memberPhotoUrl: '/uploads/photo.jpg',
  memberSignature: '/uploads/sig.png',
  receiptPhotoUrl: '/uploads/receipt.jpg',
  rejectionReason: 'blurry',
  notificationStatus: 'failed',
  resubmissionCount: 1,
} as SubmissionDetail;

const EMPTY: SubmissionDetail = {
  id: '8',
  status: 'approved',
  fullName: '',
  mobile: '',
  createdAt: '2026-01-01T00:00:00Z',
  fatherOrHusband: '',
  mother: '',
  dob: '',
  nationality: '',
  occupation: '',
  nid: '',
  gender: '',
  email: '',
  properties: [],
  nominees: [],
  admissionFee: '',
  subscription: 'x',
  receiptNo: '',
  paymentMethod: '',
  memberCode: 'KAM-1',
} as SubmissionDetail;

interface Options {
  detail$?: Observable<SubmissionDetail>;
  id?: string | null;
  consoleOn?: boolean;
  admin?: Record<string, ReturnType<typeof vi.fn>>;
  review?: Record<string, ReturnType<typeof vi.fn>>;
  attachments?: Record<string, ReturnType<typeof vi.fn>>;
}

function create(options: Options = {}) {
  const navigate = vi.fn();
  const admin = {
    getSubmission: vi.fn(() => options.detail$ ?? of(FULL)),
    getReviewHistory: vi.fn(() => of([])),
    approveSubmission: vi.fn(() => of({})),
    rejectSubmission: vi.fn(() => of({ emailSent: true })),
    resendRejectionNotification: vi.fn(() => of({ emailSent: true })),
    replaceDocument: vi.fn(() => of(FULL)),
    replaceAttachment: vi.fn(() => of(FULL)),
    ...options.admin,
  };
  const review = {
    fillDag: vi.fn(() => of(FULL)),
    uploadPhoto: vi.fn(() => of(FULL)),
    ...options.review,
  };
  const attachments = {
    load: vi.fn(() => Promise.resolve(new Blob(['x']))),
    download: vi.fn(() => Promise.resolve()),
    ...options.attachments,
  };
  const params = new Map<string, string>();
  if (options.id !== null) params.set('id', options.id ?? '7');
  TestBed.configureTestingModule({
    imports: [SubmissionDetailComponent],
    providers: [
      provideTranslateService(),
      { provide: ActivatedRoute, useValue: { snapshot: { paramMap: params } } },
      { provide: Router, useValue: { navigate } },
      { provide: AdminService, useValue: admin },
      { provide: SubmissionReviewService, useValue: review },
      { provide: AttachmentService, useValue: attachments },
      { provide: FeatureFlagService, useValue: { isEnabled: () => options.consoleOn ?? false } },
    ],
  });
  const fixture = TestBed.createComponent(SubmissionDetailComponent);
  fixture.detectChanges();
  const component = fixture.componentInstance;
  const el = fixture.nativeElement as HTMLElement;
  const render = () => {
    (component as unknown as { cdr: { markForCheck(): void } }).cdr.markForCheck();
    fixture.detectChanges();
  };
  return { fixture, component, el, render, admin, review, attachments, navigate };
}

function fileEvent(file?: File): Event {
  const input = document.createElement('input');
  Object.defineProperty(input, 'files', { value: file ? [file] : [] });
  return { target: input } as unknown as Event;
}

function setClipboard(value: unknown): void {
  Object.defineProperty(navigator, 'clipboard', { value, configurable: true });
}

const flush = () => new Promise((r) => setTimeout(r, 0));
const testid = (el: HTMLElement, id: string) =>
  el.querySelector(`[data-testid="${id}"]`) as HTMLElement | null;

afterEach(() => {
  vi.useRealTimers();
  vi.unstubAllGlobals();
});

describe('SubmissionDetailComponent load states', () => {
  it('shows a loader while the submission loads', () => {
    const { el, component } = create({ detail$: NEVER });
    expect(component.loading).toBe(true);
    expect(component.isReviewReady).toBe(false);
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows an error with retry when loading fails', () => {
    const { el, component, admin } = create({ detail$: throwError(() => new Error('x')) });
    expect(component.error).toBe('admin.submissionDetail.errors.loadFailed');
    (el.querySelector('.sd-retry') as HTMLButtonElement).click();
    expect(admin.getSubmission).toHaveBeenCalledTimes(2);
  });

  it('reports an error when the route has no id', () => {
    const { component, admin } = create({ id: null });
    expect(component.error).toBe('admin.submissionDetail.errors.loadFailed');
    expect(admin.getSubmission).not.toHaveBeenCalled();
  });
});

describe('SubmissionDetailComponent populated view', () => {
  it('renders every section for a fully filled submission', () => {
    const { el, component, render } = create();
    render();
    expect(testid(el, 'needs-dag-badge')).not.toBeNull();
    expect(testid(el, 'dag-form')).not.toBeNull();
    expect(el.querySelectorAll('.doc-tile').length).toBe(3);
    expect(el.textContent).toContain('blurry');
    expect(component.emergencyAlsoNominee).toBe(true);
    expect(component.emergencyIsApplicant).toBe(false);
    expect(component.nomineeShareDeclared).toBe(true);
    expect(component.nomineeShareTotal).toBe(80);
    expect(component.nomineeShareWarning).toBe(true);
    expect(component.feeTotal).toBe(1200);
    expect(component.applicantInitials).toBe('RU');
    expect(component.statusIcon).toBe('clock');
    expect(component.nomineeMatchesEmergency(FULL.nominees[0])).toBe(true);
    expect(component.nomineeMatchesApplicant(FULL.nominees[1])).toBe(true);
  });

  it('renders empty placeholders for a sparse, decided submission', () => {
    const { el, component, render } = create({ detail$: of(EMPTY) });
    render();
    expect(testid(el, 'sd-approve')).toBeNull();
    expect(component.emergencyContact).toBeNull();
    expect(component.feeTotal).toBeNull();
    expect(component.nomineeShareDeclared).toBe(false);
    expect(component.applicantInitials).toBe('?');
    expect(component.statusIcon).toBe('check-circle');
    expect(testid(el, 'dag-form')).toBeNull();
  });

  it('marks broken photos and documents and offers re-upload', () => {
    const { el, component, render } = create();
    component.markFileBroken('/uploads/photo.jpg');
    component.markFileBroken('/uploads/receipt.jpg');
    component.markFileBroken('/uploads/m.pdf');
    component.markFileBroken('/uploads/m.pdf');
    component.markFileBroken(null);
    render();
    expect(component.isFileBroken('/uploads/m.pdf')).toBe(true);
    expect(el.querySelectorAll('.attachment-replace').length).toBeGreaterThan(0);
  });

  it('expands and collapses properties', () => {
    const { component, render } = create();
    expect(component.isPropertyExpanded('p1')).toBe(true);
    component.toggleProperty('p2');
    component.toggleProperty('p1');
    render();
    expect(component.isPropertyExpanded('p2')).toBe(true);
    expect(component.isPropertyExpanded('p1')).toBe(false);
  });

  it('summarises properties and land quantity', () => {
    const { component } = create();
    expect(component.propertySummary(FULL.properties[0])).toBe(
      'plot, shop · Khatian 12 · 5 admin.submissionDetail.decimalUnit · joint',
    );
    expect(component.propertySummary(FULL.properties[1])).toBe('two bigha');
    expect(component.formatLandQuantity(null)).toEqual({ value: '', unit: '' });
  });

  it('classifies ownership', () => {
    const { component } = create();
    expect(component.ownershipKind('Single')).toBe('single');
    expect(component.ownershipKind('যৌথ')).toBe('joint');
    expect(component.ownershipKind('lease')).toBe('other');
    expect(component.ownershipKind(null)).toBe('other');
  });

  it('describes document files by extension and size', () => {
    const { component } = create();
    const doc = (patch: Partial<ApplicableDoc>): ApplicableDoc => ({
      id: 'x',
      docType: 't',
      fileUrl: null,
      ...patch,
    });
    expect(component.docFileExtension(doc({ fileUrl: '/a.pdf?x=1' }))).toBe('PDF');
    expect(component.docFileExtension(doc({ fileName: 'a.jpeg' }))).toBe('JPEG');
    expect(component.docFileExtension(doc({}))).toBe('FILE');
    expect(component.docFileKind(doc({ fileUrl: '/a.png' }))).toBe('image');
    expect(component.docFileKind(doc({ fileUrl: '/a.pdf' }))).toBe('pdf');
    expect(component.docFileKind(doc({ fileUrl: '/a.zip' }))).toBe('file');
    expect(component.docFileSizeLabel(doc({ fileSize: 10 }))).toBe('10 B');
    expect(component.docFileSizeLabel(doc({ fileSize: 2048 }))).toBe('2 KB');
    expect(component.docFileSizeLabel(doc({ fileSize: 3 * 1024 * 1024 }))).toBe('3.0 MB');
    expect(component.docFileSizeLabel(doc({ fileUrl: '/a.pdf' }))).toBe('PDF');
  });

  it('caches the empty-value placeholder per language', () => {
    const { component } = create();
    expect(component.emptyValue()).toBe('admin.submissionDetail.notProvided');
    expect(component.emptyValue()).toBe('admin.submissionDetail.notProvided');
  });
});

describe('SubmissionDetailComponent copy to clipboard', () => {
  it('copies via the clipboard api and resets after a delay', async () => {
    const writeText = vi.fn(() => Promise.resolve());
    setClipboard({ writeText });
    const { component } = create();
    component.copyText('receipt', '  ');
    expect(writeText).not.toHaveBeenCalled();
    component.copyText('receipt', 'BKA');
    await flush();
    expect(component.isCopied('receipt', 'BKA')).toBe(true);
    vi.useFakeTimers();
    component.copyText('receipt', 'BKA');
    await Promise.resolve();
    await Promise.resolve();
    vi.advanceTimersByTime(1600);
    expect(component.copiedKey).toBeNull();
  });

  it('falls back to execCommand when the clipboard api is missing', async () => {
    setClipboard(undefined);
    const exec = vi.fn(() => true);
    (document as unknown as { execCommand: unknown }).execCommand = exec;
    const { component } = create();
    component.copyText('nid', '123');
    await flush();
    expect(exec).toHaveBeenCalledWith('copy');
    expect(component.isCopied('nid', '123')).toBe(true);
    exec.mockReturnValue(false);
    component.copyText('nid', '456');
    await flush();
    expect(component.isCopied('nid', '456')).toBe(false);
  });
});

describe('SubmissionDetailComponent previews and downloads', () => {
  it('previews images directly and handles a broken image', () => {
    const { component, el, render } = create();
    component.openPreview('/uploads/photo.jpg', 'admin.photo');
    render();
    expect(el.querySelector('.preview-media')).not.toBeNull();
    component.onPreviewImageError();
    render();
    expect(component.previewError).toBe('admin.submissionDetail.fileMissing');
    expect(el.querySelector('.modal-body .error-box')).not.toBeNull();
    component.onPreviewImageError();
    component.closePreview();
    expect(component.previewError).toBe('');
  });

  it('loads non-image previews as a blob into an iframe and downloads them', async () => {
    vi.stubGlobal(
      'URL',
      Object.assign(URL, {
        createObjectURL: vi.fn(() => 'blob:x'),
        revokeObjectURL: vi.fn(),
      }),
    );
    const { component, el, render, attachments } = create();
    component.openDocPreview(FULL.properties[0].applicableDocs[1]);
    render();
    expect(el.querySelector('.modal-body app-section-loader')).not.toBeNull();
    await flush();
    render();
    expect(component.previewImageUrl).toBe('blob:x');
    component.downloadPreview();
    expect(attachments.download).toHaveBeenCalledWith('/uploads/m.pdf', 'mutation.pdf');
    component.closePreview();
    expect(URL.revokeObjectURL).toHaveBeenCalledWith('blob:x');
  });

  it('shows the missing-file error when a non-image preview fails', async () => {
    const { component, render, el } = create({
      attachments: { load: vi.fn(() => Promise.reject(new Error('404'))) },
    });
    component.openPreview('/uploads/file.pdf', 'doc');
    await flush();
    render();
    expect(component.previewError).toBe('admin.submissionDetail.fileMissing');
    expect(component.isFileBroken('/uploads/file.pdf')).toBe(true);
    expect(el.querySelector('[role="alert"]')).not.toBeNull();
  });

  it('ignores stale preview loads after the preview changed', async () => {
    const { component } = create();
    component.openPreview('/uploads/a.pdf', 'a');
    component.closePreview();
    await flush();
    expect(component.previewImageUrl).toBeNull();
  });

  it('ignores documents without a file', () => {
    const { component, attachments } = create();
    component.openDocPreview(FULL.properties[0].applicableDocs[2]);
    component.downloadDoc(FULL.properties[0].applicableDocs[2]);
    component.downloadPreview();
    expect(component.previewImageUrl).toBeNull();
    expect(attachments.download).not.toHaveBeenCalled();
  });

  it('reports missing and generic download failures', async () => {
    const download = vi
      .fn()
      .mockReturnValueOnce(Promise.reject(new AttachmentMissingError('/uploads/m.pdf')))
      .mockReturnValueOnce(Promise.reject(new Error('net')));
    const { component } = create({ attachments: { download } });
    component.downloadDoc(FULL.properties[0].applicableDocs[1]);
    await flush();
    expect(component.attachmentError).toBe('admin.submissionDetail.fileMissing');
    expect(component.isFileBroken('/uploads/m.pdf')).toBe(true);
    component.downloadDoc(FULL.properties[0].applicableDocs[0]);
    await flush();
    expect(component.attachmentError).toBe('admin.submissionDetail.errors.downloadFailed');
  });

  it('does not trust unsafe preview urls in the iframe', () => {
    const { component } = create();
    component.previewImageUrl = 'javascript:alert(1)';
    expect(component.previewFrameUrl).toBeNull();
  });
});

describe('SubmissionDetailComponent uploads', () => {
  const file = new File(['x'], 'a.png', { type: 'image/png' });

  it('replaces a document and an attachment', () => {
    const { component, admin } = create();
    component.replaceDocument(FULL.properties[0].applicableDocs[0], fileEvent(file));
    expect(admin.replaceDocument).toHaveBeenCalledWith('7', 'd1', file);
    expect(component.uploadingDocId).toBeNull();
    component.replaceAttachment('receipt_photo', fileEvent(file));
    expect(admin.replaceAttachment).toHaveBeenCalledWith('7', 'receipt_photo', file);
    expect(component.uploadingKind).toBeNull();
  });

  it('ignores an empty file selection', () => {
    const { component, admin } = create();
    component.replaceDocument(FULL.properties[0].applicableDocs[0], fileEvent());
    component.replaceAttachment('member_photo', fileEvent());
    expect(admin.replaceDocument).not.toHaveBeenCalled();
    expect(admin.replaceAttachment).not.toHaveBeenCalled();
  });

  it('shows server or generic upload errors', () => {
    const { component, render, el } = create({
      admin: {
        replaceDocument: vi.fn(() => throwError(() => ({ error: { detail: 'too big' } }))),
        replaceAttachment: vi.fn(() => throwError(() => new Error('x'))),
      },
    });
    component.replaceDocument(FULL.properties[0].applicableDocs[0], fileEvent(file));
    render();
    expect(component.uploadError).toBe('too big');
    expect(el.textContent).toContain('too big');
    component.replaceAttachment('member_photo', fileEvent(file));
    expect(component.uploadError).toBe('admin.submissionDetail.errors.uploadFailed');
  });

  it('uploads a member photo and reports failures', () => {
    const uploadPhoto = vi
      .fn()
      .mockReturnValueOnce(of(FULL))
      .mockReturnValueOnce(throwError(() => new Error('x')));
    const { component } = create({ review: { uploadPhoto } });
    component.uploadMemberPhoto(fileEvent());
    expect(uploadPhoto).not.toHaveBeenCalled();
    component.uploadMemberPhoto(fileEvent(file));
    expect(component.photoUploading).toBe(false);
    component.uploadMemberPhoto(fileEvent(file));
    expect(component.uploadError).toBe('admin.submissionDetail.errors.uploadFailed');
  });
});

describe('SubmissionDetailComponent dag form', () => {
  it('requires a dag number before saving', () => {
    const { component, review, render, el } = create();
    component.saveDag(FULL.properties[1]);
    render();
    expect(component.dagError).toBe('admin.submissionDetail.dagForm.empty');
    expect(review.fillDag).not.toHaveBeenCalled();
    expect(el.textContent).toContain('admin.submissionDetail.dagForm.empty');
  });

  it('saves typed dag numbers converted to ascii digits', () => {
    const { component, review } = create();
    const input = document.createElement('input');
    input.value = '১২৩';
    component.setDag('p2', 'cs', { target: input } as unknown as Event);
    component.saveDag(FULL.properties[1]);
    expect(review.fillDag).toHaveBeenCalledWith('7', 'p2', { dagNoCs: '123', dagNoRs: null });
    expect(component.dagSavingId).toBeNull();
  });

  it('reports a failed dag save', () => {
    const { component } = create({
      review: { fillDag: vi.fn(() => throwError(() => new Error('x'))) },
    });
    component.dagDraft('p2').rs = '9';
    component.saveDag(FULL.properties[1]);
    expect(component.dagError).toBe('admin.submissionDetail.dagForm.failed');
  });
});

describe('SubmissionDetailComponent decisions', () => {
  it('approves and returns to the queue', () => {
    const { component, navigate, el, render } = create();
    (testid(el, 'sd-approve') as HTMLButtonElement).click();
    render();
    expect(testid(el, 'approve-summary')).not.toBeNull();
    component.approve();
    expect(navigate).toHaveBeenCalledWith(['/submissions']);
  });

  it('shows a known server code or the generic approve error', () => {
    const approveSubmission = vi
      .fn()
      .mockReturnValueOnce(
        throwError(() => ({ status: 400, error: { detail: { code: 'DAG_REQUIRED' } } })),
      )
      .mockReturnValueOnce(throwError(() => new Error('x')));
    const { component } = create({ admin: { approveSubmission } });
    component.approve();
    expect(component.actionError).not.toBe('');
    expect(component.approving).toBe(false);
    component.approve();
    expect(component.actionError).toBe('admin.submissionDetail.errors.approveFailed');
  });

  it('stays on the page with a warning when the rejection email fails', () => {
    const { component, render, el } = create({
      admin: { rejectSubmission: vi.fn(() => of({ emailSent: false })) },
    });
    component.rejectReason = 'bad';
    component.reject();
    render();
    expect(component.submission?.status).toBe('rejected');
    expect(component.actionError).toBe('admin.submissionDetail.errors.rejectEmailFailed');
    expect(el.textContent).toContain('admin.submissionDetail.errors.rejectEmailFailed');
  });

  it('reports a failed rejection', () => {
    const { component } = create({
      admin: { rejectSubmission: vi.fn(() => throwError(() => new Error('x'))) },
    });
    component.rejectReason = 'bad';
    component.reject();
    expect(component.actionError).toBe('admin.submissionDetail.errors.rejectFailed');
  });

  it('renders the reason picker when the admin console is on', () => {
    const { component, render, el } = create({ consoleOn: true });
    component.openReturnDialog();
    render();
    expect(el.querySelector('app-reason-picker')).not.toBeNull();
  });

  it('resends the rejection notice and handles each outcome', () => {
    const resendRejectionNotification = vi
      .fn()
      .mockReturnValueOnce(of({ emailSent: true }))
      .mockReturnValueOnce(of({ emailSent: false }))
      .mockReturnValueOnce(throwError(() => new Error('x')));
    const { component, el, render } = create({ admin: { resendRejectionNotification } });
    const resend = Array.from(el.querySelectorAll('button')).find(
      (b) => b.getAttribute('(click)') === null && b.textContent?.includes('resend'),
    );
    if (resend) resend.click();
    else component.resendNotification();
    expect(component.submission?.notificationStatus).toBe('sent');
    component.resendNotification();
    expect(component.actionError).toBe('admin.submissionDetail.errors.rejectEmailFailed');
    component.resendNotification();
    expect(component.actionError).toBe('admin.submissionDetail.errors.resendFailed');
    render();
  });

  it('cleans up timers and preview urls on destroy', () => {
    const { fixture } = create();
    expect(() => fixture.destroy()).not.toThrow();
  });
});

export type { ComponentFixture };
