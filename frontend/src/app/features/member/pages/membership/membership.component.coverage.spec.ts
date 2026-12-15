import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import {
  FeeWaiver,
  GovernanceService,
  MembershipAction,
  MembershipAppeal,
  MembershipApplication,
} from '../../../../core/services/governance.service';
import { LanguageService } from '../../../../core/services/language.service';
import { MembershipComponent } from './membership.component';

function application(overrides: Partial<MembershipApplication> = {}): MembershipApplication {
  return {
    id: 7,
    application_no: 'A-7',
    status: 'rejected',
    rejection_reason: 'Missing deed',
    submitted_at: '2026-01-01T00:00:00Z',
    sla: { state: 'overdue', days_remaining: -2 },
    timeline: [
      { event: 'submitted', at: '2026-01-01T00:00:00Z', note: 'by member' },
      { event: 'rejected', at: '2026-01-05T00:00:00Z' },
    ],
    ...overrides,
  } as unknown as MembershipApplication;
}

function appeal(overrides: Partial<MembershipAppeal> = {}): MembershipAppeal {
  return {
    id: 3,
    status: 'upheld',
    window_expires_at: '2026-02-01',
    decision: null,
    ...overrides,
  } as unknown as MembershipAppeal;
}

function waiver(overrides: Partial<FeeWaiver> = {}): FeeWaiver {
  return {
    id: 4,
    type: 'waiver',
    reason: 'Hardship',
    status: 'applied',
    decision_note: null,
    ...overrides,
  } as unknown as FeeWaiver;
}

function action(overrides: Partial<MembershipAction> = {}): MembershipAction {
  return {
    id: 9,
    type: 'suspension',
    reason: 'Dues',
    status: 'noticed',
    response_deadline: null,
    ...overrides,
  } as unknown as MembershipAction;
}

interface Options {
  applications?: () => Observable<MembershipApplication[]>;
  appeals?: () => Observable<MembershipAppeal[]>;
  waivers?: () => Observable<FeeWaiver[]>;
  actions?: () => Observable<MembershipAction[]>;
}

function setup(opts: Options = {}) {
  const governance = {
    myApplications: vi.fn(opts.applications ?? (() => of([application()]))),
    myAppeals: vi.fn(opts.appeals ?? (() => of([appeal(), appeal({ id: 5, decision: 'ok' })]))),
    myWaivers: vi.fn(opts.waivers ?? (() => of([waiver(), waiver({ id: 6, decision_note: 'n' })]))),
    myActions: vi.fn(
      opts.actions ??
        (() =>
          of([
            action(),
            action({ id: 10, status: 'decided', response_deadline: '2026-03-01' } as never),
          ])),
    ),
    submitApplication: vi.fn(() => of({ id: 99 })),
    uploadApplicationDocuments: vi.fn(() => of({})),
    fileAppeal: vi.fn(() => of({})),
    applyWaiver: vi.fn(() => of({})),
    respondToAction: vi.fn((id: number) => of({ id, status: 'awaiting_response' })),
  };
  TestBed.configureTestingModule({
    imports: [MembershipComponent],
    providers: [
      provideTranslateService(),
      { provide: GovernanceService, useValue: governance },
      { provide: LanguageService, useValue: { lang: signal('en') } },
    ],
  });
  const fixture = TestBed.createComponent(MembershipComponent);
  fixture.detectChanges();
  return {
    fixture,
    component: fixture.componentInstance,
    el: fixture.nativeElement as HTMLElement,
    governance,
  };
}

function fileEvent(file: File | null): Event {
  return { target: { files: file ? [file] : [] } } as unknown as Event;
}

afterEach(() => vi.restoreAllMocks());

