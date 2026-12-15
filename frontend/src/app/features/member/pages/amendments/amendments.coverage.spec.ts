import { ChangeDetectorRef, signal } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import {
  AmendmentsService,
  type AmendmentProposal,
  type ConstitutionVersion,
} from '../../../../core/services/amendments.service';
import { LanguageService } from '../../../../core/services/language.service';
import { MemberAmendmentsComponent } from './amendments.component';

function proposal(overrides: Partial<AmendmentProposal> = {}): AmendmentProposal {
  return {
    id: 1,
    proposalNo: 'AP-1',
    title: 'Change article 5',
    rationale: 'Because',
    proposedText: 'New text',
    currentVersionId: 1,
    proposedByMemberId: 3,
    proposedByMemberName: 'Me',
    proposedByAdminId: null,
    status: 'submitted',
    isDissolution: false,
    meetingId: null,
    meetingNo: null,
    meetingDate: null,
    meetingNoticePublishedAt: null,
    votesFor: null,
    votesAgainst: null,
    votesAbstain: null,
    requiredMajority: 'two_thirds',
    decidedAt: null,
    decisionNote: null,
    adoptedVersionNo: null,
    createdAt: '2026-01-01',
    ...overrides,
  } as AmendmentProposal;
}

function version(overrides: Partial<ConstitutionVersion> = {}): ConstitutionVersion {
  return {
    id: 1,
    versionNo: 2,
    fullText: 'Full constitution',
    changesSummary: 'Summary',
    adoptedAt: null,
    sourceAmendmentId: null,
    isCurrent: true,
    createdAt: '2026-01-01',
    ...overrides,
  };
}

interface Options {
  proposals?: () => Observable<AmendmentProposal[]>;
  versions?: () => Observable<ConstitutionVersion[]>;
}

