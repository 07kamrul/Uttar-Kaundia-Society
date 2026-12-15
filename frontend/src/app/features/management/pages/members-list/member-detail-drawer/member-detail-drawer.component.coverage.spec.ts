import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { Observable, of, Subject, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../../public/i18n/bn.json';
import { AdminService } from '../../../../../core/services/admin.service';
import type { MemberProfile } from '../../../../../core/models/admin.model';
import { MemberDetailDrawerComponent } from './member-detail-drawer.component';

const baseProfile: MemberProfile = {
  id: '1',
  memberId: null,
  status: 'approved',
  fullName: ' jane doe',
  mobile: '01711111111',
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-02-01T00:00:00Z',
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
  properties: [],
  nominees: [],
  admissionFee: '500',
  subscription: '60',
  receiptNo: '1',
  paymentMethod: 'cash',
  feeSummary: { dueCount: 0, paidCount: 0, dueTotal: 0, paidTotal: 0 },
  installments: [],
  picnicPayments: [],
  auditTrail: [],
};

const richProfile: MemberProfile = {
  ...baseProfile,
  memberId: 'UKAMKS-9',
  memberPhotoUrl: '/uploads/photo.jpg',
  receiptPhotoUrl: '/uploads/receipt.jpg',
  memberSignature: '/uploads/sig.png',
  currentHouse: '12',
  currentRoad: '3',
  permanentDistrict: 'Dhaka',
  reviewedAt: '2026-01-05T00:00:00Z',
  reviewedByName: 'Admin',
  feeSummary: { dueCount: 2, paidCount: 1, dueTotal: 120, paidTotal: 60 },
  properties: [
    {
      id: 'p1',
      propertyType: ['land'],
      holdingNumber: 'H1',
      khatianNo: 'K1',
      dagNoCs: 'C1',
      dagNoRs: 'R1',
      ownership: 'single',
      landQuantity: '5',
      myShareQuantity: '5',
      applicableDocs: [
        { id: 'd1', docType: 'deed', fileUrl: '/uploads/deed.pdf' },
        { id: 'd2', docType: 'none', fileUrl: null },
      ],
    },
    { id: 'p2', propertyType: [], applicableDocs: [] },
  ],
  nominees: [{ id: 'nm1', name: 'Nom', relation: 'son', mobile: '01800000000' }],
  installments: [
    { id: 'i1', year: 2026, month: 1, amount: 60, status: 'paid', paidAt: '2026-01-10T00:00:00Z' },
    { id: 'i2', year: 2026, month: 2, amount: 60, status: 'due' },
  ],
  picnicPayments: [
    { id: 1, total: 500, additionalCount: 2, paymentDate: '2026-01-01', receiptNo: 'R9', paymentMethod: 'cash' },
    { id: 2, total: 300, additionalCount: 0, paymentDate: '2026-01-02', receiptNo: null, paymentMethod: null },
  ],
  auditTrail: [
    { id: 1, action: 'approved', detail: 'ok', actorName: 'Admin', createdAt: '2026-01-05T00:00:00Z' },
    { id: 2, action: 'created', detail: null, actorName: null, createdAt: '2026-01-01T00:00:00Z' },
  ],
} as MemberProfile;

function create(getMemberProfile: () => Observable<MemberProfile>, canManage = false) {
  TestBed.configureTestingModule({
    providers: [provideTranslateService(), { provide: AdminService, useValue: { getMemberProfile } }],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(MemberDetailDrawerComponent);
  fixture.componentRef.setInput('memberId', '1');
  fixture.componentRef.setInput('canManageInstallments', canManage);
  fixture.detectChanges();
  fixture.detectChanges();
  return fixture;
}

const el = (f: ComponentFixture<MemberDetailDrawerComponent>) => f.nativeElement as HTMLElement;

describe('MemberDetailDrawerComponent template coverage', () => {
  it('renders the loading skeleton while the profile request is pending', () => {
    const fixture = create(() => new Subject<MemberProfile>());
    expect(el(fixture).querySelector('app-section-loader')).not.toBeNull();
  });

  it('renders the error box and retries via the retry button', () => {
    const getMemberProfile = vi.fn(() => throwError(() => new Error('x')));
    const fixture = create(getMemberProfile);
    const retry = el(fixture).querySelector('.error-box button') as HTMLButtonElement;
    expect(retry).not.toBeNull();
    retry.click();
    expect(getMemberProfile).toHaveBeenCalledTimes(2);
  });

  it('renders a fully populated approved profile with docs, tables and audit', () => {
    const fixture = create(() => of(richProfile), true);
    const root = el(fixture);
    expect(root.querySelector('img.md-avatar')).not.toBeNull();
    expect(root.querySelectorAll('.drawer-doc').length).toBe(4);
    expect(root.querySelectorAll('[data-testid="month-dot"]').length).toBe(2);
    expect(root.querySelectorAll('.drawer-card').length).toBe(3);
    expect(root.querySelectorAll('.drawer-audit li em').length).toBe(1);
    expect(root.textContent).toContain('12, 3');
    expect(root.textContent).toContain('UKAMKS-9');
  });

  it('renders empty sections and fallback avatar for a bare approved profile', () => {
    const fixture = create(() => of(baseProfile));
    const root = el(fixture);
    expect(root.querySelector('.md-avatar-fallback')?.textContent).toContain('J');
    expect(root.querySelectorAll('.drawer-empty').length).toBe(5);
    expect(root.querySelector('.md-footer')).toBeNull();
  });

  it('renders a rejected profile with its reason and no dues summary', () => {
    const fixture = create(() =>
      of({ ...baseProfile, status: 'rejected', rejectionReason: 'Bad docs', urgentContactName: '' } as MemberProfile),
    );
    expect(el(fixture).querySelector('.md-dues')).toBeNull();
    expect(el(fixture).textContent).toContain('Bad docs');
  });

  it('emits closed from the close button, backdrop and escape key', () => {
    const fixture = create(() => of(baseProfile));
    const closed = vi.fn();
    fixture.componentInstance.closed.subscribe(closed);
    (el(fixture).querySelector('.drawer-header button') as HTMLButtonElement).click();
    (el(fixture).querySelector('.drawer-backdrop') as HTMLElement).click();
    (el(fixture).querySelector('.drawer-panel') as HTMLElement).click();
    document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape' }));
    expect(closed).toHaveBeenCalledTimes(3);
  });

  it('emits manageInstallments with the profile id from the footer button', () => {
    const fixture = create(() => of(richProfile), true);
    const emitted = vi.fn();
    fixture.componentInstance.manageInstallments.subscribe(emitted);
    (el(fixture).querySelector('.md-footer button') as HTMLButtonElement).click();
    expect(emitted).toHaveBeenCalledWith('1');
  });
});
