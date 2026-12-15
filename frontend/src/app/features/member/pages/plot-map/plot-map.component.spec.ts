import { HttpErrorResponse } from '@angular/common/http';
import { provideTranslateService } from '@ngx-translate/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { of, Subject, throwError, type Observable } from 'rxjs';
import { afterEach, beforeEach, vi } from 'vitest';

// Layer preferences persist in localStorage; give every test a fresh in-memory
// store so one test's preference never leaks into the next.
beforeEach(() => {
  const data = new Map<string, string>();
  vi.stubGlobal('localStorage', {
    getItem: (key: string) => data.get(key) ?? null,
    setItem: (key: string, value: string) => void data.set(key, value),
    removeItem: (key: string) => void data.delete(key),
  });
});
afterEach(() => vi.unstubAllGlobals());
import { AuthService } from '../../../../core/services/auth.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { LanguageService } from '../../../../core/services/language.service';
import {
  LandDataService,
  type LandFeatureCollection,
} from '../../../../core/services/land-data.service';
import { MemberService } from '../../../../core/services/member.service';
import { PlotMapService } from '../../../../core/services/plot-map.service';
import { toBoundaryOwner, toPlotMapPage } from '../../../../core/models/plot-boundary.model';
import { parseSocietyBbox } from '../../../../core/services/geo.helper';
import { environment } from '../../../../../environments/environment';
import {
  PlotMapComponent,
  normalizeDagNo,
  ownerErrorKey,
  saveErrorKey,
} from './plot-map.component';

// The vitest jsdom builder does not expose Web Storage; the component's
// disclaimer dismissal and the AuthService session reads both need it.
function memoryStorage(): Storage {
  const backing = new Map<string, string>();
  return {
    get length(): number {
      return backing.size;
    },
    clear: () => backing.clear(),
    getItem: (key: string) => (backing.has(key) ? backing.get(key)! : null),
    key: (index: number) => Array.from(backing.keys())[index] ?? null,
    removeItem: (key: string) => void backing.delete(key),
    setItem: (key: string, value: string) => void backing.set(key, value),
  };
}
Object.defineProperty(globalThis, 'localStorage', {
  configurable: true,
  value: memoryStorage(),
});
Object.defineProperty(globalThis, 'sessionStorage', {
  configurable: true,
  value: memoryStorage(),
});

// jsdom has no ResizeObserver; initMap() attaches one so the map re-measures
// when the shell's layout settles. The real one fires an initial callback —
// the test double never fires, so no invalidation happens in tests.
class ResizeObserverStub {
  observe = vi.fn();
  unobserve = vi.fn();
  disconnect = vi.fn();
}
Object.defineProperty(globalThis, 'ResizeObserver', {
  configurable: true,
  value: ResizeObserverStub,
});

/**
 * Leaflet + Geoman are replaced with a shared stub so the component suite
 * stays hermetic: no tiles, no real map, no canvas. Only the surface the
 * component touches is stubbed.
 */
export const L = vi.hoisted(() => {
  const layerStub = () => ({
    addTo: vi.fn().mockReturnThis(),
    on: vi.fn().mockReturnThis(),
    remove: vi.fn(),
    setStyle: vi.fn(),
    eachLayer: vi.fn(),
    getBounds: vi.fn(() => ({ pad: vi.fn(() => ({})) })),
    getLatLngs: vi.fn(() => []),
    pm: { enable: vi.fn(), disable: vi.fn(), setOptions: vi.fn() },
  });
  // A fresh stub per L.map() call: tests assert on recorded calls (fitBounds,
  // moveend handlers…), and one shared instance would leak counts across tests.
  const makeMapStub = () => ({
    on: vi.fn(),
    off: vi.fn(),
    setView: vi.fn(),
    fitBounds: vi.fn(),
    invalidateSize: vi.fn(),
    removeLayer: vi.fn(),
    addLayer: vi.fn(),
    remove: vi.fn(),
    getZoom: vi.fn(() => 15),
    // Self-padded, self-containing bounds: a cached official layer always
    // covers the viewport, which the BDS/RAJUK cache tests rely on.
    getBounds: vi.fn(() => {
      const bounds = {
        toBBoxString: () => '90.30,23.70,90.50,23.80',
        pad: () => bounds,
        contains: () => true,
        intersects: () => false,
      };
      return bounds;
    }),
    createPane: vi.fn(() => ({ style: {} })),
    pm: { enableDraw: vi.fn(), disable: vi.fn(), setGlobalOptions: vi.fn(), Draw: {} },
  });
  const stub = {
    map: vi.fn(() => makeMapStub()),
    tileLayer: vi.fn(() => layerStub()),
    polygon: vi.fn(() => layerStub()),
    geoJSON: vi.fn((_data?: unknown, _options?: { renderer?: unknown }) => layerStub()),
    canvas: vi.fn(() => ({ kind: 'canvas-renderer' })),
    latLngBounds: vi.fn(() => ({
      pad: vi.fn(() => ({ getCenter: vi.fn(() => ({ lat: 23.809, lng: 90.323 })) })),
    })),
    control: {
      layers: vi.fn(() => ({ addTo: vi.fn() })),
      zoom: vi.fn(() => ({ addTo: vi.fn() })),
    },
  };
  return stub;
});

