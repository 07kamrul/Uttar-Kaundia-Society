import { signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { of, throwError } from 'rxjs';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { provideRouter } from '@angular/router';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../public/i18n/bn.json';
import { HomeComponent } from './home.component';
import { PublicStatsService, type PublicStats } from '../../core/services/public-stats.service';
import { ContentService } from '../../core/services/content.service';
import { HelplineService, type Helpline } from '../../core/services/helpline.service';
import type { EventItem, Notice } from '../../core/models/content.model';

const HELPLINE_OFF: Helpline = { phone: null, whatsapp: null, hoursText: null, enabled: false };

function notice(id: string, title: string): Notice {
  return {
    id,
    title,
    body: `${title} body`,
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

interface SetupOptions {
  stats?: PublicStats | 'error';
  notices?: Notice[] | 'error';
  events?: EventItem[];
  helpline?: Helpline;
}

describe('HomeComponent (OnPush)', () => {
  const stats: PublicStats = {
    pendingCount: 4,
    approvedCount: 11,
    monthlySubscriptionTotal: 250,
  };

  function setup(options: SetupOptions = {}) {
    const result = options.stats ?? stats;
    const notices = options.notices ?? [];
    const ensureLoaded = vi.fn();
    TestBed.configureTestingModule({
      imports: [HomeComponent],
      providers: [
        provideRouter([]),
        provideTranslateService(),
        {
          provide: PublicStatsService,
          useValue: {
            getStats: () =>
              result === 'error' ? throwError(() => new Error('stats down')) : of(result),
          },
        },
        {
          provide: ContentService,
          useValue: {
            listNotices: () =>
              notices === 'error' ? throwError(() => new Error('down')) : of(notices),
            listEvents: () => of(options.events ?? []),
          },
        },
        {
          provide: HelplineService,
          useValue: { helpline: signal(options.helpline ?? HELPLINE_OFF), ensureLoaded },
        },
      ],
    });
    const t = TestBed.inject(TranslateService);
    t.setTranslation('bn', bn);
    t.use('bn');
    const fixture = TestBed.createComponent(HomeComponent);
    fixture.detectChanges();
    return { fixture, el: fixture.nativeElement as HTMLElement, ensureLoaded };
  }

  it('renders loaded stats despite OnPush, in Bangla digits', () => {
    const { el } = setup();
    const card = el.querySelector('[data-testid="stat-card"]')?.textContent ?? '';
    expect(card).toContain('৪');
    expect(card).toContain('১১');
    expect(card).toContain('৳ ২৫০');
  });

  it('falls back to zeros when the stats request fails', () => {
    const { fixture } = setup({ stats: 'error' });
    expect(fixture.componentInstance.stats()).toEqual({
      pendingCount: 0,
      approvedCount: 0,
      monthlySubscriptionTotal: 0,
    });
  });

  it('shows the three how-it-works steps', () => {
    const { el } = setup();
    const steps = el.querySelectorAll('[data-testid="how-steps"] li');
    expect(steps).toHaveLength(3);
    expect(steps[0].textContent).toContain(bn.home.steps.applyTitle);
  });

  it('shows the latest three notices with links to their detail pages', () => {
    const { el } = setup({
      notices: ['1', '2', '3', '4'].map((id) => notice(id, `Notice ${id}`)),
    });
    const cards = el.querySelectorAll('[data-testid="latest-notices"] article');
    expect(cards).toHaveLength(3);
    expect(cards[0].querySelector('a')?.getAttribute('href')).toBe('/notices/1');
  });

  it('shows the empty notice state when nothing is published', () => {
    const { el } = setup({ notices: [] });
    expect(el.querySelector('[data-testid="latest-notices"]')?.textContent).toContain(
      bn.home.noNotice,
    );
  });

  it('shows a retryable error when notices fail to load', () => {
    const { el } = setup({ notices: 'error' });
    expect(el.querySelector('[data-testid="latest-notices"] app-load-error')).not.toBeNull();
  });

  it('shows up to two upcoming events and skips past ones', () => {
    const now = Date.now();
    const { el } = setup({
      events: [
        event('1', 'Soon', new Date(now + 60_000).toISOString()),
        event('2', 'Later', new Date(now + 120_000).toISOString()),
        event('3', 'Much later', new Date(now + 180_000).toISOString()),
        event('4', 'Old', new Date(now - 60_000).toISOString()),
      ],
    });
    const titles = [...el.querySelectorAll('[data-testid="upcoming-events"] h3')].map((h) =>
      h.textContent?.trim(),
    );
    expect(titles).toEqual(['Soon', 'Later']);
  });

  it('hides the help strip when no helpline is configured', () => {
    const { el, ensureLoaded } = setup();
    expect(ensureLoaded).toHaveBeenCalled();
    expect(el.querySelector('[data-testid="help-strip"]')).toBeNull();
  });

  it('shows call and WhatsApp buttons with office hours from the helpline', () => {
    const { el } = setup({
      helpline: {
        phone: '+8801712345678',
        whatsapp: '+8801712345678',
        hoursText: 'Sat-Thu 9-5',
        enabled: true,
      },
    });
    const strip = el.querySelector('[data-testid="help-strip"]');
    expect(strip?.textContent).toContain('Sat-Thu 9-5');
    expect(strip?.querySelector('a[href="tel:+8801712345678"]')?.textContent).toContain(
      bn.help.call,
    );
    expect(strip?.querySelector('a[href="https://wa.me/8801712345678"]')).not.toBeNull();
  });
});
