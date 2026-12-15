import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { ElectionsService, type Election, type MyElection } from '../../../../core/services/elections.service';
import { GovernanceService } from '../../../../core/services/governance.service';
import { LanguageService } from '../../../../core/services/language.service';
import { MemberElectionsComponent } from './elections.component';

function election(overrides: Partial<Election> = {}): Election {
  return {
    id: 1,
    title: 'Election 2026',
    nominationStart: '2026-01-01',
    nominationEnd: '2026-01-31',
    votingStart: '2026-02-01',
    votingEnd: '2026-02-28',
    status: 'nominations_open',
    confirmedAt: null,
    createdAt: null,
    ...overrides,
  };
}

function myElection(overrides: Partial<MyElection> = {}): MyElection {
  return {
    ...election(),
    today: '2026-01-15',
    eligible: true,
    eligibilitySource: 'live',
    myNominations: [
      { id: 1, postKey: 'president', status: 'approved' },
      { id: 2, postKey: 'secretary', status: 'rejected' },
      { id: 3, postKey: 'unknown', status: 'pending' },
    ],
    votedPosts: [],
    candidates: null,
    results: null,
    ...overrides,
  };
}

const POSTS = [
  { key: 'president', bn: 'সভাপতি', en: 'President', council: 'executive' },
  { key: 'secretary', bn: 'সম্পাদক', en: 'Secretary', council: 'executive' },
];

const VOTING = myElection({
  status: 'voting',
  today: '2026-02-10',
  votedPosts: ['secretary'],
  candidates: [
    {
      postKey: 'president',
      candidates: [
        { nominationId: 11, memberId: 5, name: 'Alice' },
        { nominationId: 12, memberId: 6, name: null },
      ],
    },
    { postKey: 'secretary', candidates: [{ nominationId: 13, memberId: 7, name: 'Carol' }] },
  ],
});

interface Options {
  list?: () => Observable<{ items: Election[]; total: number }>;
  my?: () => Observable<MyElection>;
  constants?: () => Observable<unknown>;
  lang?: 'bn' | 'en';
}

function setup(opts: Options = {}) {
  const service = {
    listElections: vi.fn(
      opts.list ??
        (() =>
          of({
            total: 3,
            items: [election(), election({ id: 2, status: 'draft' }), election({ id: 3, status: 'cancelled' })],
          })),
    ),
    myElection: vi.fn((_id: number) => (opts.my ?? (() => of(myElection())))()),
    nominateSelf: vi.fn((_id: number, _post: string, _statement: string): Observable<unknown> => of({})),
    castVote: vi.fn((_id: number, _post: string, _nomination: number): Observable<unknown> => of({})),
    fileComplaint: vi.fn(
      (_id: number, _subject: string, _details: string, _against?: string): Observable<unknown> => of({}),
    ),
  };
  TestBed.configureTestingModule({
    imports: [MemberElectionsComponent],
    providers: [
      provideTranslateService(),
      { provide: LanguageService, useValue: { lang: signal(opts.lang ?? 'en') } },
      { provide: GovernanceService, useValue: { constants: opts.constants ?? (() => of({ council_posts: POSTS })) } },
      { provide: ElectionsService, useValue: service },
    ],
  });
  const fixture = TestBed.createComponent(MemberElectionsComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, component: fixture.componentInstance, el, service, render: () => fixture.detectChanges() };
}

const httpError = (status: number, detail?: string) => () =>
  throwError(() => ({ status, error: detail ? { detail } : {} }));

afterEach(() => vi.restoreAllMocks());