vi.mock('leaflet', () => L);
vi.mock('@geoman-io/leaflet-geoman-free', () => ({}));

export const SQUARE_GEOMETRY = {
  type: 'Polygon' as const,
  coordinates: [
    [
      [90.39, 23.77],
      [90.4, 23.77],
      [90.4, 23.78],
      [90.39, 23.78],
      [90.39, 23.77],
    ],
  ],
};

export function featurePatch(overrides: Record<string, unknown> = {}) {
  return {
    boundary_id: 7,
    property_id: 3,
    rs_dag: '830',
    cs_dag: '412',
    status: 'approved' as const,
    review_status: 'approved' as const,
    is_mine: false,
    is_disputed: false,
    geometry: SQUARE_GEOMETRY,
    ...overrides,
  };
}

export function httpError(status: number, code?: string): HttpErrorResponse {
  return new HttpErrorResponse({
    status,
    error: code ? { detail: { code, message: 'raw' } } : 'x',
  });
}

const EMPTY_COLLECTION: LandFeatureCollection = {
  type: 'FeatureCollection',
  count: 0,
  features: [],
};

/** A single-dag collection; properties shape depends on the map view. */
export function dagCollection(properties: Record<string, unknown>): LandFeatureCollection {
  return {
    type: 'FeatureCollection',
    count: 1,
    features: [
      {
        type: 'Feature',
        properties,
        geometry: {
          type: 'Polygon',
          coordinates: [
            [
              [90.32, 23.8],
              [90.33, 23.8],
              [90.33, 23.81],
              [90.32, 23.81],
              [90.32, 23.8],
            ],
          ],
        },
      },
    ],
  };
}

export interface SetupOptions {
  owner$?: Observable<unknown>;
  listFeatures$?: Observable<unknown>;
  permissions?: string[];
}

const OWNER_OK = {
  boundary_id: 7,
  owner_name: 'Rahim',
  mobile: '01712345678',
  contact_hidden: false,
  rs_dag: '830',
  cs_dag: '412',
  land_quantity: '5',
  computed_area_sqm: 1234,
  computed_area_shotangsho: 30,
  status: 'approved' as const,
  review_status: 'approved' as const,
  is_disputed: false,
};

