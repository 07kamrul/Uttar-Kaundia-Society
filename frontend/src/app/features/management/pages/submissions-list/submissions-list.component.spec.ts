import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of } from 'rxjs';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { SubmissionSummary } from '../../../../core/models/admin.model';
import { AdminService } from '../../../../core/services/admin.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { SubmissionsListComponent } from './submissions-list.component';

const row = (
  id: string,
  needsDag: boolean,
  extra: Partial<SubmissionSummary> = {},
): SubmissionSummary => ({
  id,
  fullName: `সদস্য ${id}`,
  mobile: '01711111111',
  status: 'pending',
  createdAt: '2026-01-01T00:00:00Z',
  needsDag,
  ...extra,
});

function render(rows: SubmissionSummary[]) {
  const listSubmissions = vi.fn(() => of(rows));
  TestBed.configureTestingModule({
    imports: [SubmissionsListComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: AdminService, useValue: { listSubmissions } },
      { provide: FeatureFlagService, useValue: { isEnabled: () => true } },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(SubmissionsListComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  const names = () =>
    [...el.querySelectorAll('tbody tr .person-name')].map((n) => n.textContent!.trim());
  return { fixture, el, listSubmissions, names };
}

describe('SubmissionsListComponent queue', () => {
  beforeEach(() => {
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(new Date('2026-01-11T10:00:00Z'));
  });
  afterEach(() => vi.useRealTimers());

  it('filters by status with chips that mark the active one', () => {
    const { fixture, el, listSubmissions } = render([row('1', false)]);
    const chips = [...el.querySelectorAll<HTMLButtonElement>('[data-testid="status-chip"]')];
    expect(chips.map((c) => c.dataset['status'])).toEqual(['pending', 'rejected', 'approved', '']);
    expect(chips[0].getAttribute('aria-pressed')).toBe('true');
    chips[2].click();
    fixture.detectChanges();
    expect(listSubmissions).toHaveBeenLastCalledWith('approved', undefined);
    expect(chips[2].getAttribute('aria-pressed')).toBe('true');
  });

  it('shows how many days a pending application has waited', () => {
    const { el } = render([row('1', false, { createdAt: '2026-01-08T09:00:00Z' })]);
    const waiting = el.querySelector('[data-testid="waiting-days"]')!;
    expect(waiting.textContent).toContain('৩ দিন');
  });

  it('does not show waiting time on a decided application', () => {
    const { el } = render([row('1', false, { status: 'approved' })]);
    expect(el.querySelector('[data-testid="waiting-days"]')).toBeNull();
  });

  it('lists the oldest first by default and can switch to newest first', () => {
    const { fixture, el, names } = render([
      row('1', false, { createdAt: '2026-01-09T00:00:00Z' }),
      row('2', false, { createdAt: '2026-01-02T00:00:00Z' }),
    ]);
    expect(names()).toEqual(['সদস্য 2', 'সদস্য 1']);
    const sort = el.querySelector<HTMLSelectElement>('[data-testid="queue-sort"]')!;
    sort.value = 'newest';
    sort.dispatchEvent(new Event('change'));
    fixture.detectChanges();
    expect(names()).toEqual(['সদস্য 1', 'সদস্য 2']);
  });

  it('shows the gold "দাগ দরকার" badge with its text, not color alone', () => {
    const { el } = render([row('1', true)]);
    const badge = el.querySelector('[data-testid="needs-dag-badge"]')!;
    expect(badge.classList).toContain('badge-gold');
    expect(badge.textContent).toContain('দাগ দরকার');
  });

  it('says nothing is waiting when the queue is empty', () => {
    const { el } = render([]);
    expect(el.textContent).toContain('কোনো আবেদন বাকি নেই');
  });

  it('hides its own page header when embedded in the applications page', () => {
    const { fixture, el } = render([row('1', false)]);
    fixture.componentRef.setInput('embedded', true);
    fixture.detectChanges();
    expect(el.querySelector('.page-header')).toBeNull();
  });
});

describe('SubmissionsListComponent', () => {
  it('shows "দাগ দরকার" only on the rows that need a dag', () => {
    TestBed.configureTestingModule({
      imports: [SubmissionsListComponent],
      providers: [
        provideRouter([]),
        provideTranslateService(),
        {
          provide: AdminService,
          useValue: { listSubmissions: () => of([row('1', true), row('2', false)]) },
        },
        { provide: FeatureFlagService, useValue: { isEnabled: () => false } },
      ],
    });
    const translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(SubmissionsListComponent);
    fixture.detectChanges();
    fixture.detectChanges();
    const rows = fixture.nativeElement.querySelectorAll('tbody tr') as NodeListOf<HTMLElement>;
    expect(rows[0].querySelector('[data-testid="needs-dag-badge"]')!.textContent).toContain(
      'দাগ দরকার',
    );
    expect(rows[1].querySelector('[data-testid="needs-dag-badge"]')).toBeNull();
  });
});
