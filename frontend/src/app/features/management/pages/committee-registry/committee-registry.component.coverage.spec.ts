import { ChangeDetectorRef, signal } from '@angular/core';
import { TestBed, type ComponentFixture } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { AdminService } from '../../../../core/services/admin.service';
import { AuthService } from '../../../../core/services/auth.service';
import { LanguageService } from '../../../../core/services/language.service';
import {
  CommitteeRegistryService,
  type PostVacancy,
  type RegistryPost,
} from '../../../../core/services/committee-registry.service';
import { CommitteeRegistryComponent } from './committee-registry.component';

const member = { id: 11, fullName: 'Rahim Uddin', memberId: 'UK-11' };

function post(over: Partial<RegistryPost> = {}): RegistryPost {
  return {
    key: 'president',
    bn: 'সভাপতি',
    en: 'President',
    council: 'executive',
    holder: member,
    holders: [],
    term: {
      id: 5,
      postKey: 'president',
      memberId: 11,
      termStart: '2025-01-01',
      termEnd: '2027-01-01',
      isCaretaker: false,
      status: 'active',
      replacedByTermId: null,
      notes: 'n',
      createdAt: null,
    },
    status: 'active',
    routineWorkOnly: false,
    warning: null,
    openVacancy: false,
    ...over,
  };
}

const POSTS: RegistryPost[] = [
  post(),
  post({ key: 'secretary', bn: 'সম্পাদক', en: 'Secretary', status: 'expired', openVacancy: true }),
  post({ key: 'treasurer', bn: 'কোষাধ্যক্ষ', en: 'Treasurer', holder: null, term: null, status: 'vacant' }),
  post({ key: 'member1', bn: 'সদস্য', en: 'Member', status: 'caretaker', term: { ...post().term!, termEnd: null } }),
];

function vacancy(over: Partial<PostVacancy> = {}): PostVacancy {
  return {
    id: 1,
    postKey: 'president',
    termId: 5,
    member,
    memberId: 11,
    vacancyType: 'resignation',
    status: 'pending_acknowledgement',
    note: null,
    investigationNote: null,
    responseDeadline: null,
    memberResponse: null,
    memberRespondedAt: null,
    decision: null,
    decisionNote: null,
    decidedAt: null,
    acknowledgedAt: null,
    createdAt: null,
    responseSla: null,
    ...over,
  };
}

const VACANCIES: PostVacancy[] = [
  vacancy({ responseDeadline: '2026-12-20', responseSla: { state: 'due_soon' } as never }),
  vacancy({
    id: 2,
    postKey: 'unknown-post',
    vacancyType: 'removal',
    status: 'investigation',
    investigationNote: 'inv',
    memberResponse: 'reply',
    responseDeadline: '2026-12-10T00:00:00',
    responseSla: { state: 'overdue' } as never,
  }),
  vacancy({ id: 3, status: 'acknowledged', member: null, memberId: 99, responseSla: { state: 'on_track' } as never }),
  vacancy({
    id: 4,
    status: 'decided',
    decision: 'retained',
    decisionNote: 'ok',
    responseDeadline: '2026-12-01',
    responseSla: { state: 'met' } as never,
  }),
  vacancy({ id: 5, status: 'decided', decision: 'removed', member: null, memberId: null }),
];

interface Opts {
  perms?: string[];
  lang?: 'bn' | 'en';
  overviewError?: boolean;
  vacancies?: PostVacancy[];
  membersError?: boolean;
}