export function setup(options: SetupOptions = {}) {
  const listFeatures = vi.fn(
    () =>
      options.listFeatures$ ??
      of(
        toPlotMapPage({
          disclaimer_en: 'Disclaimer EN',
          disclaimer_bn: 'ডিসক্লেইমার',
          count: 1,
          features: [featurePatch()],
        }),
      ),
  );
  // Subject-backed so the skeleton state is observable before the response.
  const ownerSubject = new Subject<ReturnType<typeof toBoundaryOwner>>();
  const getOwner = vi.fn(() => options.owner$ ?? ownerSubject);
  const plotMapService = {
    listFeatures,
    getOwner,
    listMine: vi.fn(() => of([])),
    create: vi.fn(() => of({})),
    update: vi.fn(() => of({})),
    withdraw: vi.fn(() => of({})),
    report: vi.fn(() => of({ received: true, dispute_id: null })),
  };
  const memberService = {
    getProfile: vi.fn(() =>
      of({
        properties: [
          { id: 3, dagNoRs: '830', dagNoCs: '412', landQuantity: '5' },
          { id: 9, dagNoRs: '999', dagNoCs: null, landQuantity: null },
        ],
      }),
    ),
  };
  const landDataService = {
    // Official map views fetch per-bbox on load; searches hit the lookup
    // endpoints. Spied after the testing module is configured below.
    dagsInBbox: vi.fn(() => of(EMPTY_COLLECTION)),
    masterplanInBbox: vi.fn(() => of(EMPTY_COLLECTION)),
    lookupDag: vi.fn(() => of(EMPTY_COLLECTION)),
    lookupRsPlot: vi.fn(() => of(EMPTY_COLLECTION)),
  };
  const permissions = options.permissions ?? ['boundary.view', 'boundary.draw_own'];

  TestBed.configureTestingModule({
    imports: [PlotMapComponent],
    providers: [
      provideTranslateService(),
      { provide: PlotMapService, useValue: plotMapService },
      { provide: MemberService, useValue: memberService },
      { provide: LandDataService, useValue: landDataService },
      { provide: LanguageService, useValue: { lang: vi.fn(() => 'en'), setLang: vi.fn() } },
      { provide: FeatureFlagService, useValue: { isEnabled: () => false } },
      {
        provide: AuthService,
        useValue: { hasPermission: (key: string) => permissions.includes(key) },
      },
    ],
  });
  const fixture = TestBed.createComponent(PlotMapComponent);
  const component = fixture.componentInstance;
  // These tests exercise switching from the member-boundaries view.
  component.mapMode.set('boundaries');
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  // The hoisted Leaflet map stub is shared by every component instance, so
  // its call records would otherwise leak between tests.
  const mapStub = (component as unknown as { map: { fitBounds: ReturnType<typeof vi.fn> } | null })
    .map;
  mapStub?.fitBounds.mockClear();
  return {
    fixture,
    component,
    el,
    plotMapService,
    ownerSubject,
    OWNER_OK,
    dagsInBbox: landDataService.dagsInBbox,
    masterplanInBbox: landDataService.masterplanInBbox,
    lookupDag: landDataService.lookupDag,
    lookupRsPlot: landDataService.lookupRsPlot,
  };
}

describe('PlotMapComponent', () => {
  it('shows the standing disclaimer banner after features load', () => {
    const { el } = setup();
    const banner = el.querySelector('.disclaimer-banner')!;
    expect(banner).not.toBeNull();
    expect(banner.textContent).toContain('Disclaimer EN');
  });

  it('keeps the banner visible when dismissed within the session flag check', () => {
    const { component } = setup();
    component.dismissDisclaimer();
    expect(component.disclaimerDismissed()).toBe(true);
    try {
      expect(sessionStorage.getItem('krmf_boundary_disclaimer_dismissed')).toBe('1');
    } finally {
      sessionStorage.removeItem('krmf_boundary_disclaimer_dismissed');
    }
  });

  it('has a back button in the top bar that returns to the "আমার জমি" hub', () => {
    const { el } = setup();
    const navigate = vi.spyOn(TestBed.inject(Router), 'navigateByUrl').mockResolvedValue(true);
    const back = el.querySelector('.toolbar-row [data-testid="map-back"]') as HTMLButtonElement;
    expect(back.getAttribute('aria-label')).toBeTruthy();
    back.click();
    expect(navigate).toHaveBeenCalledWith('/my-land');
  });

  it('places the legend chips in the top bar, under the search row', () => {
    const { el } = setup();
    expect(el.querySelector('.map-topbar app-map-legend-card.legend')).not.toBeNull();
  });

  it('renders the legend chips for every status colour', () => {
    const { el } = setup();
    const chips = el.querySelectorAll('.legend-chip');
    // five statuses + the RS dag reference layer entry (overlay is on by default)
    expect(chips.length).toBe(6);
  });

  it('fetches the owner on polygon click: skeleton first, then details', () => {
    const { fixture, component, el, ownerSubject, OWNER_OK } = setup();
    component.onFeatureClick({ boundaryId: 7 } as never);
    fixture.detectChanges();
    expect(component.selected()?.loading).toBe(true);
    expect(el.querySelector('.details-sheet .owner-skeleton')).not.toBeNull();
    ownerSubject.next(toBoundaryOwner(OWNER_OK));
    fixture.detectChanges();
    const sheet = el.querySelector('.details-sheet')!;
    expect(sheet.querySelector('.owner-name')?.textContent).toContain('Rahim');
    const call = sheet.querySelector('a.call-link')!;
    expect(call.getAttribute('href')).toBe('tel:+8801712345678');
    expect(sheet.querySelector('a.whatsapp-link')).not.toBeNull();
  });

  it('shows the hidden-contact chip instead of buttons when opted out', () => {
    const { fixture, component, el } = setup({
      owner$: of({
        boundary_id: 7,
        owner_name: 'Hidden',
        mobile: null,
        contact_hidden: true,
        rs_dag: '830',
        cs_dag: null,
        land_quantity: null,
        computed_area_sqm: 0,
        computed_area_shotangsho: 0,
        status: 'approved',
        review_status: 'approved',
        is_disputed: false,
      }),
    });
    component.onFeatureClick({ boundaryId: 7 } as never);
    fixture.detectChanges();
    const sheet = el.querySelector('.details-sheet')!;
    expect(sheet.querySelector('.contact-hidden')!.textContent).toContain(
      'member.plotMap.details.contactHidden',
    );
    expect(sheet.querySelector('a.call-link')).toBeNull();
  });

  it('maps owner-fetch errors to their keys, never the server text', () => {
    const { fixture, component, el } = setup({ owner$: throwError(() => httpError(500)) });
    component.onFeatureClick({ boundaryId: 7 } as never);
    fixture.detectChanges();
    const box = el.querySelector('.details-sheet .error-box')!;
    expect(box.textContent).toContain('member.plotMap.owner.loadError');
    expect(box.textContent).not.toContain('raw');
  });

  it('shows the draw button with boundary.draw_own', () => {
    const { el } = setup();
    expect(el.querySelector('.draw-btn')).not.toBeNull();
  });

  it('hides the draw button without boundary.draw_own', () => {
    const { el } = setup({ permissions: ['boundary.view'] });
    expect(el.querySelector('.draw-btn')).toBeNull();
  });

  it('opens the report modal, requires a note, and posts the report', () => {
    const { fixture, component, el, plotMapService } = setup({
      owner$: of(toBoundaryOwner(OWNER_OK)),
    });
    component.onFeatureClick({ boundaryId: 7 } as never);
    fixture.detectChanges();
    component.openReport();
    fixture.detectChanges();
    expect((el.querySelector('[data-testid="report-send"]') as HTMLButtonElement).disabled).toBe(
      true,
    );
    component.reportNote.set('Fence is wrong');
    fixture.detectChanges();
    const send = el.querySelector<HTMLButtonElement>('[data-testid="report-send"]')!;
    expect(send.disabled).toBe(false);
    send.click();
    expect(plotMapService.report).toHaveBeenCalledWith(7, 'Fence is wrong');
  });
});

