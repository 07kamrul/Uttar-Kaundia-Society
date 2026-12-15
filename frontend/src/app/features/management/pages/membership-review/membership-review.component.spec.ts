import { TestBed } from '@angular/core/testing';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { AdminService } from '../../../../core/services/admin.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import {
  GovernanceService,
  type MembershipApplication,
} from '../../../../core/services/governance.service';
import { MembershipReviewComponent } from './membership-review.component';

const app = (overrides: Partial<MembershipApplication> = {}): MembershipApplication => ({
  id: 1,
  application_no: 'APP-0001',
  full_name: 'কামরুল হাসান',
  father_name: 'পিতা',
  mother_name: 'মাতা',
  mobile: '01711111111',
  email: 'x@example.com',
  ownership_type: 'general',
  has_nid_document: true,
  has_ownership_document: true,
  consent: true,
  status: 'received',
  submitted_at: '2026-01-01T00:00:00Z',
  sla_due_at: '2026-01-11T00:00:00Z',
  sla: { state: 'met', days_remaining: 5 },
  timeline: [{ event: 'submitted', at: '2026-01-01T00:00:00Z', actor: 'কামরুল' }],
  ...overrides,
});

function render(rows: MembershipApplication[] = [app()], consoleOn = false) {
  const listApplications = vi.fn(() => of(rows));
  const startReview = vi.fn(() => of(app()));
  const approveApplication = vi.fn(() => of(app()));
  const rejectApplication = vi.fn(() => of(app()));
  const applicationLetter = vi.fn(() => of(new Blob(['pdf'], { type: 'application/pdf' })));
  TestBed.configureTestingModule({
    imports: [MembershipReviewComponent],
    providers: [
      provideTranslateService(),
      { provide: FeatureFlagService, useValue: { isEnabled: () => consoleOn } },
      { provide: AdminService, useValue: { listApplications } },
      {
        provide: GovernanceService,
        useValue: { startReview, approveApplication, rejectApplication, applicationLetter },
      },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(MembershipReviewComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return {
    fixture,
    el,
    listApplications,
    startReview,
    approveApplication,
    rejectApplication,
    applicationLetter,
  };
}

describe('MembershipReviewComponent', () => {
  it('lists the applications with status and SLA tones', () => {
    const { fixture, el, listApplications } = render();
    expect(fixture.componentRef.instance.applications().length).toBe(1);
    expect(fixture.componentRef.instance.loading()).toBe(false);
    expect(listApplications).toHaveBeenCalledWith(undefined, undefined);
    expect(el.textContent).toContain('APP-0001');
    expect(el.textContent).toContain('কামরুল হাসান');
    expect(fixture.componentRef.instance.statusTone('approved')).toBe('good');
    expect(fixture.componentRef.instance.statusTone('rejected')).toBe('bad');
    expect(fixture.componentRef.instance.statusTone('under_review')).toBe('warn');
    expect(fixture.componentRef.instance.statusTone('received')).toBe('neutral');
    expect(fixture.componentRef.instance.slaTone({ state: 'met', days_remaining: 1 })).toBe('good');
    expect(fixture.componentRef.instance.slaTone({ state: 'overdue', days_remaining: 0 })).toBe(
      'bad',
    );
    expect(fixture.componentRef.instance.slaTone({ state: 'due_soon', days_remaining: 1 })).toBe(
      'warn',
    );
    expect(fixture.componentRef.instance.slaTone({ state: 'on_track', days_remaining: 9 })).toBe(
      'neutral',
    );
  });

  it('shows the empty message when nothing is queued', () => {
    const { fixture, el } = render([]);
    expect(el.textContent).toContain('এই তালিকায় কোনো আবেদন নেই');
    expect(fixture.componentRef.instance.applications()).toEqual([]);
  });

  it('hides the load error state and keeps the page usable when loading fails', () => {
    TestBed.configureTestingModule({
      imports: [MembershipReviewComponent],
      providers: [
        provideTranslateService(),
        { provide: FeatureFlagService, useValue: { isEnabled: () => false } },
        {
          provide: AdminService,
          useValue: { listApplications: () => throwError(() => new Error('x')) },
        },
        { provide: GovernanceService, useValue: {} },
      ],
    });
    const translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(MembershipReviewComponent);
    fixture.detectChanges();
    expect(fixture.componentRef.instance.loading()).toBe(false);
    expect(fixture.componentRef.instance.applications()).toEqual([]);
  });

  it('reloads when a status filter is picked', () => {
    const { fixture, listApplications } = render();
    fixture.componentRef.instance.filter.set('received');
    fixture.componentRef.instance.load();
    expect(listApplications).toHaveBeenLastCalledWith('received', undefined);
  });

  it('opens the detail row and closes it again', () => {
    const { fixture, el } = render();
    fixture.componentRef.instance.toggleDetail(1);
    fixture.detectChanges();
    expect(fixture.componentRef.instance.openId()).toBe(1);
    expect(el.textContent).toContain('পিতা');
    fixture.componentRef.instance.toggleDetail(1);
    expect(fixture.componentRef.instance.openId()).toBeNull();
  });

  it('starts a review and reloads the queue', () => {
    const { fixture, startReview, listApplications } = render();
    const before = listApplications.mock.calls.length;
    fixture.componentRef.instance.startReview(app());
    expect(startReview).toHaveBeenCalledWith(1);
    expect(listApplications.mock.calls.length).toBeGreaterThan(before);
  });

  it('approves a general-class application and reloads', () => {
    const { fixture, approveApplication } = render();
    fixture.componentRef.instance.approve(app({ status: 'under_review' }));
    expect(approveApplication).toHaveBeenCalledWith(1, 'general');
  });

  it('rejects with a reason and clears the form', () => {
    const { fixture, rejectApplication } = render();
    const c = fixture.componentRef.instance;
    c.rejectingId.set(1);
    c.rejectReason = ' ভুল তথ্য ';
    c.reject(app());
    expect(rejectApplication).toHaveBeenCalledWith(1, ' ভুল তথ্য ');
    expect(c.rejectReason).toBe('');
    expect(c.rejectingId()).toBeNull();
  });

  it('refuses to reject without a reason', () => {
    const { fixture, rejectApplication } = render();
    fixture.componentRef.instance.rejectReason = '   ';
    fixture.componentRef.instance.reject(app());
    expect(rejectApplication).not.toHaveBeenCalled();
  });

  it('downloads the application letter as a pdf blob', () => {
    const created: { anchor: HTMLAnchorElement | null } = { anchor: null };
    const originalCreate = document.createElement.bind(document);
    vi.spyOn(document, 'createElement').mockImplementation((tag: string) => {
      const node = originalCreate(tag);
      if (tag === 'a') created.anchor = node as HTMLAnchorElement;
      return node;
    });
    vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(() => {});
    const { fixture, applicationLetter } = render();
    fixture.componentRef.instance.downloadLetter(app());
    expect(applicationLetter).toHaveBeenCalledWith(1);
    expect(created.anchor?.download).toBe('APP-0001.pdf');
    vi.restoreAllMocks();
  });
});
