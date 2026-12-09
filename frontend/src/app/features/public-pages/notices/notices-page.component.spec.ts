import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../public/i18n/bn.json';
import { ConfigListService } from '../../../core/services/config-list.service';
import { ContentService } from '../../../core/services/content.service';
import type { EventItem, Notice } from '../../../core/models/content.model';
import { NoticesPageComponent } from './notices-page.component';

function notice(id: string, title: string, body: string): Notice {
  return {
    id,
    title,
    body,
    categoryId: null,
    isPublished: true,
    isMembersOnly: false,
    publishAt: '2026-11-12T10:00:00+00:00',
    createdAt: '2026-11-01T00:00:00+00:00',
    updatedAt: '2026-11-01T00:00:00+00:00',
  };
}

function event(id: string, title: string, startAt: string): EventItem {
  return {
    id,
    title,
    description: null,
    location: 'Hall',
    categoryId: null,
    startAt,
    endAt: null,
    isPublished: true,
    isMembersOnly: false,
    createdAt: '2026-01-01T00:00:00+00:00',
    updatedAt: '2026-01-01T00:00:00+00:00',
  };
}

function setup(rows: Notice[] | 'error', events: EventItem[] = []) {
  const listNotices = vi.fn(() => (rows === 'error' ? throwError(() => new Error('x')) : of(rows)));
  TestBed.configureTestingModule({
    imports: [NoticesPageComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: ContentService, useValue: { listNotices, listEvents: () => of(events) } },
      { provide: ConfigListService, useValue: { getItems: () => of([]) } },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(NoticesPageComponent);
  fixture.detectChanges();
  return { fixture, el: fixture.nativeElement as HTMLElement, listNotices };
}

function cardTitles(el: HTMLElement): string[] {
  return [...el.querySelectorAll('[data-testid="notice-card"] h2')].map(
    (h) => h.textContent?.trim() ?? '',
  );
}

function search(el: HTMLElement, value: string): void {
  const input = el.querySelector<HTMLInputElement>('input[type="search"]')!;
  input.value = value;
  input.dispatchEvent(new Event('input'));
}

describe('NoticesPageComponent', () => {
  it('shows the notices | events segmented tab with notices as the current page', () => {
    const { el } = setup([]);
    const nav = el.querySelector('nav[data-testid="content-tabs"]');
    const links = [...(nav?.querySelectorAll('a') ?? [])];
    expect(links.map((a) => a.getAttribute('href'))).toEqual(['/notices', '/events']);
    expect(links[0].getAttribute('aria-current')).toBe('page');
    expect(links[1].getAttribute('aria-current')).toBeNull();
  });

  it('renders every loaded notice as a card', () => {
    const { el } = setup([notice('1', 'AGM', 'Annual meeting'), notice('2', 'Road', 'Repairs')]);
    expect(cardTitles(el)).toEqual(['AGM', 'Road']);
  });

  it('filters the loaded list by title or body as the user types, ignoring case', () => {
    const { fixture, el } = setup([
      notice('1', 'Annual General Meeting', 'Friday at the office'),
      notice('2', 'Road repair', 'Block B road works start soon'),
    ]);
    search(el, 'block b');
    fixture.detectChanges();
    expect(cardTitles(el)).toEqual(['Road repair']);

    search(el, 'annual');
    fixture.detectChanges();
    expect(cardTitles(el)).toEqual(['Annual General Meeting']);
  });

  it('shows a no-match message when the search finds nothing', () => {
    const { fixture, el } = setup([notice('1', 'AGM', 'Annual meeting')]);
    search(el, 'zzz');
    fixture.detectChanges();
    expect(cardTitles(el)).toEqual([]);
    expect(el.textContent).toContain(bn.notices.noMatch);
  });

  it('shows the empty state when nothing is published', () => {
    const { el } = setup([]);
    expect(el.textContent).toContain(bn.notices.empty);
  });

  it('shows the load error with a retry that reloads the list', () => {
    const { fixture, el, listNotices } = setup('error');
    expect(el.querySelector('app-load-error')).not.toBeNull();
    el.querySelector<HTMLButtonElement>('app-load-error button')!.click();
    fixture.detectChanges();
    expect(listNotices).toHaveBeenCalledTimes(2);
  });

  it('lists upcoming events in the sidebar', () => {
    const soon = new Date(Date.now() + 3_600_000).toISOString();
    const { el } = setup([], [event('9', 'Reunion', soon)]);
    expect(el.querySelector('[data-testid="upcoming-events"]')?.textContent).toContain('Reunion');
  });
});
