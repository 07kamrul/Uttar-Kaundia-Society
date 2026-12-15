import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { GovernanceService, type Complaint } from '../../../../core/services/governance.service';
import { LanguageService } from '../../../../core/services/language.service';
import { ComplaintsComponent } from './complaints.component';

function complaint(overrides: Partial<Complaint> = {}): Complaint {
  return {
    id: 1,
    complaint_no: 'C-001',
    complainant_member_id: 3,
    category: 'service',
    subject: 'Broken light',
    details: 'The street light is broken',
    is_land_protection: true,
    has_evidence: false,
    status: 'investigating',
    submitted_at: '2026-01-01T00:00:00Z',
    sla_ack_due: '2026-01-03T00:00:00Z',
    sla_update_due: '2026-01-10T00:00:00Z',
    sla_ack: { state: 'met', days_remaining: 0 },
    sla_update: { state: 'due_soon', days_remaining: 2 },
    resolution_note: 'Fixed',
    timeline: [{ event: 'submitted', at: '2026-01-01T00:00:00Z' }],
    ...overrides,
  } as Complaint;
}

interface Options {
  myComplaints?: () => Observable<Complaint[]>;
  createComplaint?: () => Observable<unknown>;
}

function setup(opts: Options = {}) {
  const governance = {
    complaintConstants: vi.fn(() =>
      of({
        anti_retaliation_notice: 'Safe to report',
        land_evidence_checklist: [],
        emergency_contacts: [],
        categories: [{ key: 'service', bn: 'সেবা' }],
      }),
    ),
    myComplaints: vi.fn(opts.myComplaints ?? (() => of([complaint()]))),
    createComplaint: vi.fn(opts.createComplaint ?? (() => of({}))),
    landFormPdf: vi.fn(() => of(new Blob(['%PDF'], { type: 'application/pdf' }))),
  };
  TestBed.configureTestingModule({
    providers: [
      provideTranslateService(),
      provideRouter([]),
      { provide: FeatureFlagService, useValue: { isEnabled: () => false } },
      { provide: LanguageService, useValue: { lang: signal('en') } },
      { provide: GovernanceService, useValue: governance },
    ],
  });
  const fixture = TestBed.createComponent(ComplaintsComponent);
  fixture.detectChanges();
  return {
    fixture,
    component: fixture.componentInstance,
    el: fixture.nativeElement as HTMLElement,
    governance,
  };
}

afterEach(() => {
  vi.useRealTimers();
  vi.restoreAllMocks();
});

describe('ComplaintsComponent list states', () => {
  it('shows the loader while complaints are loading', () => {
    const { el } = setup({ myComplaints: () => NEVER });
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows the error with a working retry button', () => {
    const { el, governance, fixture } = setup({
      myComplaints: () => throwError(() => new Error()),
    });
    expect(el.querySelector('.error-box')).not.toBeNull();

    governance.myComplaints.mockReturnValue(of([]));
    (el.querySelector('.retry-btn') as HTMLButtonElement).click();
    fixture.detectChanges();

    expect(el.querySelector('.gov-empty')).not.toBeNull();
  });

  it('renders rows and the anti-retaliation notice, and expands details on click', () => {
    const { el, fixture, component } = setup();
    expect(el.textContent).toContain('Safe to report');
    expect(el.querySelectorAll('.co-row').length).toBe(1);

    (el.querySelector('.co-row') as HTMLElement).click();
    fixture.detectChanges();

    expect(el.querySelector('.co-resolution')?.textContent).toContain('Fixed');
    expect(el.querySelectorAll('.gov-timeline li').length).toBe(1);
    component.toggle(1);
    expect(component.openId()).toBeNull();
  });

  it('downloads the land-protection form copy without toggling the row', () => {
    vi.useFakeTimers();
    Object.defineProperty(URL, 'createObjectURL', { configurable: true, value: () => 'blob:x' });
    const revoke = vi.fn();
    Object.defineProperty(URL, 'revokeObjectURL', { configurable: true, value: revoke });
    const { el, fixture, component, governance } = setup();
    component.toggle(1);
    fixture.detectChanges();

    (el.querySelector('.detail-row button') as HTMLButtonElement).click();
    vi.advanceTimersByTime(1000);

    expect(governance.landFormPdf).toHaveBeenCalledWith(1);
    expect(revoke).toHaveBeenCalledWith('blob:x');
    expect(component.openId()).toBe(1);
  });
});

describe('ComplaintsComponent submission', () => {
  it('clears the form, shows success and reloads after a successful submit', () => {
    const { component, fixture, el, governance } = setup();
    component.subject = 'Noise';
    component.details = 'Loud at night';

    component.submitComplaint();
    fixture.detectChanges();

    expect(governance.createComplaint).toHaveBeenCalledWith({
      category: 'service',
      subject: 'Noise',
      details: 'Loud at night',
    });
    expect(component.subject).toBe('');
    expect(el.querySelector('.gov-success')).not.toBeNull();
    expect(governance.myComplaints).toHaveBeenCalledTimes(2);
  });

  it('shows the save error when the submit fails', () => {
    const { component, fixture, el } = setup({
      createComplaint: () => throwError(() => new Error('x')),
    });
    component.submitComplaint();
    fixture.detectChanges();
    expect(component.formError()).toBe('common.saveFailed');
    expect(el.querySelector('.field-error')).not.toBeNull();
  });
});

describe('ComplaintsComponent tones', () => {
  it('maps statuses and SLA states to tones', () => {
    const { component } = setup();
    expect(component.statusTone('resolved')).toBe('good');
    expect(component.statusTone('closed')).toBe('good');
    expect(component.statusTone('rejected')).toBe('bad');
    expect(component.statusTone('acknowledged')).toBe('warn');
    expect(component.statusTone('submitted')).toBe('neutral');
    expect(component.statusPillTone('submitted')).toBe('info');
    expect(component.slaTone({ state: 'met', days_remaining: 0 })).toBe('good');
    expect(component.slaTone({ state: 'overdue', days_remaining: -1 })).toBe('bad');
    expect(component.slaTone({ state: 'due_soon', days_remaining: 1 })).toBe('warn');
    expect(component.slaTone({ state: 'pending', days_remaining: 5 } as never)).toBe('neutral');
    expect(component.digits(12)).toBe('12');
  });
});