describe('MemberElectionsComponent list states', () => {
  it('shows a loader while elections load', () => {
    const { el } = setup({ list: () => NEVER });
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows the empty state when only draft/cancelled elections exist', () => {
    const { el, service } = setup({ list: () => of({ total: 1, items: [election({ status: 'draft' })] }) });
    expect(el.querySelector('.gov-empty')).not.toBeNull();
    expect(service.myElection).not.toHaveBeenCalled();
  });

  it('shows a load error when listing fails and tolerates constants failure', () => {
    const { el, component } = setup({
      list: () => throwError(() => new Error('x')),
      constants: () => throwError(() => new Error('x')),
    });
    expect(el.querySelector('.error-box')?.textContent).toContain('elections.member.loadError');
    expect(component.councilPosts()).toEqual([]);
  });

  it('shows the detail loader and detail error', () => {
    const loading = setup({ my: () => NEVER });
    expect(loading.el.querySelectorAll('app-section-loader').length).toBe(1);
    TestBed.resetTestingModule();
    const failed = setup({ my: httpError(403, 'Forbidden') });
    expect(failed.el.querySelector('.error-box')?.textContent).toContain('Forbidden');
    failed.service.myElection.mockImplementation(httpError(500));
    failed.component.select(1);
    expect(failed.component.error()).toBe('elections.member.loadError');
  });

  it('selects an election via its tab', () => {
    const { el, service } = setup();
    (el.querySelector('.ds-tab') as HTMLButtonElement).click();
    expect(service.myElection).toHaveBeenCalledTimes(2);
  });
});

describe('MemberElectionsComponent nominations', () => {
  it('renders the eligible banner, posts and my nomination chips', () => {
    const { el } = setup();
    expect(el.querySelector('.me-banner-warn')).toBeNull();
    expect(el.querySelectorAll('#me-post option').length).toBe(3);
    expect(el.querySelectorAll('.gov-item-chiprow .ds-tag').length).toBe(3);
    expect(el.textContent).toContain('unknown');
  });

  it('renders ineligible banners for live and snapshot sources in Bangla', () => {
    const { el, component, render } = setup({
      lang: 'bn',
      my: () => of(myElection({ eligible: false, myNominations: [], nominationStart: '', results: null })),
    });
    expect(el.querySelector('.me-banner-warn')).not.toBeNull();
    expect(el.textContent).toContain('elections.member.eligibleNo');
    expect(el.querySelector('#me-post')).toBeNull();
    component.detail.set(myElection({ eligible: false, eligibilitySource: 'snapshot' }));
    render();
    expect(el.textContent).toContain('elections.member.eligibleNoSnapshot');
    expect(component.postLabel(POSTS[0])).toBe('সভাপতি');
  });

  it('nominates self, reloads silently, and reports errors', () => {
    const { component, service, render, el } = setup();
    component.nominateSelf();
    expect(service.nominateSelf).not.toHaveBeenCalled();
    component.nominatePostKey = 'treasurer';
    component.nominateStatement = '  Me  ';
    component.nominateSelf();
    expect(service.nominateSelf).toHaveBeenCalledWith(1, 'treasurer', 'Me');
    expect(component.nominatePostKey).toBe('');
    expect(service.myElection).toHaveBeenCalledTimes(2);

    service.nominateSelf.mockImplementation(httpError(409, 'Already'));
    component.nominatePostKey = 'president';
    component.nominateSelf();
    render();
    expect(el.querySelector('.field-error')?.textContent).toContain('Already');
    service.nominateSelf.mockImplementation(httpError(500));
    component.nominateSelf();
    expect(component.nominateError()).toBe('elections.member.nominateError');
  });

  it('submits the nomination form', async () => {
    const { component, service, el, fixture } = setup();
    component.nominatePostKey = 'treasurer';
    fixture.detectChanges();
    await fixture.whenStable();
    el.querySelector('.ds-card form')!.dispatchEvent(new Event('submit'));
    expect(service.nominateSelf).toHaveBeenCalled();
  });
});

