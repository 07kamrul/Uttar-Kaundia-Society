import { signal } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { Subject, of, throwError, type Observable } from 'rxjs';
import { beforeEach, describe, expect, it } from 'vitest';
import bn from '../../../../public/i18n/bn.json';
import { AuthService } from '../../core/services/auth.service';
import { HelplineService, type Helpline } from '../../core/services/helpline.service';
import { ApplicantService, type ApplicantApplication } from './applicant.service';
import { ApplicationStatusPageComponent } from './application-status-page.component';

function app(overrides: Partial<ApplicantApplication> = {}): ApplicantApplication {
  return {
    id: '7',
    fullName: 'রহিম উদ্দিন',
    email: 'a@b.c',
    status: 'rejected',
    canEdit: true,
    rejectionReason: 'দলিলের ছবি অস্পষ্ট',
    correctionFields: ['documents', 'nid'],
    reviews: [
      {
        id: '1',
        round: 1,
        decision: 'rejected',
        reason: 'দলিলের ছবি অস্পষ্ট',
        correctionFields: ['documents'],
        createdAt: '2026-11-10T09:00:00Z',
      },
    ],
    resubmissionCount: 0,
    photoUrl: null,
    formValue: {},
    submittedAt: '2026-11-05T10:00:00Z',
    resubmittedAt: null,
    ...overrides,
  };
}

describe('ApplicationStatusPageComponent', () => {
  let source: () => Observable<ApplicantApplication>;
  const helpline = signal<Helpline>({
    phone: '+8801711111111',
    whatsapp: null,
    hoursText: null,
    enabled: true,
  });

  function create(): ComponentFixture<ApplicationStatusPageComponent> {
    TestBed.configureTestingModule({
      providers: [
        provideRouter([]),
        provideTranslateService(),
        { provide: ApplicantService, useValue: { getApplication: () => source() } },
        { provide: AuthService, useValue: { logout: () => undefined } },
        { provide: HelplineService, useValue: { helpline, ensureLoaded: () => undefined } },
      ],
    });
    const translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(ApplicationStatusPageComponent);
    fixture.detectChanges();
    return fixture;
  }

  const q = (f: ComponentFixture<unknown>, sel: string) =>
    (f.nativeElement as HTMLElement).querySelector(sel);
  const text = (f: ComponentFixture<unknown>) => (f.nativeElement as HTMLElement).textContent ?? '';

  beforeEach(() => TestBed.resetTestingModule());

  it('shows the loading state while the application is fetched', () => {
    source = () => new Subject<ApplicantApplication>();
    const f = create();
    expect(q(f, '[aria-busy="true"]')).not.toBeNull();
    expect(text(f)).toContain('আপনার আবেদন লোড হচ্ছে…');
  });

  it('shows an error with a retry that loads again', () => {
    let calls = 0;
    source = () => (++calls === 1 ? throwError(() => new Error('offline')) : of(app()));
    const f = create();
    expect(text(f)).toContain('আবেদন লোড করা যায়নি');
    (q(f, 'app-load-error button') as HTMLButtonElement).click();
    f.detectChanges();
    expect(calls).toBe(2);
    expect(q(f, '[data-state="needsCorrection"]')).not.toBeNull();
  });

  it('needs correction: reason box, sections to fix and the correct-and-resubmit CTA', () => {
    source = () => of(app());
    const f = create();
    expect(q(f, '[data-state="needsCorrection"]')).not.toBeNull();
    expect(q(f, '[data-testid="reason-box"]')?.textContent).toContain('দলিলের ছবি অস্পষ্ট');
    const items = [
      ...(f.nativeElement as HTMLElement).querySelectorAll('[data-testid="fix-item"]'),
    ];
    expect(items.map((li) => li.textContent?.trim())).toEqual(['কাগজপত্র', 'জাতীয় পরিচয়পত্র']);
    const cta = q(f, '[data-testid="start-correction"]') as HTMLAnchorElement;
    expect(cta.getAttribute('href')).toBe('/application/edit');
  });

  it('under review: no correction CTA', () => {
    source = () => of(app({ canEdit: false, status: 'pending', reviews: [] }));
    const f = create();
    expect(q(f, '[data-state="underReview"]')).not.toBeNull();
    expect(q(f, '[data-testid="start-correction"]')).toBeNull();
    expect(text(f)).toContain('পর্যালোচনাধীন');
  });

  it('resubmitted: shows the corrected-application heading', () => {
    source = () => of(app({ canEdit: false, status: 'pending', resubmissionCount: 1 }));
    const f = create();
    expect(q(f, '[data-state="resubmitted"]')).not.toBeNull();
    expect(text(f)).toContain('আপনার সংশোধিত আবেদন পর্যালোচনাধীন');
  });

  it('renders the review-history timeline with the upcoming approval', () => {
    source = () => of(app());
    const f = create();
    const steps = [
      ...(f.nativeElement as HTMLElement).querySelectorAll('[data-testid="history-entry"]'),
    ];
    expect(steps.map((s) => s.getAttribute('data-kind'))).toEqual([
      'submitted',
      'returned',
      'approved',
    ]);
    expect(steps[2].getAttribute('data-state')).toBe('upcoming');
  });

  it('offers a call button to the society helpline', () => {
    source = () => of(app());
    const f = create();
    const call = q(f, '[data-testid="help-card-call"]') as HTMLAnchorElement;
    expect(call.getAttribute('href')).toBe('tel:+8801711111111');
    expect(call.textContent).toContain('ফোন করুন');
  });
});