function setup(opts: Opts = {}) {
  const perms = opts.perms ?? ['committee_registry.manage'];
  const registry = {
    overview: vi.fn(() =>
      opts.overviewError ? throwError(() => new Error('x')) : of({ posts: POSTS, openVacancies: [], today: '' }),
    ),
    vacancies: vi.fn(() => of({ total: 0, items: opts.vacancies ?? VACANCIES, today: '' })),
    postHistory: vi.fn((key: string) =>
      of({
        postKey: key,
        items:
          key === 'president'
            ? [
                { ...post().term!, holder: member, notes: 'old' },
                { ...post().term!, id: 6, holder: null, termEnd: null, status: 'expired' as const, notes: null },
              ]
            : [],
      }),
    ),
    createTerm: vi.fn(() => of({})),
    updateTerm: vi.fn(() => of({})),
    submitResignation: vi.fn(() => of({})),
    acknowledgeVacancy: vi.fn(() => of({})),
    issueRemovalNotice: vi.fn(() => of({})),
    decideVacancy: vi.fn(() => of({})),
  };
  const admin = {
    listMembers: vi.fn(() =>
      opts.membersError
        ? throwError(() => new Error('x'))
        : of([
            { id: '11', fullName: 'Rahim Uddin', memberId: 'UK-11', status: 'approved' },
            { id: '12', fullName: 'Pending', memberId: 'UK-12', status: 'pending' },
          ]),
    ),
  };
  TestBed.configureTestingModule({
    imports: [CommitteeRegistryComponent],
    providers: [
      provideTranslateService(),
      { provide: CommitteeRegistryService, useValue: registry },
      { provide: AdminService, useValue: admin },
      { provide: AuthService, useValue: { hasPermission: (p: string) => perms.includes(p) } },
      { provide: LanguageService, useValue: { lang: signal(opts.lang ?? 'bn') } },
    ],
  });
  const fixture = TestBed.createComponent(CommitteeRegistryComponent);
  fixture.detectChanges();
  return { fixture, cmp: fixture.componentInstance, el: fixture.nativeElement as HTMLElement, registry, admin };
}

