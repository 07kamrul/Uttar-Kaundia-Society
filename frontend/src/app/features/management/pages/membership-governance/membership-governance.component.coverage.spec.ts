import { signal } from '@angular/core';
import { TestBed, type ComponentFixture } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { Subject, of, throwError } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { LanguageService } from '../../../../core/services/language.service';
import {
  GovernanceService,
  type ArrearItem,
  type DataCorrectionRequest,
  type FeeWaiver,
  type MembershipAction,
  type MembershipAppeal,
} from '../../../../core/services/governance.service';
import { MembershipGovernanceComponent } from './membership-governance.component';

type Tab = 'waivers' | 'actions' | 'appeals' | 'corrections' | 'arrears';

const waiver = (over: Partial<FeeWaiver> = {}): FeeWaiver => ({
  id: 1,
  member_id: 10,
  member_name: 'Rahim',
  type: 'installment',
  reason: 'hardship',
  months: 3,
  status: 'pending',
  ...over,
});
const action = (over: Partial<MembershipAction> = {}): MembershipAction => ({
  id: 1,
  member_id: 10,
  member_name: 'Rahim',
  type: 'suspend',
  reason: 'dues',
  response_deadline: '2026-12-20',
  status: 'draft',
  ...over,
});
const appeal = (over: Partial<MembershipAppeal> = {}): MembershipAppeal => ({
  id: 1,
  filed_by_member_id: 10,
  grounds: 'unfair',
  filed_at: '2026-01-01',
  window_expires_at: '2026-02-01',
  reviewer_name: null,
  status: 'submitted',
  ...over,
});
const correction = (over: Partial<DataCorrectionRequest> = {}): DataCorrectionRequest => ({
  id: 1,
  member_id: 10,
  member_name: null,
  field: 'phone',
  requested_value: '017',
  reason: 'typo',
  status: 'pending',
  ...over,
});
const arrear = (over: Partial<ArrearItem> = {}): ArrearItem => ({
  member_id: 10,
  full_name: 'Rahim',
  months_expected: 12,
  expected_amount: 1200,
  paid_amount: 200,
  arrears_amount: 1000,
  in_arrears: true,
  ...over,
});

function makeGovernance() {
  return {
    adminWaivers: vi.fn(() =>
      of([
        waiver(),
        waiver({
          id: 2,
          status: 'approved',
          decided_at: '2026-01-02',
          type: 'waiver',
          member_name: null,
        }),
      ]),
    ),
    adminActions: vi.fn(() =>
      of([
        action(),
        action({ id: 2, status: 'noticed', type: 'terminate', response_deadline: null }),
        action({ id: 3, status: 'awaiting_response' }),
        action({ id: 4, status: 'decided' }),
      ]),
    ),
    adminAppeals: vi.fn(() =>
      of([appeal(), appeal({ id: 2, status: 'upheld', reviewer_name: 'Karim' })]),
    ),
    adminCorrections: vi.fn(() =>
      of([
        correction(),
        correction({ id: 2, status: 'applied', handled_at: '2026-01-03' }),
        correction({ id: 3, status: 'rejected' }),
      ]),
    ),
    membersArrears: vi.fn(() =>
      of({
        base_monthly: 100,
        items: [arrear(), arrear({ member_id: 11, in_arrears: false, arrears_amount: 0 })],
      }),
    ),
    decideWaiver: vi.fn(() => of({})),
    suspensionNotice: vi.fn(() => of({})),
    noticeAction: vi.fn(() => of({})),
    decideAction: vi.fn(() => of({})),
    cancelAction: vi.fn(() => of({})),
    assignAppeal: vi.fn(() => of({})),
    decideCorrection: vi.fn(() => of({})),
  };
}

function setup(gov = makeGovernance()) {
  TestBed.configureTestingModule({
    imports: [MembershipGovernanceComponent],
    providers: [
      provideTranslateService(),
      { provide: GovernanceService, useValue: gov },
      { provide: LanguageService, useValue: { lang: signal('en') } },
    ],
  });
  const fixture: ComponentFixture<MembershipGovernanceComponent> = TestBed.createComponent(
    MembershipGovernanceComponent,
  );
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, comp: fixture.componentInstance, gov, el };
}