describe('MemberElectionsComponent voting', () => {
  it('renders the ballot, picks, toggles and casts a vote via the confirm modal', () => {
    const { el, component, service, render, fixture } = setup({ my: () => of(VOTING) });
    expect(el.querySelector('.ds-badge-green')).not.toBeNull();
    const cards = el.querySelectorAll('.me-candidate');
    expect(cards.length).toBe(2);
    expect(cards[1].querySelector('.me-candidate-avatar')?.textContent).toBe('6');
    (cards[0] as HTMLButtonElement).click();
    (cards[0] as HTMLButtonElement).click();
    expect(component.votePicks['president']).toBeNull();
    (cards[1] as HTMLButtonElement).click();
    render();
    (el.querySelector('.me-vote-block .form-actions button') as HTMLButtonElement).click();
    expect(component.voteTarget()).toBe('president');
    fixture.debugElement.query(By.css('app-confirm-modal')).triggerEventHandler('confirm');
    expect(service.castVote).toHaveBeenCalledWith(1, 'president', 12);
    expect(component.voteTarget()).toBeNull();
  });

  it('cancels the confirm modal and ignores confirm without a pick', () => {
    const { component, service, fixture } = setup({ my: () => of(VOTING) });
    component.askCastVote('president');
    fixture.debugElement.query(By.css('app-confirm-modal')).triggerEventHandler('cancel');
    expect(component.voteTarget()).toBeNull();
    component.askCastVote('president');
    component.confirmCastVote();
    expect(service.castVote).not.toHaveBeenCalled();
  });

  it('shows vote errors per post', () => {
    const { component, service, render, el } = setup({ my: () => of(VOTING) });
    service.castVote.mockImplementation(httpError(409, 'Duplicate'));
    component.pickVote('president', 11);
    component.askCastVote('president');
    component.confirmCastVote();
    render();
    expect(el.querySelector('.me-vote-block .field-error')?.textContent).toContain('Duplicate');
    service.castVote.mockImplementation(httpError(500));
    component.askCastVote('president');
    component.confirmCastVote();
    expect(component.voteErrors()['president']).toBe('elections.member.voteError');
  });

  it('shows no-candidates when the roster is empty', () => {
    const { el } = setup({ my: () => of({ ...VOTING, candidates: null }) });
    expect(el.textContent).toContain('elections.member.noCandidates');
  });
});

describe('MemberElectionsComponent results and complaints', () => {
  it('renders results with the winner highlighted', () => {
    const { el, component } = setup({
      my: () =>
        of(
          myElection({
            status: 'confirmed',
            results: [
              {
                postKey: 'president',
                votesTotal: 3,
                candidates: [
                  { memberId: 5, name: 'Alice', votes: 2 },
                  { memberId: 6, name: null, votes: 1 },
                ],
              },
              { postKey: 'secretary', votesTotal: 0, candidates: [{ memberId: 7, name: 'C', votes: 0 }] },
            ],
          } as Partial<MyElection>),
        ),
    });
    expect(el.querySelectorAll('.me-result-winner').length).toBe(1);
    expect(component.voteWidth({ postKey: 'x', votesTotal: 0, candidates: [] }, 0)).toBe(0);
    expect(component.candidateInitial({ name: null, memberId: '' })).toBe('?');
  });

  it('files a complaint and shows success and errors', () => {
    const { component, service, render, el } = setup();
    component.complaintSubject = ' Subject ';
    component.complaintDetails = ' Details ';
    component.fileComplaint();
    render();
    expect(service.fileComplaint).toHaveBeenCalledWith(1, 'Subject', 'Details', undefined);
    expect(el.querySelector('.gov-success')).not.toBeNull();
    component.complaintAgainst = 'Bob';
    service.fileComplaint.mockImplementation(httpError(400, 'Bad'));
    component.fileComplaint();
    render();
    expect(service.fileComplaint).toHaveBeenLastCalledWith(1, '', '', 'Bob');
    expect(component.complaintError()).toBe('Bad');
    service.fileComplaint.mockImplementation(httpError(500));
    component.fileComplaint();
    expect(component.complaintError()).toBe('elections.member.complaintError');
  });

  it('ignores complaint while busy or with no selection', () => {
    const { component, service } = setup({ list: () => of({ total: 0, items: [] }) });
    component.fileComplaint();
    component.nominateSelf();
    component.confirmCastVote();
    expect(service.fileComplaint).not.toHaveBeenCalled();
  });

  it('formats dates including empty and invalid', () => {
    const { component } = setup();
    expect(component.fmtDate(null)).toBe('—');
    expect(component.fmtDate('bad-date-value')).toBe('bad-date-value');
    expect(component.fmtDate('2026-01-01T10:00:00Z')).not.toBe('');
  });
});