describe('plot-map dag search (BDS / RAJUK views)', () => {
  /** The Leaflet map is private; tests only need its call records. */
  function mapStubOf(component: PlotMapComponent): { fitBounds: ReturnType<typeof vi.fn> } {
    return (component as unknown as { map: { fitBounds: ReturnType<typeof vi.fn> } }).map!;
  }

  it('shows the member-boundary search only in boundaries view', () => {
    const { el } = setup();
    expect(el.querySelector('.dag-search')?.tagName).toBe('DIV');
  });

  it('shows the BDS dag search with its own placeholder in the BDS view', () => {
    const { fixture, component, el } = setup();
    component.selectMapMode('bds');
    fixture.detectChanges();
    const form = el.querySelector('form.dag-search')!;
    expect(form).not.toBeNull();
    expect(form.querySelector('input')!.getAttribute('placeholder')).toBe(
      'member.plotMap.views.bdsSearchPlaceholder',
    );
  });

  it('wires the boundaries-view search box to the RS dag layer on Enter', () => {
    const { fixture, component, el, lookupRsPlot } = setup();
    const input = el.querySelector<HTMLInputElement>('.dag-search input')!;
    input.value = '4611';
    input.dispatchEvent(new Event('input'));
    input.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter' }));
    fixture.detectChanges();
    expect(component.search()).toBe('4611');
    expect(lookupRsPlot).toHaveBeenCalledWith('4611');
  });

  it('looks the dag up on the BDS endpoint, converting Bangla digits', () => {
    const { component, lookupDag } = setup();
    component.mapMode.set('bds');
    component.dagQuery.set('৪৬১১');
    component.searchDag();
    expect(lookupDag).toHaveBeenCalledWith('bds', '4611');
  });

  it('looks the plot up on the masterplan endpoint in the default view', () => {
    const { component, lookupRsPlot, lookupDag } = setup();
    component.search.set('RS-105');
    component.searchDag();
    expect(lookupRsPlot).toHaveBeenCalledWith('RS-105');
    expect(lookupDag).not.toHaveBeenCalled();
  });

  it('flies to and highlights the matched dag', () => {
    const { fixture, component, el, lookupDag } = setup();
    lookupDag.mockReturnValue(of(dagCollection({ dag: '4611' })));
    component.mapMode.set('bds');
    component.dagQuery.set('4611');
    component.searchDag();
    fixture.detectChanges();
    expect(component.highlightDag()).toBe('4611');
    expect(mapStubOf(component).fitBounds).toHaveBeenCalled();
    expect(component.dagNotFound()).toBe(false);
    expect(el.querySelector('.dag-search-clear')).not.toBeNull();
  });

  it('normalizes the RS- prefix when highlighting an RS dag hit', () => {
    const { component, lookupRsPlot } = setup();
    lookupRsPlot.mockReturnValue(of(dagCollection({ rs_plot_no: 'RS-105', plot_no: 105 })));
    component.search.set('105');
    component.searchDag();
    expect(component.highlightDag()).toBe('105');
  });

  it('turns the RS overlay back on when a search hit would otherwise be invisible', () => {
    localStorage.setItem(
      'krmf_plot_map_layers',
      JSON.stringify({ rsOverlay: false, snapToRs: true }),
    );
    const { component, lookupRsPlot } = setup();
    lookupRsPlot.mockReturnValue(of(dagCollection({ rs_plot_no: 'RS-105', plot_no: 105 })));
    expect(component.rsOverlayOn()).toBe(false);
    component.search.set('105');
    component.searchDag();
    expect(component.rsOverlayOn()).toBe(true);
  });

  it('reports not-found and never flies when the dag does not exist', () => {
    const { fixture, component, el, lookupDag } = setup();
    component.mapMode.set('bds');
    component.dagQuery.set('999999');
    component.searchDag();
    fixture.detectChanges();
    expect(component.dagNotFound()).toBe(true);
    expect(component.highlightDag()).toBeNull();
    expect(mapStubOf(component).fitBounds).not.toHaveBeenCalled();
    expect(el.querySelector('.locate-error')?.textContent).toContain(
      'member.plotMap.views.dagNotFound',
    );
  });

  it('clears query, highlight and message via the clear button', () => {
    const { fixture, component, el, lookupDag } = setup();
    lookupDag.mockReturnValue(of(dagCollection({ dag: '4611' })));
    component.mapMode.set('bds');
    component.dagQuery.set('4611');
    component.searchDag();
    fixture.detectChanges();
    (el.querySelector('.dag-search-clear') as HTMLButtonElement).click();
    fixture.detectChanges();
    expect(component.dagQuery()).toBe('');
    expect(component.highlightDag()).toBeNull();
    expect(el.querySelector('.dag-search-clear')).toBeNull();
  });

  it('clears the dag search when switching map views', () => {
    const { component, lookupDag } = setup();
    lookupDag.mockReturnValue(of(dagCollection({ dag: '4611' })));
    component.mapMode.set('bds');
    component.dagQuery.set('4611');
    component.searchDag();
    component.selectMapMode('boundaries');
    expect(component.dagQuery()).toBe('');
    expect(component.highlightDag()).toBeNull();
    expect(component.dagNotFound()).toBe(false);
  });

  it('normalizes dag numbers to comparable ASCII digits without the RS prefix', () => {
    expect(normalizeDagNo('4611')).toBe('4611');
    expect(normalizeDagNo(' RS-4611 ')).toBe('4611');
    expect(normalizeDagNo('৪৬১১')).toBe('4611');
    expect(normalizeDagNo('১৩')).toBe('13');
  });

  it('warns instead of silently dropping plots when the server truncates', () => {
    const { fixture, component, el, dagsInBbox } = setup();
    dagsInBbox.mockReturnValue(of({ ...EMPTY_COLLECTION, count: 0, truncated: true }));
    component.selectMapMode('bds');
    fixture.detectChanges();
    expect(component.externalTruncated()).toBe(true);
    expect(el.querySelector('.external-status.warn')?.textContent).toContain(
      'member.plotMap.views.partialData',
    );
  });

  it('serves later BDS visits from cache instead of refetching the same area', () => {
    const { component, dagsInBbox } = setup();
    dagsInBbox.mockClear(); // ignore the on-load prefetch
    component.selectMapMode('bds');
    expect(dagsInBbox).toHaveBeenCalledTimes(1);
    component.selectMapMode('boundaries');
    component.selectMapMode('bds');
    expect(dagsInBbox).toHaveBeenCalledTimes(1);
  });

  it('loads the whole society area once, so panning and zooming never refetch', () => {
    const { component, dagsInBbox, masterplanInBbox } = setup();
    component.selectMapMode('bds');
    const society = parseSocietyBbox(environment.societyBbox).join(',');
    expect(dagsInBbox).toHaveBeenCalledWith(society);
    expect(masterplanInBbox).toHaveBeenCalledWith(society);
  });

  it('does not stack a second download while the first is still in flight', () => {
    const { component, dagsInBbox } = setup();
    dagsInBbox.mockClear(); // ignore the on-load prefetch
    dagsInBbox.mockReturnValue(new Subject<LandFeatureCollection>());
    component.selectMapMode('bds');
    // a moveend while the layer is still downloading
    (component as unknown as { loadBdsMouza(): void }).loadBdsMouza();
    expect(dagsInBbox).toHaveBeenCalledTimes(1);
    expect(component.externalLoading()).toBe(true);
  });

  it('draws the official layers on a canvas renderer instead of one SVG node per polygon', () => {
    const { component } = setup();
    L.geoJSON.mockClear();
    component.selectMapMode('bds');
    const renderers = L.geoJSON.mock.calls.map((call) => call[1]?.renderer);
    expect(renderers.length).toBeGreaterThan(0);
    expect(
      renderers.every(
        (renderer) => renderer && (renderer as { kind?: string }).kind === 'canvas-renderer',
      ),
    ).toBe(true);
  });
});

