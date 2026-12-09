import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../../public/i18n/bn.json';
import type { EventItem } from '../../../core/models/content.model';
import { UpcomingEventsComponent } from './upcoming-events.component';

const NOW = new Date('2026-06-15T12:00:00Z');

function event(id: string, startAt: string, location: string | null = null): EventItem {
  return {
    id,
    title: `Event ${id}`,
    description: null,
    location,
    categoryId: null,
    startAt,
    endAt: null,
    isPublished: true,
    isMembersOnly: false,
    createdAt: '2026-01-01T00:00:00+00:00',
    updatedAt: '2026-01-01T00:00:00+00:00',
  };
}

function setup(events?: readonly EventItem[]) {
  TestBed.configureTestingModule({
    imports: [UpcomingEventsComponent],
    providers: [provideRouter([]), provideTranslateService()],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(UpcomingEventsComponent);
  if (events) fixture.componentRef.setInput('events', events);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  const rows = () => [...el.querySelectorAll<HTMLAnchorElement>('.upcoming-row')];
  return { fixture, el, rows };
}

describe('UpcomingEventsComponent', () => {
  beforeEach(() => {
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(NOW);
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  it('shows the empty message by default (no events input)', () => {
    const { el, rows } = setup();
    expect(rows()).toHaveLength(0);
    expect(el.querySelector('.upcoming-empty')?.textContent).toContain(bn.events.noUpcoming);
  });

  it('shows the empty message when every event is in the past', () => {
    const { el, rows } = setup([event('1', '2026-06-01T10:00:00Z')]);
    expect(rows()).toHaveLength(0);
    expect(el.querySelector('.upcoming-empty')).not.toBeNull();
  });

  it('lists future events with a link to each detail page', () => {
    const { rows } = setup([event('7', '2026-07-01T10:00:00Z', 'Hall')]);
    expect(rows()).toHaveLength(1);
    expect(rows()[0]!.getAttribute('href')).toBe('/events/7');
    expect(rows()[0]!.textContent).toContain('Event 7');
    expect(rows()[0]!.textContent).toContain('Hall');
  });

  it('omits the location separator when there is no location', () => {
    const { rows } = setup([event('7', '2026-07-01T10:00:00Z', null)]);
    expect(rows()[0]!.querySelector('.upcoming-meta')?.textContent).not.toContain('·');
  });

  it('caps the list at three and skips past events', () => {
    const { rows } = setup([
      event('past', '2026-01-01T10:00:00Z'),
      event('a', '2026-07-01T10:00:00Z'),
      event('b', '2026-07-02T10:00:00Z'),
      event('c', '2026-07-03T10:00:00Z'),
      event('d', '2026-07-04T10:00:00Z'),
    ]);
    const hrefs = rows().map((r) => r.getAttribute('href'));
    expect(hrefs).toEqual(['/events/a', '/events/b', '/events/c']);
  });

  it('always links to the full events list', () => {
    const { el } = setup();
    expect(el.querySelector('.upcoming-all')?.getAttribute('href')).toBe('/events');
  });

  it('reacts to input changes', () => {
    const { fixture, rows } = setup([]);
    fixture.componentRef.setInput('events', [event('x', '2026-08-01T10:00:00Z')]);
    fixture.detectChanges();
    expect(rows()).toHaveLength(1);
  });
});
