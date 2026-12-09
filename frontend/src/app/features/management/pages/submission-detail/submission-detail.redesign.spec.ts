import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, Router } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { AttachmentService } from '../../../../core/services/attachment.service';
import type { SubmissionDetail } from '../../../../core/models/admin.model';
import { SubmissionDetailComponent } from './submission-detail.component';

const base: SubmissionDetail = {
  id: '7',
  status: 'pending',
  fullName: 'RAHIM UDDIN',
  mobile: '01711111111',
  createdAt: '2026-01-01T00:00:00Z',
  fatherOrHusband: 'Karim',
  mother: 'Amena',
  dob: '1980-01-01',
  nationality: 'Bangladeshi',
  occupation: 'Farmer',
  nid: '1978451236985',
  gender: 'male',
  email: '',
  properties: [
    { id: 'p1', propertyType: ['plot'], khatianNo: '12', applicableDocs: [] },
    { id: 'p2', propertyType: ['plot'], khatianNo: '13', applicableDocs: [] },
  ],
  nominees: [],
  admissionFee: '1000',
  subscription: '200',
  receiptNo: 'BKA8811C',
  paymentMethod: 'bkash',
};

describe('SubmissionDetailComponent redesign (sticky header + decision dialogs)', () => {
  const navigate = vi.fn();
  let admin: {
    getSubmission: ReturnType<typeof vi.fn>;
    getReviewHistory: ReturnType<typeof vi.fn>;
    approveSubmission: ReturnType<typeof vi.fn>;
    rejectSubmission: ReturnType<typeof vi.fn>;
  };

  function create(overrides: Partial<SubmissionDetail> = {}) {
    admin = {
      getSubmission: vi.fn(() => of({ ...base, ...overrides })),
      getReviewHistory: vi.fn(() => of([])),
      approveSubmission: vi.fn(() => of({})),
      rejectSubmission: vi.fn(() => of({ emailSent: true })),
    };
    TestBed.configureTestingModule({
      imports: [SubmissionDetailComponent],
      providers: [
        provideTranslateService(),
        { provide: ActivatedRoute, useValue: { snapshot: { paramMap: new Map([['id', '7']]) } } },
        { provide: Router, useValue: { navigate } },
        { provide: AdminService, useValue: admin },
        { provide: AttachmentService, useValue: { load: vi.fn(), download: vi.fn() } },
      ],
    });
    const fixture = TestBed.createComponent(SubmissionDetailComponent);
    fixture.detectChanges();
    fixture.detectChanges();
    return fixture;
  }

  const q = (root: HTMLElement, sel: string) => root.querySelector(sel) as HTMLElement | null;

  beforeEach(() => navigate.mockReset());

  it('renders a sticky header with the name, a worded status chip and both actions', () => {
    // Arrange + Act
    const root = create().nativeElement as HTMLElement;
    const header = q(root, '[data-testid="sd-header"]')!;

    // Assert
    expect(header).not.toBeNull();
    expect(header.textContent).toContain('RAHIM UDDIN');
    expect(q(header, '[data-testid="sd-status"]')!.textContent).toContain(
      'admin.statusLabels.pending',
    );
    expect(q(header, '[data-testid="sd-return"]')!.textContent).toContain(
      'admin.submissionDetail.returnButton',
    );
    expect(q(header, '[data-testid="sd-approve"]')).not.toBeNull();
  });

  it('hides the header actions once the application is decided', () => {
    const root = create({ status: 'approved', memberCode: 'KAM-2026-0001' })
      .nativeElement as HTMLElement;
    expect(q(root, '[data-testid="sd-return"]')).toBeNull();
    expect(q(root, '[data-testid="sd-approve"]')).toBeNull();
    expect(q(root, '[data-testid="sd-header"]')!.textContent).toContain('KAM-2026-0001');
  });

  it('back button returns to the queue', () => {
    const fixture = create();
    q(fixture.nativeElement, '[data-testid="sd-back"]')!.click();
    expect(navigate).toHaveBeenCalledWith(['/submissions']);
  });

  it('return dialog keeps confirm disabled until a reason is typed', () => {
    // Arrange
    const fixture = create();
    const root = fixture.nativeElement as HTMLElement;
    q(root, '[data-testid="sd-return"]')!.click();
    fixture.detectChanges();
    const confirm = () => q(root, '.modal-actions .btn-danger') as HTMLButtonElement;

    // Assert: empty and whitespace-only reasons cannot be confirmed
    expect(confirm().disabled).toBe(true);
    fixture.componentInstance.rejectReason = '   ';
    fixture.componentInstance['cdr'].markForCheck();
    fixture.detectChanges();
    expect(confirm().disabled).toBe(true);

    // Act: a real reason enables it and is sent with the correction sections
    fixture.componentInstance.rejectReason = 'ছবি অস্পষ্ট';
    fixture.componentInstance['cdr'].markForCheck();
    fixture.detectChanges();
    expect(confirm().disabled).toBe(false);
    confirm().click();
    expect(admin.rejectSubmission).toHaveBeenCalledWith('7', 'ছবি অস্পষ্ট', []);
  });

  it('never calls the server for a return without a reason', () => {
    const component = create().componentInstance;
    component.rejectReason = '  ';
    component.reject();
    expect(admin.rejectSubmission).not.toHaveBeenCalled();
    expect(component.actionError).not.toBe('');
  });

  it('return dialog lists the sections the applicant must fix', () => {
    const fixture = create();
    const root = fixture.nativeElement as HTMLElement;
    q(root, '[data-testid="sd-return"]')!.click();
    fixture.detectChanges();
    expect(q(root, 'app-correction-fields-picker')).not.toBeNull();
  });

  it('approve dialog shows a summary of what approval does', () => {
    // Arrange
    const fixture = create();
    const root = fixture.nativeElement as HTMLElement;

    // Act
    q(root, '[data-testid="sd-approve"]')!.click();
    fixture.detectChanges();

    // Assert
    const summary = q(root, '[data-testid="approve-summary"]')!;
    expect(summary).not.toBeNull();
    expect(summary.textContent).toContain('RAHIM UDDIN');
    expect(summary.textContent).toContain('admin.submissionDetail.approveSummary.outcome');
    expect(fixture.componentInstance.feeTotal).toBe(1200);
    q(root, '.modal-actions .btn-primary')!.click();
    expect(admin.approveSubmission).toHaveBeenCalledWith('7');
  });

  it('feeTotal is null when a fee is not a number', () => {
    const component = create({ subscription: 'n/a' }).componentInstance;
    expect(component.feeTotal).toBeNull();
  });
});