describe('MembershipComponent load states', () => {
  it('shows the loader while data loads', () => {
    const { el } = setup({ applications: () => NEVER });
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows the load error when applications fail and tolerates other failures', () => {
    const fail = () => throwError(() => new Error('x'));
    const { el, component } = setup({
      applications: fail,
      appeals: fail,
      waivers: fail,
      actions: fail,
    });
    expect(component.loading()).toBe(false);
    expect(el.textContent).toContain('common.loadFailed');
  });

  it('renders applications with timeline, notes and the appeal button', () => {
    const { el, component, fixture } = setup();
    expect(el.textContent).toContain('A-7');
    expect(el.querySelector('.mb-note')).not.toBeNull();
    const appealBtn = [...el.querySelectorAll<HTMLButtonElement>('button')].find((b) =>
      b.textContent?.includes('membershipGov.appealThis'),
    )!;
    appealBtn.click();
    fixture.detectChanges();
    expect(component.tab()).toBe('appeals');
    expect(component.appealTarget).toBe('app-7');
  });

  it('renders empty states on every tab', () => {
    const empty = () => of([]);
    const { el, fixture } = setup({
      applications: empty,
      appeals: empty,
      waivers: empty,
      actions: empty,
    });
    expect(el.textContent).toContain('membershipGov.empty.applications');
    const tabs = el.querySelectorAll<HTMLButtonElement>('.ds-tab');
    const expected = ['appeals', 'waivers', 'notices'];
    expected.forEach((name, i) => {
      tabs[i + 1].click();
      fixture.detectChanges();
      expect(el.textContent).toContain(`membershipGov.empty.${name}`);
    });
    tabs[0].click();
    fixture.detectChanges();
    expect(el.textContent).toContain('membershipGov.apply.title');
  });
});

describe('MembershipComponent application form', () => {
  it('does not submit without consent', () => {
    const { component, governance } = setup();
    component.submitApplication();
    expect(governance.submitApplication).not.toHaveBeenCalled();
  });

  it('submits and uploads documents when files are chosen', () => {
    const { component, governance, el, fixture } = setup();
    const nid = new File(['a'], 'nid.png');
    component.onNid(fileEvent(nid));
    component.onOwnership(fileEvent(null));
    component.apply.consent = true;
    component.submitApplication();
    fixture.detectChanges();
    expect(governance.uploadApplicationDocuments).toHaveBeenCalledWith(99, nid, null);
    expect(component.applySuccess()).toBe(true);
    expect(el.querySelector('.gov-success')).not.toBeNull();
  });

  it('submits without uploading when no files are chosen and reloads', () => {
    const { component, governance } = setup();
    component.onOwnership(fileEvent(new File(['b'], 'deed.pdf')));
    component.ownershipFile = null;
    component.apply.consent = true;
    component.submitApplication();
    expect(governance.uploadApplicationDocuments).not.toHaveBeenCalled();
    expect(governance.myApplications).toHaveBeenCalledTimes(2);
  });

  it('shows the error when submission fails', () => {
    const { component, governance, el, fixture } = setup();
    governance.submitApplication.mockReturnValue(throwError(() => new Error('x')) as never);
    component.apply.consent = true;
    component.submitApplication();
    fixture.detectChanges();
    expect(component.applyError()).toBe('common.saveFailed');
    expect(component.submitting()).toBe(false);
    expect(el.textContent).toContain('common.saveFailed');
  });
});

describe('MembershipComponent appeals', () => {
  it('lists decidable targets and files an application appeal', () => {
    const { component, governance, el, fixture } = setup();
    component.tab.set('appeals');
    fixture.detectChanges();
    const options = el.querySelectorAll('#appealTarget option');
    expect(options.length).toBe(3);
    expect(el.textContent).toContain('ok');
    component.appealTarget = 'app-7';
    component.appealGrounds = 'unfair';
    component.submitAppeal();
    expect(governance.fileAppeal).toHaveBeenCalledWith({ application_id: 7, grounds: 'unfair' });
    expect(component.appealTarget).toBe('');
    expect(governance.myAppeals).toHaveBeenCalledTimes(2);
  });

  it('files an action appeal', () => {
    const { component, governance } = setup();
    component.appealTarget = 'action-10';
    component.appealGrounds = 'g';
    component.submitAppeal();
    expect(governance.fileAppeal).toHaveBeenCalledWith({ membership_action_id: 10, grounds: 'g' });
  });

  it.each([
    [409, 'membershipGov.appeals.windowClosed'],
    [500, 'common.saveFailed'],
  ])('maps appeal error status %s', (status, key) => {
    const { component, governance, el, fixture } = setup();
    governance.fileAppeal.mockReturnValue(throwError(() => ({ status })) as never);
    component.tab.set('appeals');
    component.appealTarget = 'app-7';
    component.submitAppeal();
    fixture.detectChanges();
    expect(component.appealError()).toBe(key);
    expect(el.textContent).toContain(key);
  });
});

