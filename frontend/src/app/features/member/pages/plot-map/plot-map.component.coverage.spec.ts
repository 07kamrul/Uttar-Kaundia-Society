import { HttpErrorResponse } from '@angular/common/http';
import { provideTranslateService } from '@ngx-translate/core';
import { ChangeDetectorRef } from '@angular/core';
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
import {
  toBoundaryOwner,
  toPlotMapPage,
  type MyBoundary,
} from '../../../../core/models/plot-boundary.model';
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
const L = vi.hoisted(() => {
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
    latLngToContainerPoint: vi.fn((p: { x?: number }) => ({ x: p?.x ?? 0, y: p?.x ?? 0 })),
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
  const markerStub = () => ({
    addTo: vi.fn().mockReturnThis(),
    setLatLng: vi.fn(),
    remove: vi.fn(),
  });
  const stub = {
    marker: vi.fn(() => markerStub()),
    circleMarker: vi.fn(() => markerStub()),
    divIcon: vi.fn((o: unknown) => o),
    point: vi.fn((x: number, y: number) => ({ x, y })),
    DomEvent: { stopPropagation: vi.fn() },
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

const SQUARE_GEOMETRY = {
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

function featurePatch(overrides: Record<string, unknown> = {}) {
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

function httpError(status: number, code?: string): HttpErrorResponse {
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
function dagCollection(properties: Record<string, unknown>): LandFeatureCollection {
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

interface SetupOptions {
  /** Keep the component's real default view instead of starting on boundaries. */
  keepDefaultMode?: boolean;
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

function setup(options: SetupOptions = {}) {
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
  // Most tests exercise the member-boundaries view; start there unless asked.
  if (!options.keepDefaultMode) component.mapMode.set('boundaries');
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

// ---------------------------------------------------------------------------
// Coverage-focused tests (round 2). Harness above is copied from
// plot-map.component.spec.ts with extra Leaflet stubs (marker, divIcon, …).
// ---------------------------------------------------------------------------

type Handler = (event?: unknown) => void;
type MapStub = ReturnType<typeof L.map>;

interface Internals {
  map: MapStub;
  rsLayer: unknown;
  bdsLayer: unknown;
  openDagDialog(props: Record<string, unknown>): void;
}

function internals(component: PlotMapComponent): Internals {
  return component as unknown as Internals;
}

function mapHandler(map: MapStub, name: string): Handler {
  const call = (map.on.mock.calls as unknown[][]).find((c) => c[0] === name);
  return call![1] as Handler;
}

function rerender(fixture: ComponentFixture<PlotMapComponent>): void {
  fixture.componentRef.injector.get(ChangeDetectorRef).markForCheck();
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

function boundary(overrides: Partial<MyBoundary> = {}): MyBoundary {
  return {
    id: 11,
    propertyId: 3,
    hasPending: true,
    reviewStatus: 'pending',
    geometry: SQUARE_GEOMETRY,
    computedAreaSqm: 100,
    computedAreaShotangsho: 2,
    currentVersion: 1,
    reviewNote: null,
    liveReviewStatus: null,
    liveGeometry: null,
    rsDag: '830',
    csDag: null,
    landQuantity: '5',
    warnings: [],
    ...overrides,
  };
}

/** A child polygon of an official layer, as eachLayer yields it. */
function childPolygon(properties: Record<string, unknown>) {
  return {
    feature: { properties },
    setStyle: vi.fn(),
    getBounds: () => ({
      getCenter: () => ({ lat: 23.8, lng: 90.3 }),
      getSouthWest: () => ({ x: 0 }),
      getNorthEast: () => ({ x: 500 }),
    }),
  } as Record<string, unknown>;
}

function layerOf(children: Record<string, unknown>[]) {
  return { eachLayer: (cb: (c: unknown) => void) => children.forEach(cb) };
}

function viewBounds(intersects: boolean) {
  return { pad: () => ({ intersects: () => intersects }) };
}

describe('PlotMapComponent coverage: my boundaries and withdraw', () => {
  it('renders pending, rejected and approved boundaries with their timeline', () => {
    const { component, fixture, el } = setup();
    component.showDrawPanel.set(true);
    component.drawStep.set('pick');
    component.myBoundaries.set([
      boundary(),
      boundary({ id: 12, hasPending: false, reviewStatus: 'rejected', reviewNote: 'Overlaps' }),
      boundary({
        id: 13,
        hasPending: false,
        reviewStatus: 'approved',
        liveReviewStatus: 'approved',
        rsDag: null,
        csDag: null,
      }),
    ]);
    rerender(fixture);
    expect(el.querySelectorAll('.mine-item').length).toBe(3);
    expect(el.querySelector('.pending-hint')).not.toBeNull();
    expect(el.querySelector('.review-note')?.textContent).toContain('Overlaps');
    expect(el.querySelector('li.rejected')).not.toBeNull();
    expect(el.textContent).toContain('#3');
    (el.querySelector('.mine-actions .danger') as HTMLButtonElement).click();
    expect(component.withdrawTarget()?.id).toBe(11);
  });

  it('withdraws a pending boundary and reloads', () => {
    const { component, plotMapService } = setup();
    component.withdrawTarget.set(boundary());
    component.confirmWithdraw();
    expect(plotMapService.withdraw).toHaveBeenCalledWith(11);
    expect(component.withdrawTarget()).toBeNull();
    expect(plotMapService.listMine).toHaveBeenCalled();
  });

  it('clears the target when withdraw fails and ignores empty confirms', () => {
    const { component, plotMapService } = setup();
    component.confirmWithdraw();
    expect(plotMapService.withdraw).not.toHaveBeenCalled();
    plotMapService.withdraw.mockReturnValue(throwError(() => new Error('x')) as never);
    component.withdrawTarget.set(boundary());
    component.confirmWithdraw();
    expect(component.withdrawing()).toBe(false);
    expect(component.withdrawTarget()).toBeNull();
  });

  it('cancels withdraw only when not in flight', () => {
    const { component } = setup();
    component.withdrawTarget.set(boundary());
    component.withdrawing.set(true);
    component.cancelWithdraw();
    expect(component.withdrawTarget()).not.toBeNull();
    component.withdrawing.set(false);
    component.cancelWithdraw();
    expect(component.withdrawTarget()).toBeNull();
  });
});

describe('PlotMapComponent coverage: draw step panel', () => {
  it('shows snap badge, RS toggle, divergent match and save error', () => {
    const { component, fixture, el } = setup();
    component.showDrawPanel.set(true);
    component.drawStep.set('draw');
    component.isSnapped.set(true);
    component.rsOverlayOn.set(false);
    component.rsMatch.set({ rsPlotNo: '830', matchPct: 40, diverges: true } as never);
    component.saveErrorKey.set('member.plotMap.errors.save');
    rerender(fixture);
    expect(el.querySelector('.snap-badge')).not.toBeNull();
    expect(el.querySelector('.rs-match.diverges')?.textContent).toContain(
      'member.plotMap.draw.rsDiverges',
    );
    expect(el.querySelector('.error-box')?.textContent).toContain('member.plotMap.errors.save');
    const showRs = [...el.querySelectorAll<HTMLButtonElement>('.snap-row button')][0];
    showRs.click();
    expect(component.rsOverlayOn()).toBe(true);
  });

  it('shows a matching RS plot, then the no-match notice', () => {
    const { component, fixture, el } = setup();
    component.showDrawPanel.set(true);
    component.drawStep.set('draw');
    component.rsMatch.set({ rsPlotNo: '830', matchPct: 95, diverges: false } as never);
    rerender(fixture);
    expect(el.querySelector('.rs-match')?.textContent).toContain('member.plotMap.draw.rsMatch');
    component.rsMatch.set(null);
    component.drawnGeometry.set(SQUARE_GEOMETRY);
    rerender(fixture);
    expect(el.querySelector('.rs-match')?.textContent).toContain('member.plotMap.draw.rsNoMatch');
  });
});

describe('PlotMapComponent coverage: locate me', () => {
  function stubGeo(impl: ((ok: (p: unknown) => void, err: () => void) => void) | undefined) {
    Object.defineProperty(navigator, 'geolocation', {
      configurable: true,
      value: impl ? { getCurrentPosition: impl } : undefined,
    });
  }
  afterEach(() => stubGeo(undefined));

  it('flags an error without geolocation support', () => {
    stubGeo(undefined);
    const { component } = setup();
    component.locateMe();
    expect(component.myLocationError()).toBe(true);
  });

  it('centres on the member inside the society and reuses the marker', () => {
    const [minLng, minLat, maxLng, maxLat] = parseSocietyBbox(environment.societyBbox);
    const coords = { latitude: (minLat + maxLat) / 2, longitude: (minLng + maxLng) / 2 };
    stubGeo((ok) => ok({ coords }));
    const { component } = setup();
    const map = internals(component).map;
    L.marker.mockClear();
    map.setView.mockClear();
    component.locateMe();
    component.locateMe();
    expect(map.setView).toHaveBeenCalledTimes(2);
    expect(L.marker).toHaveBeenCalledTimes(1);
    expect(component.outsideSociety()).toBe(false);
  });

  it('shows the society when the member is far away', () => {
    stubGeo((ok) => ok({ coords: { latitude: 0, longitude: 0 } }));
    const { component } = setup();
    component.locateMe();
    expect(component.outsideSociety()).toBe(true);
    expect(internals(component).map.fitBounds).toHaveBeenCalled();
  });

  it('flags an error when the position is denied', () => {
    stubGeo((_ok, err) => err());
    const { component } = setup();
    component.locateMe();
    expect(component.myLocationError()).toBe(true);
  });
});

describe('PlotMapComponent coverage: map events', () => {
  it('debounces moveend and re-lays out popups', () => {
    vi.useFakeTimers();
    vi.stubGlobal('requestAnimationFrame', (cb: FrameRequestCallback) => {
      cb(0);
      return 0;
    });
    try {
      const { component } = setup();
      const map = internals(component).map;
      mapHandler(map, 'moveend')();
      mapHandler(map, 'moveend')();
      vi.advanceTimersByTime(400);
      const popup = { update: vi.fn() };
      mapHandler(map, 'popupopen')({ popup });
      vi.advanceTimersByTime(400);
      expect(popup.update).toHaveBeenCalledTimes(2);
      mapHandler(map, 'click')({ latlng: { lat: 1, lng: 2 } });
      mapHandler(map, 'move')();
      mapHandler(map, 'zoomend')();
    } finally {
      vi.useRealTimers();
    }
  });

  it('shows and clears the snap cue while drawing', () => {
    const { component } = setup();
    const map = internals(component).map;
    const handlers: Record<string, Handler> = {};
    const working = { on: vi.fn((name: string, h: Handler) => (handlers[name] = h)) };
    mapHandler(map, 'pm:drawstart')({ workingLayer: working });
    handlers['pm:snap']({});
    expect(component.isSnapped()).toBe(false);
    handlers['pm:snap']({ snapLatLng: { lat: 1, lng: 2 } });
    handlers['pm:snap']({ snapLatLng: { lat: 1, lng: 3 } });
    expect(component.isSnapped()).toBe(true);
    handlers['pm:unsnap']();
    expect(component.isSnapped()).toBe(false);
    mapHandler(map, 'pm:drawstart')({});
    mapHandler(map, 'pm:drawend')();
  });

  it('tracks freehand vertices and takes the created polygon', () => {
    const { component } = setup();
    const map = internals(component).map;
    component.freehand.set(true);
    mapHandler(map, 'pm:drawmove')();
    mapHandler(map, 'pm:vertexadded')();
    mapHandler(map, 'pm:change')();
    expect(component.freehandVertices()).toBe(1);
    const created = {
      on: vi.fn(),
      getLatLngs: vi.fn(() => []),
      pm: { enable: vi.fn(), disable: vi.fn(), setOptions: vi.fn() },
    };
    mapHandler(map, 'pm:create')({ layer: created });
    expect(component.freehand()).toBe(false);
    expect(created.on).toHaveBeenCalledWith('pm:edit', expect.any(Function));
  });
});

describe('PlotMapComponent coverage: RS layer', () => {
  function rsOptions() {
    const calls = L.geoJSON.mock.calls as unknown as [unknown, Record<string, unknown>][];
    const found = [...calls].reverse().find((c) => c[1] && 'onEachFeature' in c[1]);
    return found![1] as {
      style: (f?: unknown) => Record<string, unknown>;
      onEachFeature: (f: unknown, l: unknown) => void;
    };
  }

  it('styles a highlighted RS dag and builds its popup', () => {
    const { component } = setup();
    const options = rsOptions();
    expect(options.style({ properties: { rs_plot_no: '830' } })['className']).toBeUndefined();
    component.highlightDag.set('830');
    expect(options.style({ properties: { rs_plot_no: '830' } })['className']).toBe(
      'dag-search-hit',
    );
    expect(options.style(undefined)['className']).toBeUndefined();
    let popupFn: () => string = () => '';
    const clickHandlers: Handler[] = [];
    const layer = {
      bindPopup: vi.fn((fn: () => string) => {
        popupFn = fn;
        return { on: vi.fn((_n: string, h: Handler) => clickHandlers.push(h)) };
      }),
      getBounds: () => ({ getCenter: () => ({ lat: 23.8, lng: 90.3 }) }),
    };
    options.onEachFeature({ properties: { rs_plot_no: '830' }, geometry: SQUARE_GEOMETRY }, layer);
    options.onEachFeature({ properties: {}, geometry: SQUARE_GEOMETRY }, layer);
    const html = popupFn();
    expect(html).toContain('rajuk-popup');
    expect(html).toContain('google.com/maps');
    clickHandlers[0]({});
    expect(L.DomEvent.stopPropagation).toHaveBeenCalled();
  });

  it('adds RS and BDS labels when zoomed in and removes them when zoomed out', () => {
    const { component } = setup();
    const inner = internals(component);
    const map = inner.map;
    const rsChild = childPolygon({ rs_plot_no: 'RS-5' });
    const rsSmall = childPolygon({});
    const bdsChild = childPolygon({ dag: '12' });
    const bdsNoDag = childPolygon({});
    inner.rsLayer = layerOf([rsChild, rsSmall]);
    inner.bdsLayer = layerOf([bdsChild, bdsNoDag]);
    map.getBounds.mockReturnValue(viewBounds(true) as never);
    map.getZoom.mockReturnValue(17);
    mapHandler(map, 'zoomend')();
    expect(rsChild['__rsLabel']).toBeDefined();
    expect(bdsChild['__dagLabel']).toBeDefined();
    map.getZoom.mockReturnValue(19);
    mapHandler(map, 'zoomend')();
    map.getZoom.mockReturnValue(10);
    mapHandler(map, 'zoomend')();
    expect(rsChild['__rsLabel']).toBeUndefined();
    expect(bdsChild['__dagLabel']).toBeUndefined();
    expect(map.removeLayer).toHaveBeenCalledTimes(2);
  });

  it('removes RS labels and the layer when the overlay is switched off', () => {
    const { component } = setup();
    const inner = internals(component);
    const labelled = childPolygon({});
    labelled['__rsLabel'] = { remove: vi.fn() };
    inner.rsLayer = layerOf([labelled, childPolygon({})]);
    component.rsOverlayOn.set(true);
    component.toggleRsOverlay();
    expect(inner.rsLayer).toBeNull();
    expect(inner.map.removeLayer).toHaveBeenCalledTimes(2);
  });
});

describe('PlotMapComponent coverage: default view', () => {
  it('opens on the BDS dag map by default', () => {
    const { component } = setup({ keepDefaultMode: true });
    expect(component.mapMode()).toBe('bds');
  });
});

describe('PlotMapComponent coverage: BDS dag dialog', () => {
  it('opens, restyles and closes the dag dialog', () => {
    const { component } = setup();
    const inner = internals(component);
    const hit = childPolygon({ dag: '12' });
    const other = childPolygon({ dag: '13' });
    component.mapMode.set('bds');
    inner.bdsLayer = layerOf([hit, other]);
    inner.openDagDialog({});
    expect(component.dagDialog()).toBeNull();
    component.highlightDag.set('13');
    inner.openDagDialog({ dag: '১২', sheet: '1' });
    expect(component.dagDialog()?.dag).toBe('12');
    expect((hit['setStyle'] as ReturnType<typeof vi.fn>).mock.calls[0][0].color).toBe('#d32f2f');
    expect((other['setStyle'] as ReturnType<typeof vi.fn>).mock.calls[0][0].className).toBe(
      'dag-search-hit',
    );
    component.closeDagDialog();
    component.closeDagDialog();
    expect(component.dagDialog()).toBeNull();
  });
});

describe('PlotMapComponent coverage: helpers', () => {
  it('formats digits, labels, disclaimer and contact links', () => {
    const { component } = setup();
    expect(component.digits(null)).toBe('—');
    expect(component.digits('')).toBe('—');
    expect(component.digits(12)).toBe('12');
    expect(component.propertyLabel({ id: 4, dagNoRs: null, dagNoCs: null } as never)).toBe('#4');
    expect(component.propertyLabel({ id: 4, dagNoRs: '1', dagNoCs: '2' } as never)).toBe(
      'দাগ 1 / 2',
    );
    expect(component.boundaryLabel(boundary())).toBe('দাগ 830');
    expect(component.disclaimerText()).toBe('Disclaimer EN');
    component.disclaimer.set(null);
    expect(component.disclaimerText()).toBe('');
    const links = component.ownerContactLinks({ mobile: '01712345678' } as never);
    expect(links.tel).toContain('tel:');
  });

  it('starts editing an existing boundary', async () => {
    const { component } = setup();
    await component.startEditing(boundary());
    expect(component.editingBoundary()?.id).toBe(11);
    expect(component.drawStep()).toBe('draw');
    expect(component.showDrawPanel()).toBe(true);
  });

  it('does not start drawing without a selected property', async () => {
    const { component } = setup();
    await component.startDrawing();
    expect(component.drawStep()).not.toBe('draw');
  });
});