describe('plot-map RS dag overlay and snapping', () => {
  it('shows the RS dag layer by default and loads its parcels', () => {
    const { component, masterplanInBbox } = setup();
    expect(component.rsOverlayOn()).toBe(true);
    expect(masterplanInBbox).toHaveBeenCalled();
  });

  it('persists the overlay toggle for the next visit', () => {
    const { component } = setup();
    component.toggleRsOverlay();
    expect(component.rsOverlayOn()).toBe(false);
    expect(JSON.parse(localStorage.getItem('krmf_plot_map_layers')!)).toEqual({
      rsOverlay: false,
      snapToRs: true,
    });
  });

  it('only prefetches RS parcels into the cache on load when the overlay is off', () => {
    localStorage.setItem(
      'krmf_plot_map_layers',
      JSON.stringify({ rsOverlay: false, snapToRs: true }),
    );
    const { component, masterplanInBbox } = setup();
    expect(masterplanInBbox).toHaveBeenCalledTimes(1);
    expect(component.rsLoading()).toBe(false);
  });

  it('prefetches both official layers as soon as the map is ready', () => {
    const { dagsInBbox, masterplanInBbox } = setup();
    const society = parseSocietyBbox(environment.societyBbox).join(',');
    expect(dagsInBbox).toHaveBeenCalledWith(society);
    expect(masterplanInBbox).toHaveBeenCalledWith(society);
  });

  it('defaults snapping on and can switch it off', () => {
    const { component } = setup();
    expect(component.snapEnabled()).toBe(true);
    component.toggleSnap();
    expect(component.snapEnabled()).toBe(false);
  });

  it('offers an RS dag toggle in the layer switcher and a collapsible mobile panel', () => {
    const { fixture, component, el } = setup();
    expect(el.querySelector('.rs-toggle')?.getAttribute('aria-pressed')).toBe('true');
    expect(el.querySelector('.map-layers')?.classList.contains('open')).toBe(false);
    component.toggleLayersPanel();
    fixture.detectChanges();
    expect(el.querySelector('.map-layers')?.classList.contains('open')).toBe(true);
  });
});

describe('plot-map error key mapping', () => {
  it('maps owner rate-limit and not-approved codes', () => {
    expect(ownerErrorKey(httpError(429, 'BOUNDARY_OWNER_RATE_LIMITED'))).toBe(
      'member.plotMap.owner.rateLimited',
    );
    expect(ownerErrorKey(httpError(403, 'BOUNDARY_NOT_APPROVED'))).toBe(
      'member.plotMap.owner.notApproved',
    );
    expect(ownerErrorKey(httpError(500))).toBe('member.plotMap.owner.loadError');
  });

  it('maps every documented save error code to its own key', () => {
    for (const code of [
      'INVALID_GEOMETRY',
      'SELF_INTERSECTING',
      'OUTSIDE_SOCIETY_AREA',
      'ZERO_AREA',
      'TOO_MANY_VERTICES',
      'NOT_YOUR_PROPERTY',
      'BOUNDARY_EXISTS',
    ]) {
      expect(saveErrorKey(httpError(400, code))).toBe(`member.plotMap.draw.errors.${code}`);
    }
    expect(saveErrorKey(httpError(500))).toBe('member.plotMap.draw.errors.generic');
  });
});
