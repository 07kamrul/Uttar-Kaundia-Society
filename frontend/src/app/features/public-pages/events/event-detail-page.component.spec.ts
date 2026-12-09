import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap, provideRouter } from '@angular/router';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { BehaviorSubject, Subject, of, throwError, type Observable } from 'rxjs';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import bn from '../../../../../public/i18n/bn.json';
import { ConfigListService } from '../../../core/services/config-list.service';
import { ContentService } from '../../../core/services/content.service';
import type { ConfigListItem } from '../../../core/models/admin.model';
import type { EventItem } from '../../../core/models/content.model';
import { EventDetailPageComponent } from './event-detail-page.component';

function event(id: string, over: Partial<EventItem> = {}): EventItem {
  return {
    id,
    title: `Event ${id}`,
    description: `Event ${id} description`,
    location: 'Community Hall',
    categoryId: null,
    startAt: '2026-07-01T10:00:00Z',
    endAt: null,
    isPublished: true,
    isMembersOnly: false,
    createdAt: '2026-01-01T00:00:00+00:00',
    updatedAt: '2026-01-01T00:00:00+00:00',
    ...over,
  };
}

interface Options {
  events?: Observable<EventItem[]>;
  categories?: Observable<ConfigListItem[]>;
}

function setup(id: string, opts: Options = {}) {
  const params$ = new BehaviorSubject(convertToParamMap({ id }));
  TestBed.configureTestingModule({
    imports: [EventDetailPageComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: ActivatedRoute, useValue: { paramMap: params$.asObservable() } },
      {
        provide: ContentService,
        useValue: { listEvents: () => opts.events ?? of([event('1'), event('2')]) },
      },
      {
        provide: ConfigListService,
        useValue: { getItems: () => opts.categories ?? of([]) },
      },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(EventDetailPageComponent);
  fixture.detectChanges();
  return { fixture, el: fixture.nativeElement as HTMLElement, params$ };
}

describe('EventDetailPageComponent', () => {
  beforeEach(() => {
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(new Date('2026-06-15T12:00:00Z'));
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  it('renders title, description, location and the back link', () => {
    const { el } = setup('2');
    expect(el.querySelector('h1')?.textContent).toContain('Event 2');
    expect(el.textContent).toContain('Event 2 description');
    expect(el.textContent).toContain('Community Hall');
    expect(el.querySelector('.back-link')?.getAttribute('href')).toBe('/events');
  });

  it('shows the loader while the feed is pending', () => {
    const pending = new Subject<EventItem[]>();
    const { fixture, el } = setup('2', { events: pending });
    expect(el.querySelector('app-section-loader')).not.toBeNull();
    expect(el.querySelector('h1')).toBeNull();

    pending.next([event('2')]);
    fixture.detectChanges();
    expect(el.querySelector('app-section-loader')).toBeNull();
    expect(el.querySelector('h1')).not.toBeNull();
  });

  it('follows the route id when only the :id param changes', () => {
    const { fixture, el, params$ } = setup('1');
    expect(el.querySelector('h1')?.textContent).toContain('Event 1');

    params$.next(convertToParamMap({ id: '2' }));
    fixture.detectChanges();
    expect(el.querySelector('h1')?.textContent).toContain('Event 2');

    params$.next(convertToParamMap({ id: '99' }));
    fixture.detectChanges();
    expect(el.textContent).toContain(bn.events.notFound);
  });

  it('shows the not-found state for an unknown id', () => {
    const { el } = setup('99');
    expect(el.textContent).toContain(bn.events.notFound);
    expect(el.querySelector('h1')).toBeNull();
  });

  it('shows the not-found state when the feed fails to load', () => {
    const { el } = setup('1', { events: throwError(() => new Error('boom')) });
    expect(el.textContent).toContain(bn.events.notFound);
  });

  it('marks a future event as upcoming and a past event as done', () => {
    const upcoming = setup('1').el;
    expect(upcoming.querySelector('.card-chip')?.textContent).toContain(bn.events.upcoming);
    TestBed.resetTestingModule();

    const past = setup('1', {
      events: of([event('1', { startAt: '2026-01-01T10:00:00Z' })]),
    }).el;
    expect(past.querySelector('.card-chip')?.textContent).toContain(bn.events.done);
  });

  it('shows the end time only when endAt is set', () => {
    const without = setup('1').el;
    expect(without.textContent).not.toContain(bn.events.detail.endsAt);
    TestBed.resetTestingModule();

    const withEnd = setup('1', {
      events: of([event('1', { endAt: '2026-07-01T12:00:00Z' })]),
    }).el;
    expect(withEnd.textContent).toContain(bn.events.detail.endsAt);
  });

  it('hides location and description when absent', () => {
    const { el } = setup('1', {
      events: of([event('1', { location: null, description: null })]),
    });
    expect(el.textContent).not.toContain(bn.events.detail.location);
    expect(el.querySelector('.detail-body')).toBeNull();
  });

  it('shows the category chip when the category resolves', () => {
    const categories: ConfigListItem[] = [{ id: 'c1', label: 'Picnic' } as ConfigListItem];
    const { el } = setup('1', {
      events: of([event('1', { categoryId: 'c1' })]),
      categories: of(categories),
    });
    expect(el.textContent).toContain('Picnic');
  });

  it('still renders the event when the category lookup fails', () => {
    const { el } = setup('1', {
      events: of([event('1', { categoryId: 'c1' })]),
      categories: throwError(() => new Error('nope')),
    });
    expect(el.querySelector('h1')?.textContent).toContain('Event 1');
    expect(el.querySelectorAll('.card-chip')).toHaveLength(1);
  });
});