function go(fixture: ComponentFixture<MembershipGovernanceComponent>, tab: Tab) {
  fixture.componentInstance.selectTab(tab);
  fixture.detectChanges();
}

const buttons = (el: HTMLElement) => Array.from(el.querySelectorAll<HTMLButtonElement>('button'));

describe('MembershipGovernanceComponent coverage', () => {
  afterEach(() => {
    vi.useRealTimers();
    TestBed.resetTestingModule();
  });

  it('loads every tab on init and shows counts on ready tabs', () => {
    const { gov, comp, el } = setup();
    expect(gov.adminWaivers).toHaveBeenCalledTimes(1);
    expect(gov.membersArrears).toHaveBeenCalledTimes(1);
    expect(comp.ready('waivers')).toBe(true);
    expect(el.querySelectorAll('.ds-tab-count').length).toBe(5);
    expect(el.querySelectorAll('[role="tab"]').length).toBe(5);
  });

  it('shows loaders while pending and hides tab counts', () => {
    const subj = new Subject<FeeWaiver[]>();
    const gov = makeGovernance();
    gov.adminWaivers = vi.fn(() => subj as never);
    const { fixture, comp, el } = setup(gov);
    expect(comp.ready('waivers')).toBe(false);
    expect(el.querySelector('app-section-loader')).not.toBeNull();
    subj.next([]);
    fixture.detectChanges();
    expect(comp.pending().waivers).toBe(false);
  });

  it('renders waiver rows and decides approve/reject', () => {
    const { fixture, gov, el } = setup();
    const rows = el.querySelectorAll('tbody tr');
    expect(rows.length).toBe(2);
    expect(el.textContent).toContain('3');
    const btns = buttons(el).filter((b) => b.classList.contains('btn-sm'));
    btns[0].click();
    btns[1].click();
    fixture.detectChanges();
    expect(gov.decideWaiver).toHaveBeenCalledWith(1, 'approved');
    expect(gov.decideWaiver).toHaveBeenCalledWith(1, 'rejected');
    expect(gov.adminWaivers).toHaveBeenCalledTimes(3);
  });

  it('shows empty and error states with retry for every tab', () => {
    const gov = makeGovernance();
    gov.adminWaivers = vi.fn(() => of([]));
    gov.adminActions = vi.fn(() => of([]));
    gov.adminAppeals = vi.fn(() => of([]));
    gov.adminCorrections = vi.fn(() => of([]));
    gov.membersArrears = vi.fn(() => of({ base_monthly: 0, items: [] }));
    const { fixture, el } = setup(gov);
    for (const tab of ['waivers', 'actions', 'appeals', 'corrections', 'arrears'] as Tab[]) {
      go(fixture, tab);
      expect(el.querySelector('.gov-empty')).not.toBeNull();
      expect(el.querySelector('table')).toBeNull();
    }
  });

  it('shows load failure and retries successfully', () => {
    const gov = makeGovernance();
    const tabs: Array<[Tab, keyof typeof gov]> = [
      ['waivers', 'adminWaivers'],
      ['actions', 'adminActions'],
      ['appeals', 'adminAppeals'],
      ['corrections', 'adminCorrections'],
      ['arrears', 'membersArrears'],
    ];
    const good = new Map(tabs.map(([, m]) => [m, gov[m] as unknown as () => unknown]));
    for (const [, m] of tabs)
      (gov as Record<string, unknown>)[m] = vi.fn(() => throwError(() => new Error('x')));
    const { fixture, comp, el } = setup(gov);
    for (const [tab, m] of tabs) {
      go(fixture, tab);
      expect(comp.failed()[tab]).toBe(true);
      expect(comp.ready(tab)).toBe(false);
      expect(el.querySelector('.field-error')).not.toBeNull();
      (gov as Record<string, unknown>)[m] = good.get(m);
      el.querySelector<HTMLButtonElement>('.gov-empty button')!.click();
      fixture.detectChanges();
      expect(comp.failed()[tab]).toBe(false);
    }
  });

  it('selectTab refreshes and scrolls the tab into view', () => {
    vi.useFakeTimers();
    const { fixture, comp, gov, el } = setup();
    const scroll = vi.fn();
    el.querySelectorAll('.ds-tab').forEach((t) => ((t as HTMLElement).scrollIntoView = scroll));
    document.body.appendChild(el);
    comp.selectTab('appeals');
    vi.runAllTimers();
    fixture.detectChanges();
    expect(comp.tab()).toBe('appeals');
    expect(gov.adminAppeals).toHaveBeenCalledTimes(2);
    expect(scroll).toHaveBeenCalled();
    el.remove();
  });

  it('clicking tab buttons switches the visible tab', () => {
    const { fixture, comp, el } = setup();
    const tabs = el.querySelectorAll<HTMLButtonElement>('[role="tab"]');
    tabs[2].click();
    fixture.detectChanges();
    expect(comp.tab()).toBe('appeals');
    expect(tabs[2].getAttribute('aria-selected')).toBe('true');
  });

  it('maps status and type tones', () => {
    const { comp } = setup();
    expect(comp.statusTone('approved')).toBe('good');
    expect(comp.statusTone('applied')).toBe('good');
    expect(comp.statusTone('upheld')).toBe('good');
    expect(comp.statusTone('rejected')).toBe('bad');
    expect(comp.statusTone('decided')).toBe('bad');
    expect(comp.statusTone('overturned')).toBe('bad');
    expect(comp.statusTone('cancelled')).toBe('neutral');
    expect(comp.statusTone('pending')).toBe('warn');
    expect(comp.typeTone('terminate')).toBe('bad');
    expect(comp.typeTone('termination')).toBe('bad');
    expect(comp.typeTone('suspend')).toBe('warn');
  });

  it('formats taka and computes arrears totals', () => {
    const { comp } = setup();
    expect(comp.taka(1000)).toContain('1');
    expect(comp.arrearsTotals()).toEqual({ expected: 2400, paid: 400, due: 1000 });
    comp.arrears.set([arrear({ expected_amount: 0, paid_amount: 0, arrears_amount: 0 })]);
    expect(comp.arrearsTotals().due).toBe(0);
  });

  it('renders arrears table with due and clear badges', () => {
    const { fixture, el } = setup();
    go(fixture, 'arrears');
    expect(el.querySelectorAll('app-stat-tile').length).toBe(3);
    expect(el.querySelector('.ds-badge[data-tone="bad"]')).not.toBeNull();
    expect(el.querySelector('.ds-badge[data-tone="good"]')).not.toBeNull();
    expect(el.querySelector('.totals-tile.is-due')).not.toBeNull();
  });

  it('renders arrears totals tone neutral when nothing is due', () => {
    const gov = makeGovernance();
    gov.membersArrears = vi.fn(() =>
      of({ base_monthly: 1, items: [arrear({ arrears_amount: 0, in_arrears: false })] }),
    );
    const { fixture, el } = setup(gov);
    go(fixture, 'arrears');
    expect(el.querySelector('.totals-tile.is-due')).toBeNull();
  });

  it('issueNotice ignores empty input', () => {
    const { comp, gov } = setup();
    comp.issueNotice();
    comp.noticeMemberId = 5;
    comp.noticeReason = '   ';
    comp.issueNotice();
    expect(gov.suspensionNotice).not.toHaveBeenCalled();
  });

  it('issueNotice succeeds, clears the reason and shows success', () => {
    const { fixture, comp, gov, el } = setup();
    go(fixture, 'actions');
    comp.noticeMemberId = 5;
    comp.noticeReason = 'late';
    comp.issueNotice();
    fixture.detectChanges();
    expect(gov.suspensionNotice).toHaveBeenCalledWith(5, 'late');
    expect(comp.noticeReason).toBe('');
    expect(comp.noticeSuccess()).toBe(true);
    expect(el.querySelector('.gov-success')).not.toBeNull();
  });

  it('submitting the notice form via the DOM calls the service', async () => {
    const { fixture, gov, el } = setup();
    go(fixture, 'actions');
    await fixture.whenStable();
    const id = el.querySelector<HTMLInputElement>('#noticeMemberId')!;
    const reason = el.querySelector<HTMLInputElement>('#noticeReason')!;
    id.value = '7';
    id.dispatchEvent(new Event('input'));
    reason.value = 'because';
    reason.dispatchEvent(new Event('input'));
    fixture.detectChanges();
    el.querySelector('form')!.dispatchEvent(new Event('submit'));
    fixture.detectChanges();
    expect(gov.suspensionNotice).toHaveBeenCalledWith(7, 'because');
  });

  it('renders action buttons per status and drives them', () => {
    const { fixture, comp, gov, el } = setup();
    go(fixture, 'actions');
    const labelled = (key: string) => buttons(el).filter((b) => b.textContent?.includes(key));
    labelled('membershipGovernance.actions.markNoticed')[0].click();
    labelled('membershipGovernance.actions.cancel')[0].click();
    labelled('membershipGovernance.actions.drop')[0].click();
    labelled('membershipGovernance.actions.confirmSuspend')[0].click();
    fixture.detectChanges();
    expect(gov.noticeAction).toHaveBeenCalledWith(1);
    expect(gov.cancelAction).toHaveBeenCalledWith(1);
    expect(gov.decideAction).toHaveBeenCalledWith(2, 'মামলা খারিজ', false);
    expect(comp.suspendTarget()?.id).toBe(2);
  });

  it('confirmSuspend does nothing without a target', () => {
    const { comp, gov } = setup();
    comp.confirmSuspend();
    expect(gov.decideAction).not.toHaveBeenCalled();
    expect(comp.suspending()).toBe(false);
  });

  it('confirmSuspend succeeds and closes the modal', () => {
    const { comp, gov } = setup();
    comp.askSuspend(action({ id: 9, status: 'noticed' }));
    comp.confirmSuspend();
    expect(gov.decideAction).toHaveBeenCalledWith(9, 'সাসপেনশন নিশ্চিত', true);
    expect(comp.suspendTarget()).toBeNull();
    expect(comp.suspending()).toBe(false);
  });

  it('confirmSuspend error resets loading and closes the modal', () => {
    const gov = makeGovernance();
    gov.decideAction = vi.fn(() => throwError(() => new Error('x')));
    const { comp } = setup(gov);
    comp.askSuspend(action());
    comp.confirmSuspend();
    expect(comp.suspending()).toBe(false);
    expect(comp.suspendTarget()).toBeNull();
  });

  it('decide with confirm sends the suspension text', () => {
    const { comp, gov } = setup();
    comp.decide(3, true);
    expect(gov.decideAction).toHaveBeenCalledWith(3, 'সাসপেনশন নিশ্চিত', true);
  });

  it('modal confirm and cancel outputs are wired', () => {
    const { fixture, comp, gov } = setup();
    comp.askSuspend(action({ id: 4 }));
    fixture.detectChanges();
    const modal = fixture.debugElement.query((d) => d.name === 'app-confirm-modal');
    modal.triggerEventHandler('confirm', undefined);
    expect(gov.decideAction).toHaveBeenCalledWith(4, 'সাসপেনশন নিশ্চিত', true);
    comp.askSuspend(action({ id: 5 }));
    modal.triggerEventHandler('cancel', undefined);
    expect(comp.suspendTarget()).toBeNull();
  });

  it('assigns a reviewer only when an id is provided', () => {
    const { fixture, comp, gov, el } = setup();
    go(fixture, 'appeals');
    comp.assign(1);
    expect(gov.assignAppeal).not.toHaveBeenCalled();
    comp.reviewerIds[1] = 42;
    comp.assign(1);
    expect(gov.assignAppeal).toHaveBeenCalledWith(1, 42);
    expect(el.querySelectorAll('.assign-input').length).toBe(1);
    el.querySelector<HTMLButtonElement>('.assign-cell button')!.click();
  });

  it('decides corrections via buttons', () => {
    const { fixture, gov, el } = setup();
    go(fixture, 'corrections');
    const b = buttons(el).filter((x) => x.classList.contains('btn-sm'));
    b[0].click();
    b[1].click();
    expect(gov.decideCorrection).toHaveBeenCalledWith(1, 'applied');
    expect(gov.decideCorrection).toHaveBeenCalledWith(1, 'rejected');
    expect(el.querySelectorAll('tbody tr').length).toBe(3);
  });
});
