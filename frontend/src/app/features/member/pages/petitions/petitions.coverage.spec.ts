import { ChangeDetectorRef, signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { GovernanceService } from '../../../../core/services/governance.service';
import { LanguageService } from '../../../../core/services/language.service';
import { PetitionsService, type Petition } from '../../../../core/services/petitions.service';
import { MemberPetitionsComponent } from './petitions.component';

function petition(overrides: Partial<Petition> = {}): Petition {
  return {
    id: 1,
    petitionNo: 'P-1',
    title: 'Fix drainage',
    justification: 'Flooding',
    submittedByMemberId: 3,
    signatureCount: 5,
    requiredCount: 10,
    signers: [],
    status: 'submitted',
    responseDue: '2026-02-01',
    sla: { state: 'on_track', days_remaining: 5 },
    committeeResponse: null,
    respondedAt: null,
    meetingId: null,
    createdAt: null,
    ...overrides,
  };
}

interface Options {
  mine?: () => Observable<{ items: Petition[]; total: number }>;
  constants?: () => Observable<unknown>;
}

function setup(opts: Options = {}) {
  const service = {
    myPetitions: vi.fn(
      opts.mine ??
        (() =>
          of({
            total: 5,
            items: [
              petition(),
              petition({ id: 2, status: 'responded', committeeResponse: 'Done', sla: { state: 'overdue', days_remaining: 0 } }),
              petition({ id: 3, status: 'rejected', responseDue: null, sla: { state: 'due_soon', days_remaining: 1 } }),
              petition({ id: 4, status: 'scheduled', signatureCount: 20, sla: null }),
              petition({ id: 5, status: 'under_review', requiredCount: 0, signatureCount: 0 }),
            ],
          })),
    ),
    createPetition: vi.fn((_input: object): Observable<unknown> => of({})),
    signPetition: vi.fn((id: number): Observable<Petition> => of(petition({ id, title: 'Signed' }))),
  };
  TestBed.configureTestingModule({
    imports: [MemberPetitionsComponent],
    providers: [
      provideTranslateService(),
      { provide: LanguageService, useValue: { lang: signal('en') } },
      {
        provide: GovernanceService,
        useValue: {
          constants: opts.constants ?? (() => of({ notice_periods: { petition_response_days: 14 } })),
        },
      },
      { provide: PetitionsService, useValue: service },
    ],
  });
  const fixture = TestBed.createComponent(MemberPetitionsComponent);
  fixture.detectChanges();
  const render = () => {
    fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
    fixture.detectChanges();
  };
  return { fixture, component: fixture.componentInstance, el: fixture.nativeElement as HTMLElement, service, render };
}

const httpError = (detail?: string) => () => throwError(() => ({ status: 409, error: detail ? { detail } : {} }));

afterEach(() => vi.restoreAllMocks());

describe('MemberPetitionsComponent list', () => {
  it('shows the loader while loading', () => {
    const { el } = setup({ mine: () => NEVER });
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows a retryable error and then the empty state; hides response-days when constants fail', () => {
    let fail = true;
    const { el, render, service } = setup({
      mine: () => (fail ? throwError(() => new Error('x')) : of({ total: 0, items: [] })),
      constants: () => throwError(() => new Error('x')),
    });
    expect(el.querySelectorAll('.gov-hero-side .ds-badge').length).toBe(1);
    fail = false;
    (el.querySelector('.retry-btn') as HTMLButtonElement).click();
    render();
    expect(service.myPetitions).toHaveBeenCalledTimes(2);
    expect(el.textContent).toContain('petitions.empty');
  });

  it('renders cards for every status, SLA and response variant', () => {
    const { el, component } = setup();
    expect(el.querySelectorAll('.gov-item').length).toBe(5);
    expect(el.querySelectorAll('.gov-item-note').length).toBe(1);
    expect(el.querySelectorAll('.pt-progress-pct-met').length).toBe(1);
    expect(el.querySelectorAll('.gov-hero-side .ds-badge').length).toBe(2);
    expect(component.progressPercent(petition({ requiredCount: 0, signatureCount: 2 }))).toBe(100);
    expect(component.progressPercent(petition({ requiredCount: 0, signatureCount: 0 }))).toBe(0);
  });

  it('formats dates including empty and invalid values', () => {
    const { component } = setup();
    expect(component.fmtDate(null)).toBe('—');
    expect(component.fmtDate('not-a-real-date')).toBe('not-a-real-date');
    expect(component.fmtDate('2026-01-01T10:00:00Z')).not.toBe('');
  });
});

describe('MemberPetitionsComponent create', () => {
  it('creates a petition and reloads', () => {
    const { component, service, render, el } = setup();
    component.newTitle = ' T ';
    component.newJustification = ' J ';
    el.querySelector('form')!.dispatchEvent(new Event('submit'));
    render();
    expect(service.createPetition).toHaveBeenCalledWith({ title: 'T', justification: 'J' });
    expect(component.newTitle).toBe('');
    expect(el.querySelector('.gov-success')?.textContent).toContain('petitions.createSuccess');
    expect(service.myPetitions).toHaveBeenCalledTimes(2);
  });

  it('shows create errors and ignores while saving', () => {
    const { component, service, render, el } = setup();
    service.createPetition.mockImplementation(httpError('Duplicate'));
    component.createPetition();
    render();
    expect(el.querySelector('.field-error')?.textContent).toContain('Duplicate');
    service.createPetition.mockImplementation(httpError());
    component.createPetition();
    expect(component.formError()).toBe('petitions.createError');
    component.saving.set(true);
    component.createPetition();
    expect(service.createPetition).toHaveBeenCalledTimes(2);
  });
});

describe('MemberPetitionsComponent sign', () => {
  it('signs by id, shows progress and replaces an existing signed entry', () => {
    const { component, service, render, el } = setup();
    component.signPetitionId = 7;
    el.querySelectorAll('form')[1].dispatchEvent(new Event('submit'));
    render();
    expect(service.signPetition).toHaveBeenCalledWith(7);
    expect(component.signPetitionId).toBeNull();
    expect(el.textContent).toContain('petitions.signedPetitions');
    expect(el.textContent).toContain('petitions.signSuccess');
    component.signPetitionId = 7;
    component.signById();
    component.signPetitionId = 8;
    component.signById();
    expect(component.signedPetitions().map((p) => p.id)).toEqual([8, 7]);
  });

  it('rejects invalid ids, ignores while signing and shows errors', () => {
    const { component, service, render, el } = setup();
    component.signPetitionId = null;
    component.signById();
    component.signPetitionId = -1;
    component.signById();
    component.signPetitionId = 3;
    component.signing.set(true);
    component.signById();
    expect(service.signPetition).not.toHaveBeenCalled();
    component.signing.set(false);
    service.signPetition.mockImplementation(httpError('Already signed'));
    component.signById();
    render();
    expect(el.querySelector('.field-error')?.textContent).toContain('Already signed');
    service.signPetition.mockImplementation(httpError());
    component.signById();
    expect(component.signErrorText()).toBe('petitions.signError');
  });

  it('shows the top-level error box when set', () => {
    const { component, render, el } = setup();
    component.error.set('Oops');
    render();
    expect(el.querySelector('.error-box')?.textContent).toContain('Oops');
  });
});