function rerender(fixture: ComponentFixture<CommitteeRegistryComponent>) {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

function clickText(el: HTMLElement, text: string) {
  const btn = Array.from(el.querySelectorAll('button')).find((b) => b.textContent?.includes(text));
  if (!btn) throw new Error(`no button ${text}`);
  btn.click();
}

describe('CommitteeRegistryComponent (coverage)', () => {
  afterEach(() => {
    vi.useRealTimers();
    document.body.style.overflow = '';
  });

  it('renders the read-only board for viewers without manage permission', () => {
    const { el, admin, registry } = setup({ perms: [] });
    expect(el.querySelector('app-committee-board')).not.toBeNull();
    expect(el.querySelector('.cr-view-toggle')).toBeNull();
    expect(admin.listMembers).not.toHaveBeenCalled();
    expect(registry.vacancies).not.toHaveBeenCalled();
    expect(el.querySelector('.ds-warn-banner')).not.toBeNull();
  });

  it('shows the load error when the overview fails', () => {
    const { el, cmp } = setup({ overviewError: true });
    expect(cmp.loading()).toBe(false);
    expect(el.querySelector('.error-box')?.textContent).toContain('committeeRegistry.loadError');
  });

  it('loads approved members only and falls back to [] on error', () => {
    expect(setup().cmp.memberOptions()).toEqual([{ id: 11, fullName: 'Rahim Uddin', memberId: 'UK-11' }]);
    TestBed.resetTestingModule();
    expect(setup({ membersError: true }).cmp.members()).toEqual([]);
  });

  it('shows the loader while loading and the table view with rows', () => {
    const { el, cmp, fixture } = setup({ lang: 'en' });
    cmp.loading.set(true);
    rerender(fixture);
    expect(el.querySelectorAll('app-section-loader').length).toBeGreaterThan(0);
    cmp.loading.set(false);
    clickText(el, 'committeeRegistry.board.viewTable');
    rerender(fixture);
    expect(cmp.view()).toBe('table');
    const rows = el.querySelectorAll('tbody tr');
    expect(rows.length).toBe(4);
    expect(el.textContent).toContain('President');
    expect(el.textContent).toContain('committeeRegistry.vacant');
    // resign button: president only (secretary has open vacancy? no — vacancy 2 is unknown-post)
    expect(el.textContent).toContain('committeeRegistry.recordResignation');
    clickText(el, 'committeeRegistry.board.viewBoard');
    expect(cmp.view()).toBe('board');
  });

  it('toggles post history, renders entries and empty history, and reports errors', () => {
    const { el, cmp, fixture, registry } = setup();
    cmp.view.set('table');
    cmp.toggleHistory('president');
    cmp.toggleHistory('treasurer');
    rerender(fixture);
    expect(el.querySelectorAll('.cr-history-row').length).toBe(2);
    expect(el.textContent).toContain('old');
    expect(el.textContent).toContain('committeeRegistry.empty.history');
    expect(el.textContent).toContain('committeeRegistry.ongoing');
    cmp.toggleHistory('president');
    expect(cmp.historyFor('president')).toBeUndefined();
    registry.postHistory.mockReturnValueOnce(throwError(() => new Error('x')));
    cmp.toggleHistory('secretary');
    expect(cmp.error()).toBe('committeeRegistry.loadError');
  });

  it('opens the edit term form from the table and updates an existing term', () => {
    const { el, cmp, fixture, registry } = setup();
    cmp.view.set('table');
    rerender(fixture);
    clickText(el, 'committeeRegistry.editTerm');
    rerender(fixture);
    expect(document.body.style.overflow).toBe('hidden');
    expect(el.querySelector('.cr-term-modal')?.textContent).toContain('committeeRegistry.editTermTitle');
    cmp.saveTerm();
    expect(registry.updateTerm).toHaveBeenCalledWith(5, {
      termStart: '2025-01-01',
      termEnd: '2027-01-01',
      isCaretaker: false,
      notes: 'n',
    });
    expect(cmp.termForm()).toBeNull();
    expect(registry.overview).toHaveBeenCalledTimes(2);
  });

  it('creates a new term via assignToPost, shows saving state and handles errors', () => {
    vi.useFakeTimers();
    vi.setSystemTime(new Date('2026-12-15T10:00:00Z'));
    const { el, cmp, fixture, registry } = setup();
    cmp.assignToPost('treasurer');
    rerender(fixture);
    expect(el.textContent).toContain('committeeRegistry.createTermTitle');
    expect(cmp.termForm()!.termStart).toBe('2026-12-15');
    cmp.saveTerm(); // no member -> no-op
    expect(registry.createTerm).not.toHaveBeenCalled();
    cmp.termForm.set({ ...cmp.termForm()!, memberId: [11] });
    cmp.saving.set(true);
    rerender(fixture);
    expect(el.querySelector('.cr-btn-spinner')).not.toBeNull();
    cmp.saving.set(false);
    registry.createTerm.mockReturnValueOnce(throwError(() => ({ error: { detail: 'overlap' } })));
    cmp.saveTerm();
    expect(cmp.error()).toBe('overlap');
    registry.createTerm.mockReturnValueOnce(throwError(() => ({})));
    cmp.saveTerm();
    expect(cmp.error()).toBe('committeeRegistry.actionError');
    cmp.saveTerm();
    expect(registry.createTerm).toHaveBeenLastCalledWith({
      postKey: 'treasurer',
      memberId: 11,
      termStart: '2026-12-15',
      termEnd: null,
      isCaretaker: false,
      notes: null,
    });
  });

  it('closes the term form via backdrop only when the backdrop itself is clicked', () => {
    const { el, cmp, fixture } = setup();
    cmp.startEditTerm(POSTS[2]);
    rerender(fixture);
    expect(cmp.termForm()!.memberId).toEqual([]);
    (el.querySelector('.cr-term-modal') as HTMLElement).click();
    expect(cmp.termForm()).not.toBeNull();
    (el.querySelector('.modal-backdrop') as HTMLElement).click();
    expect(cmp.termForm()).toBeNull();
    rerender(fixture);
    expect(document.body.style.overflow).toBe('');
  });

  it('renders stat tiles, filter tabs and every vacancy card branch', () => {
    vi.useFakeTimers();
    vi.setSystemTime(new Date('2026-12-15T10:00:00'));
    const { el, cmp, fixture } = setup({ lang: 'en' });
    rerender(fixture);
    expect(cmp.counts()).toEqual({ pending: 1, progress: 2, decided: 2 });
    expect(el.querySelectorAll('.gov-item').length).toBe(5);
    expect(el.textContent).toContain('committeeRegistry.daysLeft');
    expect(el.textContent).toContain('committeeRegistry.daysOverdue');
    expect(el.textContent).toContain('reply');
    expect(el.textContent).toContain('inv');
    expect(el.querySelectorAll('.ds-badge').length).toBe(4);
    expect(el.textContent).toContain('unknown-post');
    expect(cmp.memberName(VACANCIES[2])).toBe('99');
    expect(cmp.memberName(VACANCIES[4])).toBe('');
    for (const [label, n] of [
      ['committeeRegistry.vacancyStatuses.pending_acknowledgement', 1],
      ['committeeRegistry.filterProgress', 2],
      ['committeeRegistry.vacancyStatuses.decided', 2],
      ['committeeRegistry.filterAll', 5],
    ] as const) {
      const tab = Array.from(el.querySelectorAll<HTMLButtonElement>('[role="tab"]')).find((b) =>
        b.textContent?.includes(label),
      )!;
      tab.click();
      rerender(fixture);
      expect(el.querySelectorAll('.gov-item').length).toBe(n);
    }
  });

  it('shows the empty state and the filter-no-match state', () => {
    const { el, cmp, fixture } = setup({ vacancies: [] });
    expect(el.textContent).toContain('committeeRegistry.empty.vacancies');
    cmp.vacancies.set([VACANCIES[3]]);
    cmp.caseFilter.set('pending');
    rerender(fixture);
    expect(el.textContent).toContain('committeeRegistry.empty.filterNoMatch');
  });

  it('acknowledges, issues removal notices and handles failures', () => {
    const { el, cmp, fixture, registry } = setup();
    clickText(el, 'committeeRegistry.acknowledge');
    expect(registry.acknowledgeVacancy).toHaveBeenCalledWith(1);
    registry.acknowledgeVacancy.mockReturnValueOnce(throwError(() => ({ error: { detail: 'no' } })));
    cmp.acknowledge(VACANCIES[0]);
    expect(cmp.error()).toBe('no');

    clickText(el, 'committeeRegistry.removalNotice');
    rerender(fixture);
    expect(el.textContent).toContain('committeeRegistry.removalWindowHint');
    cmp.issueRemoval(VACANCIES[0]); // empty note -> no-op
    expect(registry.issueRemovalNotice).not.toHaveBeenCalled();
    const ta = el.querySelector<HTMLTextAreaElement>('#cr-investigation-1')!;
    ta.value = ' reason ';
    ta.dispatchEvent(new Event('input'));
    rerender(fixture);
    clickText(el, 'committeeRegistry.issueRemovalNotice');
    expect(registry.issueRemovalNotice).toHaveBeenCalledWith(1, 'reason');
    expect(cmp.removalVacancyId()).toBeNull();
    cmp.startRemoval(VACANCIES[0]);
    cmp.investigationNote = 'x';
    registry.issueRemovalNotice.mockReturnValueOnce(throwError(() => ({})));
    cmp.issueRemoval(VACANCIES[0]);
    expect(cmp.saving()).toBe(false);
  });

  it('runs the decision flow: inline form, confirm modal message and decide', () => {
    const { el, cmp, fixture, registry } = setup();
    clickText(el, 'committeeRegistry.decideTitle');
    rerender(fixture);
    expect(cmp.decisionVacancyId()).toBe(2);
    expect(el.querySelector('#cr-decision-note-2')).not.toBeNull();
    cmp.decisionNote = 'final';
    rerender(fixture);
    const removed = Array.from(el.querySelectorAll<HTMLButtonElement>('.cr-inline-form button')).find((b) =>
      b.textContent?.includes('committeeRegistry.decideRemoved'),
    )!;
    removed.click();
    expect(cmp.decideTarget()?.decision).toBe('removed');
    expect(cmp.decideMessage()).toBe('committeeRegistry.decideRemovedConfirm');
    cmp.confirmDecide(); // note reset by askDecide -> no-op
    expect(registry.decideVacancy).not.toHaveBeenCalled();
    cmp.decisionNote = 'final';
    rerender(fixture);
    cmp.confirmDecide();
    expect(registry.decideVacancy).toHaveBeenCalledWith(2, 'removed', 'final');
    expect(cmp.decideTarget()).toBeNull();
    expect(cmp.decideMessage()).toBe('');

    cmp.askDecide(VACANCIES[4], 'retained');
    rerender(fixture);
    expect(cmp.decideMessage()).toBe('committeeRegistry.decideRetainedConfirm');
    cmp.decisionNote = 'n';
    registry.decideVacancy.mockReturnValueOnce(throwError(() => ({})));
    cmp.confirmDecide();
    expect(cmp.error()).toBe('committeeRegistry.actionError');
    // still open from the first click; toggling the same id closes it
    cmp.toggleDecision(2);
    expect(cmp.decisionVacancyId()).toBeNull();
  });

  it('records a resignation via the confirm modal and handles errors', () => {
    const { el, cmp, fixture, registry } = setup();
    cmp.view.set('table');
    rerender(fixture);
    clickText(el, 'committeeRegistry.recordResignation');
    rerender(fixture);
    expect(cmp.resignPost()?.key).toBe('secretary');
    cmp.confirmResign();
    expect(registry.submitResignation).toHaveBeenCalledWith('secretary', '', 11);
    expect(cmp.resignPost()).toBeNull();
    cmp.confirmResign(); // nothing selected -> no-op
    expect(registry.submitResignation).toHaveBeenCalledTimes(1);
    cmp.askResign(POSTS[0]);
    registry.submitResignation.mockReturnValueOnce(throwError(() => ({ error: { detail: 'dup' } })));
    cmp.confirmResign();
    expect(cmp.error()).toBe('dup');
  });

  it('computes tones, steps, initials, dates and SLA days', () => {
    vi.useFakeTimers();
    vi.setSystemTime(new Date('2026-12-15T10:00:00'));
    const { cmp } = setup({ lang: 'en' });
    expect(VACANCIES.map((v) => cmp.vacancyStatusTone(v))).toEqual(['warn', 'bad', '', 'good', 'good']);
    expect(cmp.slaTone({ state: 'on_track' } as never)).toBe('');
    expect(cmp.slaTone({ state: 'met' } as never)).toBe('good');
    expect(cmp.slaDays(vacancy({ responseDeadline: 'not-a-date' }))).toBeNull();
    expect(cmp.slaDays(VACANCIES[3])).toBeNull();
    expect(cmp.slaDays(VACANCIES[0])).toBe(5);
    expect(cmp.slaAbsDays(VACANCIES[1])).toBe(5);
    expect(cmp.slaAbsDays(VACANCIES[2])).toBe(0);
    expect(cmp.caseSteps(VACANCIES[2]).map((s) => s.current)).toEqual([false, true, false]);
    expect(cmp.initials('rahim  uddin khan')).toBe('RU');
    expect(cmp.fmtDate(null)).toBe('—');
    expect(cmp.fmtDate('garbage')).toBe('garbage');
    expect(cmp.fmtDate('2026-01-05')).toContain('2026');
    expect(cmp.postNameByKey('president')).toBe('President');
    expect(cmp.hasOpenVacancyFor('president')).toBe(true);
    expect(cmp.removalFor(1)).toBeNull();
    expect(cmp.digits(3)).toBe('3');
  });
});
