import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { RouterTestingHarness } from '@angular/router/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import { AuthService } from '../../../../core/services/auth.service';
import { ElectionsService } from '../../../../core/services/elections.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { MemberService } from '../../../../core/services/member.service';
import { HubComponent } from './hub.component';

const ALL_PERMISSIONS = [
  'profile.view_own',
  'neighbour.view',
  'boundary.view',
  'notice.view',
  'event.view',
  'election.vote',
  'welfare_fund.apply',
  'land_complaint.create',
  'service_standard.view',
  'petition.create',
  'amendment.propose',
];

async function setup(opts: {
  hub: 'my-land' | 'organisation';
  permissions?: string[];
  mergedEntries?: boolean;
  elections?: unknown;
}) {
  const permissions = opts.permissions ?? ALL_PERMISSIONS;
  TestBed.configureTestingModule({
    providers: [
      provideTranslateService(),
      provideRouter([{ path: 'hub', component: HubComponent, data: { hub: opts.hub } }]),
      {
        provide: AuthService,
        useValue: {
          role: 'member',
          hasAnyPermission: (keys: string[]) => keys.some((k) => permissions.includes(k)),
        },
      },
      {
        provide: FeatureFlagService,
        useValue: { isEnabled: (k: string) => !!opts.mergedEntries && k === 'nav_merged_entries' },
      },
      {
        provide: MemberService,
        useValue: { getProfile: () => of({ properties: [] }), getPropertyRequests: () => of([]) },
      },
      {
        provide: ElectionsService,
        useValue: {
          listElections: () =>
            opts.elections === 'error'
              ? throwError(() => new Error('x'))
              : of(opts.elections ?? { items: [], today: '2026-10-13' }),
        },
      },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const harness = await RouterTestingHarness.create();
  await harness.navigateByUrl('/hub', HubComponent);
  harness.detectChanges();
  return harness;
}

const tiles = (h: RouterTestingHarness) =>
  [
    ...(h.routeNativeElement?.querySelectorAll(
      '[data-testid="hub-tile"], [data-testid="hub-row"]',
    ) ?? []),
  ] as HTMLAnchorElement[];
const hrefs = (h: RouterTestingHarness) => tiles(h).map((a) => a.getAttribute('href'));

describe('HubComponent', () => {
  it('"আমার জমি" has the new-property button and large tiles for neighbours and the plot map', async () => {
    const h = await setup({ hub: 'my-land' });
    const el = h.routeNativeElement as HTMLElement;
    expect(el.querySelector('h1')?.textContent).toContain('আমার জমি');
    const button = el.querySelector('[data-testid="new-property"]') as HTMLAnchorElement;
    expect(button.getAttribute('href')).toBe('/property-requests/new');
    expect(button.textContent).toContain('নতুন সম্পত্তির আবেদন');
    expect(hrefs(h)).toEqual(['/neighbours', '/plot-map']);
    expect(el.querySelector('app-my-land-properties')).not.toBeNull();
  });

  it('applies the same permission rules as the old menu', async () => {
    const h = await setup({ hub: 'my-land', permissions: ['profile.view_own'] });
    expect(h.routeNativeElement?.querySelector('[data-testid="new-property"]')).not.toBeNull();
    expect(hrefs(h)).toEqual([]);
  });

  it('hides the property section and button without profile access', async () => {
    const h = await setup({ hub: 'my-land', permissions: ['boundary.view'] });
    const el = h.routeNativeElement as HTMLElement;
    expect(el.querySelector('[data-testid="new-property"]')).toBeNull();
    expect(el.querySelector('app-my-land-properties')).toBeNull();
    expect(hrefs(h)).toEqual(['/plot-map']);
  });

  it('gives every organisation tile a one-line description', async () => {
    const h = await setup({ hub: 'organisation' });
    const notices = tiles(h).find((a) => a.getAttribute('href') === '/notices') as HTMLElement;
    expect(notices.querySelector('[data-testid="hub-tile-desc"]')?.textContent).toContain(
      'সর্বশেষ ঘোষণা',
    );
  });

  it('"সংগঠন" has notices, events, meeting decisions, accounts, plan, elections, welfare and the help tiles', async () => {
    const h = await setup({ hub: 'organisation' });
    expect(hrefs(h)).toEqual(
      expect.arrayContaining([
        '/notices',
        '/events',
        '/resolution-book',
        '/fund-transparency',
        '/roadmap',
        '/elections',
        '/welfare-fund',
        '/complaints',
        '/complaints/land-protection',
        '/service-standard',
        '/emergency-help',
        '/petitions',
        '/amendments',
      ]),
    );
  });

  it('keeps petitions and amendments under "আরও"', async () => {
    const h = await setup({ hub: 'organisation' });
    const more = h.routeNativeElement?.querySelector('[data-testid="group-more"]') as HTMLElement;
    expect(more.textContent).toContain('আরও');
    expect(more.querySelectorAll('[data-testid="hub-row"]').length).toBe(2);
  });

  it('groups complaints, land protection, service standard and help desk under "অভিযোগ / সাহায্য" only with nav_merged_entries', async () => {
    const on = await setup({ hub: 'organisation', mergedEntries: true });
    const group = on.routeNativeElement?.querySelector('[data-testid="group-help"]') as HTMLElement;
    expect(group.textContent).toContain('অভিযোগ / সাহায্য');
    expect(group.querySelectorAll('[data-testid="hub-tile"]').length).toBe(4);
  });

  it('shows the same help tiles as plain tiles (no heading) when nav_merged_entries is off', async () => {
    const off = await setup({ hub: 'organisation', mergedEntries: false });
    expect(off.routeNativeElement?.querySelector('[data-testid="group-help"]')).toBeNull();
    expect(hrefs(off)).toContain('/service-standard');
  });

  it('pins elections to the top and shows the election banner while voting is open', async () => {
    const h = await setup({
      hub: 'organisation',
      elections: {
        today: '2026-10-13',
        items: [
          {
            id: 1,
            title: 'কার্যনির্বাহী নির্বাচন ২০২৬',
            status: 'voting',
            votingEnd: '2026-10-20',
          },
        ],
      },
    });
    expect(hrefs(h)[0]).toBe('/elections');
    const banner = h.routeNativeElement?.querySelector(
      '[data-testid="election-banner"]',
    ) as HTMLElement;
    expect(banner.textContent).toContain('নির্বাচন চলছে');
    expect(banner.textContent).toContain('কার্যনির্বাহী নির্বাচন ২০২৬');
    expect(banner.textContent).toContain('ভোট গ্রহণের শেষ তারিখ');
    expect(banner.querySelector('a')?.getAttribute('href')).toBe('/elections');
  });

  it('uses the nomination deadline in the banner while nominations are open', async () => {
    const h = await setup({
      hub: 'organisation',
      elections: {
        today: '2026-10-13',
        items: [{ id: 1, title: 'x', status: 'nominations_open', nominationEnd: '2026-10-15' }],
      },
    });
    const banner = h.routeNativeElement?.querySelector(
      '[data-testid="election-banner"]',
    ) as HTMLElement;
    expect(banner.textContent).toContain('মনোনয়ন জমার শেষ তারিখ');
  });

  it('does not pin elections or show the banner when none is active', async () => {
    const quiet = await setup({
      hub: 'organisation',
      elections: { today: '2026-10-13', items: [{ id: 1, title: 'x', status: 'confirmed' }] },
    });
    expect(hrefs(quiet)[0]).not.toBe('/elections');
    expect(quiet.routeNativeElement?.querySelector('[data-testid="election-banner"]')).toBeNull();
  });

  it('never shows the election banner on "আমার জমি"', async () => {
    const h = await setup({
      hub: 'my-land',
      elections: { today: '2026-10-13', items: [{ id: 1, title: 'x', status: 'voting' }] },
    });
    expect(h.routeNativeElement?.querySelector('[data-testid="election-banner"]')).toBeNull();
  });

  it('survives an elections lookup error', async () => {
    const h = await setup({ hub: 'organisation', elections: 'error' });
    expect(tiles(h).length).toBeGreaterThan(5);
    expect(h.routeNativeElement?.querySelector('[data-testid="election-banner"]')).toBeNull();
  });
});