function rerender(fixture: ComponentFixture<unknown>): void {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

function setup(opts: Options = {}) {
  const service = {
    myProposals: vi.fn(
      opts.proposals ??
        (() =>
          of([
            proposal(),
            proposal({ id: 2, status: 'adopted', adoptedVersionNo: 3, decisionNote: 'Approved', isDissolution: true }),
            proposal({ id: 3, status: 'rejected' }),
            proposal({ id: 4, status: 'scheduled' }),
            proposal({ id: 5, status: 'withdrawn' }),
          ])),
    ),
    versions: vi.fn(
      opts.versions ?? (() => of([version(), version({ id: 2, versionNo: 1, isCurrent: false, changesSummary: null })])),
    ),
    createProposal: vi.fn((_input: object): Observable<unknown> => of({})),
    withdrawProposal: vi.fn((_id: number): Observable<unknown> => of({})),
  };
  TestBed.configureTestingModule({
    imports: [MemberAmendmentsComponent],
    providers: [
      provideTranslateService(),
      { provide: LanguageService, useValue: { lang: signal('en') } },
      { provide: AmendmentsService, useValue: service },
    ],
  });
  const fixture = TestBed.createComponent(MemberAmendmentsComponent);
  fixture.detectChanges();
  return {
    fixture,
    component: fixture.componentInstance,
    el: fixture.nativeElement as HTMLElement,
    service,
    render: () => rerender(fixture),
  };
}

const httpError = (detail?: string) => () => throwError(() => ({ status: 400, error: detail ? { detail } : {} }));

afterEach(() => vi.restoreAllMocks());

describe('MemberAmendmentsComponent proposals list', () => {
  it('shows the loader while proposals load', () => {
    const { el } = setup({ proposals: () => NEVER });
    expect(el.querySelector('app-section-loader')).not.toBeNull();
  });

  it('shows a retryable load error', () => {
    let fail = true;
    const { el, service, render } = setup({
      proposals: () => (fail ? throwError(() => new Error('x')) : of([])),
      versions: () => throwError(() => new Error('x')),
    });
    expect(el.querySelector('.retry-btn')).not.toBeNull();
    fail = false;
    (el.querySelector('.retry-btn') as HTMLButtonElement).click();
    render();
    expect(service.myProposals).toHaveBeenCalledTimes(2);
    expect(el.textContent).toContain('amendments.noProposals');
    expect(el.textContent).toContain('amendments.noVersions');
  });

  it('renders proposals with every status variant and withdraw buttons', () => {
    const { el, component } = setup();
    expect(el.querySelectorAll('.gov-item').length).toBe(5);
    expect(el.querySelectorAll('.gov-item-note').length).toBe(1);
    expect(el.querySelectorAll('.gov-item button').length).toBe(2);
    expect(el.querySelector('.gov-hero-side')).not.toBeNull();
    expect(component.statusTone('adopted')).toBe('good');
    expect(component.statusTone('rejected')).toBe('bad');
    expect(component.statusTone('withdrawn')).toBe('warn');
    expect(component.statusTone('submitted')).toBe('neutral');
  });

  it('falls back to version 1 when no version is current', () => {
    const { component } = setup({ versions: () => of([version({ isCurrent: false })]) });
    expect(component.currentVersionNo()).toBe(1);
  });
});

describe('MemberAmendmentsComponent versions', () => {
  it('expands and collapses a version', () => {
    const { el, render, component } = setup();
    const heads = el.querySelectorAll('.am-version-head');
    (heads[0] as HTMLButtonElement).click();
    render();
    expect(el.querySelector('.am-version-text')?.textContent).toContain('Full constitution');
    (heads[1] as HTMLButtonElement).click();
    render();
    expect(component.expandedVersionId()).toBe(2);
    (heads[1] as HTMLButtonElement).click();
    expect(component.expandedVersionId()).toBeNull();
  });
});

describe('MemberAmendmentsComponent propose', () => {
  it('shows the dissolution warning and proposes successfully', () => {
    const { component, service, render, el } = setup();
    component.formTitle = ' Title ';
    component.formRationale = ' Why ';
    component.formText = 'Text';
    component.formDissolution = true;
    render();
    expect(el.querySelector('.am-dissolution-warning')).not.toBeNull();
    el.querySelector('form')!.dispatchEvent(new Event('submit'));
    render();
    expect(service.createProposal).toHaveBeenCalledWith({
      title: 'Title',
      rationale: 'Why',
      proposedText: 'Text',
      isDissolution: true,
    });
    expect(component.formTitle).toBe('');
    expect(el.querySelector('.gov-success')).not.toBeNull();
    expect(service.myProposals).toHaveBeenCalledTimes(2);
  });

  it('shows server and fallback errors and ignores submit while saving', () => {
    const { component, service, render, el } = setup();
    service.createProposal.mockImplementation(httpError('Too long'));
    component.propose();
    render();
    expect(el.querySelector('.field-error')?.textContent).toContain('Too long');
    service.createProposal.mockImplementation(httpError());
    component.propose();
    expect(component.formError()).toBe('amendments.submitError');
    component.saving.set(true);
    component.propose();
    expect(service.createProposal).toHaveBeenCalledTimes(2);
  });
});

describe('MemberAmendmentsComponent withdraw', () => {
  it('withdraws via the confirm modal', () => {
    const { el, component, service, fixture, render } = setup();
    (el.querySelector('.gov-item button') as HTMLButtonElement).click();
    render();
    expect(component.withdrawTarget()?.id).toBe(1);
    fixture.debugElement.query(By.css('app-confirm-modal')).triggerEventHandler('confirm');
    expect(service.withdrawProposal).toHaveBeenCalledWith(1);
    expect(component.withdrawTarget()).toBeNull();
  });

  it('cancels, ignores empty confirm, and reports errors', () => {
    const { component, service, fixture, render, el } = setup();
    component.askWithdraw(proposal());
    fixture.debugElement.query(By.css('app-confirm-modal')).triggerEventHandler('cancel');
    expect(component.withdrawTarget()).toBeNull();
    component.confirmWithdraw();
    expect(service.withdrawProposal).not.toHaveBeenCalled();
    service.withdrawProposal.mockImplementation(httpError('Locked'));
    component.askWithdraw(proposal());
    component.confirmWithdraw();
    render();
    expect(el.querySelector('.error-box')?.textContent).toContain('Locked');
    service.withdrawProposal.mockImplementation(httpError());
    component.askWithdraw(proposal());
    component.confirmWithdraw();
    expect(component.error()).toBe('amendments.withdrawError');
  });
});