describe('MembershipComponent waivers', () => {
  it('requires a reason', () => {
    const { component, governance, el, fixture } = setup();
    component.tab.set('waivers');
    component.waiverReason = '   ';
    component.submitWaiver();
    fixture.detectChanges();
    expect(governance.applyWaiver).not.toHaveBeenCalled();
    expect(el.textContent).toContain('membershipGov.waivers.reasonRequired');
  });

  it('submits a waiver with and without months', () => {
    const { component, governance } = setup();
    component.waiverReason = 'sick';
    component.waiverMonths = 3;
    component.submitWaiver();
    expect(governance.applyWaiver).toHaveBeenCalledWith({
      type: 'waiver',
      reason: 'sick',
      months: 3,
    });
    expect(component.waiverReason).toBe('');
    component.waiverReason = 'again';
    component.submitWaiver();
    expect(governance.applyWaiver).toHaveBeenLastCalledWith({
      type: 'waiver',
      reason: 'again',
      months: undefined,
    });
  });

  it('shows an error when the waiver fails', () => {
    const { component, governance } = setup();
    governance.applyWaiver.mockReturnValue(throwError(() => new Error('x')) as never);
    component.waiverReason = 'x';
    component.submitWaiver();
    expect(component.waiverError()).toBe('common.saveFailed');
    expect(component.submitting()).toBe(false);
  });

  it('renders waiver rows', () => {
    const { el, component, fixture } = setup();
    component.tab.set('waivers');
    fixture.detectChanges();
    expect(el.textContent).toContain('Hardship');
  });
});

describe('MembershipComponent notices', () => {
  it('renders respondable notices and sends a response', () => {
    const { el, component, governance, fixture } = setup();
    component.tab.set('notices');
    fixture.detectChanges();
    expect(el.querySelectorAll('textarea[id^="response-"]').length).toBe(1);
    const btn = [...el.querySelectorAll<HTMLButtonElement>('button')].find((b) =>
      b.textContent?.includes('membershipGov.notices.sendResponse'),
    )!;
    btn.click();
    expect(governance.respondToAction).not.toHaveBeenCalled();
    const first = component.actions()[0];
    component.submitResponse({ ...first, responseText: 'I will pay' });
    expect(governance.respondToAction).toHaveBeenCalledWith(9, 'I will pay');
    expect(component.actions()[0].status).toBe('awaiting_response');
    expect(component.actions()[1].id).toBe(10);
  });
});

describe('MembershipComponent helpers', () => {
  it('maps status tones', () => {
    const { component } = setup();
    expect(component.statusTone('approved')).toBe('good');
    expect(component.statusTone('overturned')).toBe('bad');
    expect(component.statusTone('under_review')).toBe('warn');
    expect(component.statusTone('draft')).toBe('neutral');
  });

  it('maps sla tones and labels', () => {
    const { component } = setup();
    expect(component.slaTone({ state: 'met', days_remaining: 0 } as never)).toBe('good');
    expect(component.slaTone({ state: 'due_soon', days_remaining: 1 } as never)).toBe('warn');
    expect(component.slaTone({ state: 'other', days_remaining: 1 } as never)).toBe('neutral');
    expect(component.slaLabel({ state: 'met', days_remaining: 4 } as never)).toBe(
      'membershipGov.sla.met (4)',
    );
  });
});
