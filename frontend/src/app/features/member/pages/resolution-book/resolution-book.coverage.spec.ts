import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideTranslateService } from '@ngx-translate/core';
import { NEVER, Observable, of, throwError } from 'rxjs';
import { afterEach, vi } from 'vitest';
import { AuthService } from '../../../../core/services/auth.service';
import { LanguageService } from '../../../../core/services/language.service';
import {
  ResolutionBookService,
  type DashboardSummary,
  type MeetingListItem,
  type MeetingPage,
} from '../../../../core/services/resolution-book.service';
import { ResolutionBookComponent } from './resolution-book.component';

function meeting(overrides: Partial<MeetingListItem> = {}): MeetingListItem {
  return {
    id: 1,
    meetingNo: 'M-001',
    date: '2026-01-10',
    time: '10:00',
    meetingType: 'online',
    chairperson: 'Chair',
    nextMeetingDate: null,
    status: 'completed',
    councilType: 'executive',
    noticePublishedAt: null,
    scheduledStartAt: null,
    quorumPresent: null,
    quorumRequired: null,
    quorumAcknowledged: false,
    resolutionCount: 2,
    attendancePresent: 5,
    attendanceTotal: 7,
    attendancePercent: 71,
    ...overrides,
  };
}

function summary(overrides: Partial<DashboardSummary> = {}): DashboardSummary {
  return {
    totalMeetings: 3,
    meetingsThisYear: 2,
    averageAttendancePercent: 80,
    openActionItems: 1,
    upcomingMeetingDate: '2026-02-01',
    recentMeetings: [],
    ...overrides,
  };
}

interface Options {
  summary?: () => Observable<DashboardSummary>;
  list?: () => Observable<MeetingPage>;
  canManage?: boolean;
}

function setup(opts: Options = {}) {
  const service = {
    summary: vi.fn(opts.summary ?? (() => of(summary()))),
    listMeetings: vi.fn((_params: Record<string, unknown>) =>
      (opts.list ?? (() => of({ total: 1, items: [meeting()] })))(),
    ),
  };
  TestBed.configureTestingModule({
    imports: [ResolutionBookComponent],
    providers: [
      provideTranslateService(),
      provideRouter([]),
      { provide: LanguageService, useValue: { lang: signal('en') } },
      { provide: AuthService, useValue: { hasPermission: () => opts.canManage ?? false } },
      { provide: ResolutionBookService, useValue: service },
    ],
  });
  const fixture = TestBed.createComponent(ResolutionBookComponent);
  fixture.detectChanges();
  return { fixture, component: fixture.componentInstance, el: fixture.nativeElement as HTMLElement, service };
}

afterEach(() => vi.restoreAllMocks());

describe('ResolutionBookComponent states', () => {
  it('shows skeletons while the summary is loading', () => {
    const { el } = setup({ summary: () => NEVER });
    expect(el.querySelector('.rb-skeletons')).not.toBeNull();
  });

  it('shows an error box and retries via load()', () => {
    let fail = true;
    const { el, fixture, service } = setup({
      summary: () => (fail ? throwError(() => new Error('x')) : of(summary())),
    });
    expect(el.querySelector('.error-box')).not.toBeNull();
    fail = false;
    (el.querySelector('.error-box button') as HTMLButtonElement).click();
    fixture.detectChanges();
    expect(service.summary).toHaveBeenCalledTimes(2);
    expect(el.querySelector('.error-box')).toBeNull();
  });

  it('flags an error when the meeting list fails', () => {
    const { component } = setup({ list: () => throwError(() => new Error('x')) });
    expect(component.error()).toBe(true);
  });

  it('renders summary tiles, upcoming date, meetings and manage link', () => {
    const { el } = setup({
      canManage: true,
      list: () =>
        of({
          total: 2,
          items: [meeting(), meeting({ id: 2, time: null, meetingType: 'offline', status: 'scheduled' })],
        }),
    });
    expect(el.querySelectorAll('app-stat-tile').length).toBe(4);
    expect(el.querySelector('.rb-upcoming')).not.toBeNull();
    expect(el.querySelectorAll('.rb-meeting-card').length).toBe(2);
    expect(el.querySelector('a[routerLink="/resolution-book/add"], a[href="/resolution-book/add"]')).not.toBeNull();
  });

  it('hides the upcoming card when no upcoming date and zero open actions', () => {
    const { el } = setup({ summary: () => of(summary({ upcomingMeetingDate: null, openActionItems: 0 })) });
    expect(el.querySelector('.rb-upcoming')).toBeNull();
  });

  it('shows the empty state for no meetings and the filtered variant', () => {
    const { el, fixture, component } = setup({ list: () => of({ total: 0, items: [] }) });
    expect(el.querySelector('.rb-empty')?.textContent).toContain('rb.list.empty');
    component.query.set('abc');
    fixture.detectChanges();
    expect(el.querySelector('.rb-empty')?.textContent).toContain('rb.list.emptyFiltered');
  });
});

describe('ResolutionBookComponent filters and paging', () => {
  it('applies filters from the inputs and clears them', () => {
    const { el, fixture, component, service } = setup();
    const input = el.querySelector('.rb-search') as HTMLInputElement;
    input.value = ' term ';
    input.dispatchEvent(new Event('input'));
    input.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter' }));
    const selects = el.querySelectorAll('select.rb-select');
    (selects[0] as HTMLSelectElement).value = 'offline';
    selects[0].dispatchEvent(new Event('change'));
    (selects[1] as HTMLSelectElement).value = 'scheduled';
    selects[1].dispatchEvent(new Event('change'));
    component.dateFrom.set('2026-01-01');
    component.dateTo.set('2026-12-31');
    fixture.detectChanges();
    const last = service.listMeetings.mock.calls.at(-1)![0];
    expect(last).toMatchObject({ q: 'term', meeting_type: 'offline', meeting_status: 'scheduled' });

    const clear = Array.from(el.querySelectorAll('button')).find((b) =>
      b.textContent?.includes('rb.filters.clear'),
    ) as HTMLButtonElement;
    clear.click();
    fixture.detectChanges();
    expect(component.hasFilters()).toBe(false);
    expect(service.listMeetings.mock.calls.at(-1)![0]).toMatchObject({ q: undefined, offset: 0 });
  });

  it('paginates and clamps the target page', () => {
    const { el, fixture, component, service } = setup({
      list: () => of({ total: 25, items: [meeting()] }),
    });
    expect(component.totalPages()).toBe(3);
    const buttons = el.querySelectorAll('.rb-pagination button');
    (buttons[1] as HTMLButtonElement).click();
    fixture.detectChanges();
    expect(component.page()).toBe(1);
    (el.querySelectorAll('.rb-pagination button')[0] as HTMLButtonElement).click();
    expect(component.page()).toBe(0);
    component.goToPage(99);
    expect(component.page()).toBe(2);
    component.goToPage(-5);
    expect(component.page()).toBe(0);
    expect(service.listMeetings.mock.calls.at(-1)![0]).toMatchObject({ offset: 0, limit: 10 });
  });

  it('applies filters via the apply button', () => {
    const { el, service } = setup();
    const apply = Array.from(el.querySelectorAll('button')).find((b) =>
      b.textContent?.includes('rb.filters.apply'),
    ) as HTMLButtonElement;
    apply.click();
    expect(service.listMeetings).toHaveBeenCalledTimes(2);
  });
});
