import { HttpErrorResponse } from '@angular/common/http';
import { ChangeDetectorRef } from '@angular/core';
import { TestBed, type ComponentFixture } from '@angular/core/testing';
import { provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { LanguageService } from '../../../../core/services/language.service';
import { PlotMapService } from '../../../../core/services/plot-map.service';
import {
  toAdminBoundary,
  toBoundaryDispute,
  type AdminBoundary,
  type BoundaryVersion,
} from '../../../../core/models/plot-boundary.model';
import { PlotBoundariesComponent } from './plot-boundaries.component';

// Leaflet stub rich enough for the preview map and the geoman draw map.
const L = vi.hoisted(() => {
  type Handler = (event: unknown) => void;
  const handlers: Record<string, Handler> = {};
  const layer = () => ({
    addTo: vi.fn().mockReturnThis(),
    remove: vi.fn(),
    on: vi.fn((name: string, fn: Handler) => {
      handlers[name] = fn;
    }),
    bringToBack: vi.fn(),
    pm: { enable: vi.fn() },
    getLatLngs: vi.fn(() => [
      [
        { lat: 23.77, lng: 90.39 },
        { lat: 23.77, lng: 90.4 },
        { lat: 23.78, lng: 90.4 },
      ],
    ]),
    getBounds: vi.fn(() => ({
      pad: vi.fn(() => ({ pad: vi.fn(() => ({ toBBoxString: () => '1,2,3,4' })) })),
    })),
  });
  const mapObj = () => ({
    remove: vi.fn(),
    fitBounds: vi.fn(),
    setView: vi.fn(),
    invalidateSize: vi.fn(),
    on: vi.fn((name: string, fn: Handler) => {
      handlers[name] = fn;
    }),
    once: vi.fn((name: string, fn: Handler) => {
      handlers[name] = fn;
    }),
    pm: { enableDraw: vi.fn(), disable: vi.fn() },
  });
  return {
    handlers,
    layer,
    map: vi.fn(mapObj),
    tileLayer: vi.fn(layer),
    geoJSON: vi.fn(layer),
    polygon: vi.fn(layer),
  };
});

vi.mock('leaflet', () => ({
  map: L.map,
  tileLayer: L.tileLayer,
  geoJSON: L.geoJSON,
  polygon: L.polygon,
}));
vi.mock('@geoman-io/leaflet-geoman-free', () => ({}));

const GEOMETRY = {
  type: 'Polygon' as const,
  coordinates: [
    [
      [90.39, 23.77],
      [90.4, 23.77],
      [90.4, 23.78],
      [90.39, 23.77],
    ],
  ],
};

const API = {
  id: 11,
  property_id: 3,
  status: 'pending' as const,
  geometry: GEOMETRY,
  computed_area_sqm: 1234,
  computed_area_shotangsho: 30,
  current_version: 2,
  live_version_id: 21,
  pending_version_id: 22,
  live_review_status: 'approved' as const,
  pending_review_status: 'pending' as const,
  is_disputed: true,
  review_note: null,
  is_deleted: false,
  deleted_reason: null,
  deleted_at: null,
  rs_dag: '830',
  cs_dag: '412',
  land_quantity: '5',
  khatian_no: '102',
  member_name: 'Karim',
  member_mobile: '01712345678',
};

const PENDING = toAdminBoundary(API);
const REJECTED = toAdminBoundary({ ...API, id: 12, status: 'rejected' as never, review_note: 'bad', pending_version_id: null, pending_review_status: null as never, is_disputed: false });
const DELETED = toAdminBoundary({ ...API, id: 13, status: 'deleted' as never, is_deleted: true, deleted_reason: 'dup', pending_version_id: null });
const NO_SHAPE = { ...toAdminBoundary({ ...API, id: 14 }), geometry: null } as unknown as AdminBoundary;

const DISPUTE = toBoundaryDispute({
  id: 4,
  boundary_id: 11,
  other_boundary_id: 12,
  overlap_area_sqm: 55.5,
  note: 'x',
  status: 'open' as const,
  resolution_note: null,
});

const VERSIONS: BoundaryVersion[] = [
  { id: 1, version: 1, geometry: GEOMETRY, computedAreaSqm: 1, reviewStatus: 'approved', changeType: 'create', submittedByRole: 'admin', changedByMemberId: null, changedByAdminId: 2, reviewedAt: null, reviewNote: null, note: 'n', createdAt: '2026-01-01T00:00:00Z' },
  { id: 2, version: 2, geometry: GEOMETRY, computedAreaSqm: 1, reviewStatus: 'pending', changeType: 'edit', submittedByRole: 'member', changedByMemberId: 5, changedByAdminId: null, reviewedAt: null, reviewNote: null, note: null, createdAt: '2026-01-02T00:00:00Z' },
] as BoundaryVersion[];

function http(status: number, error: unknown = 'x') {
  return new HttpErrorResponse({ status, error });
}

function setup(opts: { consoleOn?: boolean; rows?: AdminBoundary[] } = {}) {
  const svc = {
    adminList: vi.fn(() => of(opts.rows ?? [PENDING, REJECTED, DELETED, NO_SHAPE])),
    adminPendingCount: vi.fn(() => of(3)),
    listDisputes: vi.fn(() => of([DISPUTE])),
    resolveDispute: vi.fn(() => of({})),
    adminApprove: vi.fn(() => of(PENDING)),
    adminReject: vi.fn(() => of(REJECTED)),
    adminDelete: vi.fn(() => of(DELETED)),
    adminCreate: vi.fn(() => of(PENDING)),
    adminEdit: vi.fn(() => of(PENDING)),
    adminVersions: vi.fn(() => of(VERSIONS)),
    evidence: vi.fn(() => of({ type: 'FeatureCollection' })),
    adminRsDagLayer: vi.fn(() => of({ type: 'FeatureCollection', features: [] })),
  };
  TestBed.configureTestingModule({
    imports: [PlotBoundariesComponent],
    providers: [
      provideTranslateService(),
      { provide: PlotMapService, useValue: svc },
      { provide: LanguageService, useValue: { lang: vi.fn(() => 'en'), setLang: vi.fn() } },
      { provide: FeatureFlagService, useValue: { isEnabled: () => opts.consoleOn ?? false } },
    ],
  });
  const fixture = TestBed.createComponent(PlotBoundariesComponent);
  document.body.appendChild(fixture.nativeElement);
  fixture.detectChanges();
  return { fixture, cmp: fixture.componentInstance, el: fixture.nativeElement as HTMLElement, svc };
}

function rerender(fixture: ComponentFixture<PlotBoundariesComponent>) {
  fixture.debugElement.injector.get(ChangeDetectorRef).markForCheck();
  fixture.detectChanges();
}

function type(el: Element | null, value: string) {
  const input = el as HTMLInputElement;
  input.value = value;
  input.dispatchEvent(new Event('input'));
}

describe('PlotBoundariesComponent (coverage)', () => {
  beforeEach(() => {
    vi.useFakeTimers();
    vi.stubGlobal(
      'ResizeObserver',
      class {
        observe = vi.fn();
        disconnect = vi.fn();
      },
    );
    vi.stubGlobal('matchMedia', vi.fn(() => ({ matches: true })));
    Element.prototype.scrollIntoView = vi.fn();
  });
  afterEach(() => {
    vi.useRealTimers();
    vi.unstubAllGlobals();
    document.body.innerHTML = '';
  });

  it('renders the queue with the pending badge, list and placeholder', () => {
    const { el } = setup();
    expect(el.querySelector('.pb-header-badge')).not.toBeNull();
    expect(el.querySelectorAll('.pb-list li').length).toBe(4);
    expect(el.querySelector('.pb-detail-placeholder')).not.toBeNull();
  });

  it('shows the empty state, the loader and the load error with retry', () => {
    const { el, cmp, fixture, svc } = setup({ rows: [] });
    expect(el.querySelector('.pb-empty-state')).not.toBeNull();
    cmp.loading.set(true);
    rerender(fixture);
    expect(el.querySelector('app-section-loader')).not.toBeNull();
    svc.adminList.mockReturnValueOnce(throwError(() => new Error('x')));
    cmp.load();
    rerender(fixture);
    expect(el.textContent).toContain('admin.plotBoundaries.errors.loadFailed');
    const retry = Array.from(el.querySelectorAll('button')).find((b) =>
      b.textContent?.includes('common.retry'),
    )!;
    retry.click();
    expect(svc.adminList).toHaveBeenCalledTimes(3);
  });

  it('filters by status, include-deleted switch and debounced search', () => {
    const { el, cmp, fixture, svc } = setup();
    const tabs = el.querySelectorAll<HTMLButtonElement>('.pb-filter-tabs button, [role="tab"]');
    expect(tabs.length).toBeGreaterThan(0);
    cmp.applyStatusFilter('approved');
    expect(svc.adminList).toHaveBeenLastCalledWith('approved', undefined, false);
    const sw = el.querySelector<HTMLInputElement>('.pb-switch input')!;
    sw.checked = true;
    sw.dispatchEvent(new Event('change'));
    expect(svc.adminList).toHaveBeenLastCalledWith('approved', undefined, true);
    type(el.querySelector('.pb-search-input'), ' 830 ');
    type(el.querySelector('.pb-search-input'), ' 831 ');
    vi.advanceTimersByTime(400);
    expect(svc.adminList).toHaveBeenLastCalledWith('approved', '831', true);
    rerender(fixture);
  });

  it('drops a selection that no longer appears in the reloaded list', () => {
    const { cmp, svc } = setup();
    cmp.select(PENDING);
    svc.adminList.mockReturnValueOnce(of([REJECTED]));
    cmp.load(true);
    expect(cmp.selected()).toBeNull();
  });

  it('selects a boundary, renders the preview map and the RS dag layer', async () => {
    const { el, cmp, fixture, svc } = setup();
    el.querySelector<HTMLButtonElement>('.pb-item-main')!.click();
    rerender(fixture);
    vi.advanceTimersByTime(0);
    await Promise.resolve();
    expect(L.map).toHaveBeenCalled();
    expect(svc.adminRsDagLayer).toHaveBeenCalledWith('1,2,3,4');
    expect(el.textContent).toContain('#11');
    // re-select: replaces the previous map; the RS layer error branch is silent
    svc.adminRsDagLayer.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    cmp.select(PENDING);
    vi.advanceTimersByTime(0);
    expect(L.map).toHaveBeenCalledTimes(2);
    el.querySelector<HTMLButtonElement>('.pb-back')!.click();
    expect(cmp.selected()).toBeNull();
  });

  it('polls for the preview container, skips stale selections and shapeless boundaries', () => {
    const { cmp, fixture } = setup();
    cmp.select(PENDING);
    cmp.select(REJECTED); // supersedes the first
    vi.advanceTimersByTime(0);
    rerender(fixture);
    vi.advanceTimersByTime(60);
    const calls = L.map.mock.calls.length;
    cmp.select(NO_SHAPE);
    rerender(fixture);
    vi.advanceTimersByTime(0);
    expect(L.map.mock.calls.length).toBe(calls);
    // detached container: polling gives up after 20 attempts
    cmp.selected.set(null);
    cmp.select({ ...PENDING, id: 99 });
    vi.advanceTimersByTime(2000);
  });

  it('renders callouts for pending/disputed, rejected and deleted selections', () => {
    const { el, cmp, fixture } = setup();
    cmp.select(PENDING);
    cmp.actionErrorKey.set('admin.plotBoundaries.errors.generic');
    rerender(fixture);
    expect(el.querySelectorAll('.pb-callout.danger').length).toBeGreaterThan(0);
    expect(el.querySelector('.pb-callout.warning')).not.toBeNull();
    cmp.select(REJECTED);
    rerender(fixture);
    expect(el.textContent).toContain('bad');
    cmp.select(DELETED);
    rerender(fixture);
    expect(el.textContent).toContain('dup');
    cmp.select(NO_SHAPE);
    rerender(fixture);
    expect(el.querySelector('.preview-map-empty')).not.toBeNull();
  });

  it('approves through the modal, guards double submits and shows errors', () => {
    const { el, cmp, fixture, svc } = setup();
    cmp.select(PENDING);
    rerender(fixture);
    cmp.openApprove();
    rerender(fixture);
    expect(cmp.approveOpen()).toBe(true);
    type(el.querySelector('.modal-backdrop textarea'), ' ok ');
    cmp.confirmApprove();
    expect(svc.adminApprove).toHaveBeenCalledWith(22, 'ok');
    rerender(fixture);
    expect(el.querySelector('.pb-callout.success')).not.toBeNull();
    cmp.openApprove();
    svc.adminApprove.mockReturnValueOnce(throwError(() => http(403)) as never);
    cmp.confirmApprove();
    expect(cmp.actionErrorKey()).toBe('admin.plotBoundaries.errors.forbidden');
    cmp.approving.set(true);
    cmp.confirmApprove();
    expect(svc.adminApprove).toHaveBeenCalledTimes(2);
    cmp.approving.set(false);
    rerender(fixture);
    (el.querySelector('.modal-backdrop') as HTMLElement).click();
    expect(cmp.approveOpen()).toBe(false);
    cmp.select(REJECTED);
    cmp.confirmApprove(); // no pending version
    expect(svc.adminApprove).toHaveBeenCalledTimes(2);
  });

  it('rejects with a note (plain textarea and reason picker variants)', () => {
    const { el, cmp, fixture, svc } = setup();
    cmp.select(PENDING);
    cmp.openReject();
    rerender(fixture);
    type(el.querySelector('.modal-backdrop textarea'), 'wrong');
    cmp.confirmReject();
    expect(svc.adminReject).toHaveBeenCalledWith(22, 'wrong');
    cmp.select(PENDING);
    cmp.openReject();
    cmp.rejectNote.set('x');
    svc.adminReject.mockReturnValueOnce(throwError(() => http(500)) as never);
    cmp.confirmReject();
    expect(cmp.actionErrorKey()).toBe('admin.plotBoundaries.errors.generic');
    rerender(fixture);
    (el.querySelector('.modal-backdrop') as HTMLElement).click();
    expect(cmp.rejectOpen()).toBe(false);

    TestBed.resetTestingModule();
    const v = setup({ consoleOn: true });
    v.cmp.select(PENDING);
    v.cmp.openReject();
    rerender(v.fixture);
    expect(v.el.querySelector('app-reason-picker')).not.toBeNull();
  });

  it('soft-deletes with a reason of at least 3 chars and maps save errors', () => {
    const { el, cmp, fixture, svc } = setup();
    cmp.select(PENDING);
    rerender(fixture);
    cmp.openDelete();
    rerender(fixture);
    type(el.querySelector('.modal-backdrop textarea, .modal-backdrop input'), 'ab');
    cmp.confirmDelete();
    expect(svc.adminDelete).not.toHaveBeenCalled();
    cmp.deleteReason.set('duplicate');
    cmp.confirmDelete();
    expect(svc.adminDelete).toHaveBeenCalledWith(11, 'duplicate');
    cmp.openDelete();
    cmp.deleteReason.set('duplicate');
    svc.adminDelete.mockReturnValueOnce(throwError(() => http(500)) as never);
    cmp.confirmDelete();
    expect(cmp.actionErrorKey()).toBeTruthy();
    rerender(fixture);
    (el.querySelector('.modal-backdrop') as HTMLElement).click();
    expect(cmp.deleteOpen()).toBe(false);
  });

  it('adds a polygon by drawing, handles 409 overlaps and confirms', () => {
    const { el, cmp, fixture, svc } = setup();
    Array.from(el.querySelectorAll('button')).find((b) => b.textContent?.includes('add'))!.click();
    rerender(fixture);
    vi.advanceTimersByTime(0);
    expect(cmp.shapeDrawing()).toBe(true);
    rerender(fixture);
    // drawmove without/with a working layer, then finish the polygon
    L.handlers['pm:drawmove']({});
    L.handlers['pm:drawmove']({ workingLayer: L.layer() });
    expect(cmp.shapeGeometry()).toContain('Polygon');
    const finished = L.layer();
    L.handlers['pm:create']({ layer: finished });
    expect(cmp.shapeDrawing()).toBe(false);
    L.handlers['pm:edit pm:vertexadded pm:vertexremoved']({});
    rerender(fixture);

    type(el.querySelector('#add-member'), '7');
    type(el.querySelector('#add-property'), '3');
    svc.adminCreate.mockReturnValueOnce(
      throwError(() => http(409, { detail: { overlaps: [{ boundary_id: 12, overlap_area_sqm: 4 }] } })) as never,
    );
    cmp.confirmAdd();
    rerender(fixture);
    expect(cmp.addConfirmOverlap()).toBe(true);
    expect(el.textContent).toContain('12');
    const ov = el.querySelector<HTMLInputElement>('.modal-backdrop .pb-switch input')!;
    ov.checked = true;
    ov.dispatchEvent(new Event('change'));
    svc.adminCreate.mockReturnValueOnce(throwError(() => http(500)) as never);
    cmp.confirmAdd(true);
    expect(cmp.addOverlaps()).toEqual([]);
    cmp.confirmAdd(true);
    expect(svc.adminCreate).toHaveBeenLastCalledWith(7, 3, expect.objectContaining({ type: 'Polygon' }), true);
    expect(cmp.addOpen()).toBe(false);

    // invalid inputs are no-ops
    type(el.querySelector('#add-member'), '');
    cmp.addMemberId.set(null);
    cmp.confirmAdd();
    cmp.addMemberId.set(1);
    cmp.addPropertyId.set(1);
    cmp.shapeGeometry.set('not json');
    cmp.confirmAdd();
    cmp.shapeGeometry.set('{"type":"Point"}');
    cmp.confirmAdd();
    expect(svc.adminCreate).toHaveBeenCalledTimes(3);
  });

  it('cancels a sketch in add mode by restarting the draw, and closes the modal', () => {
    const { el, cmp, fixture } = setup();
    cmp.openAdd();
    rerender(fixture);
    vi.advanceTimersByTime(0);
    rerender(fixture);
    el.querySelector<HTMLElement>('.shape-map-toolbar button')!.click(); // cancel
    expect(cmp.shapeDrawing()).toBe(true);
    cmp.shapeDrawing.set(false);
    rerender(fixture);
    el.querySelector<HTMLElement>('.shape-map-toolbar button')!.click(); // redraw
    expect(cmp.shapeDrawing()).toBe(true);
    rerender(fixture);
    (el.querySelector('.modal-backdrop') as HTMLElement).click();
    expect(cmp.addOpen()).toBe(false);
    cmp.startShapeDraw(); // no map -> no-op
    cmp.cancelShapeDraw();
  });

  it('edits the selected polygon, restores it on cancel and saves with overlap confirm', () => {
    const { el, cmp, fixture, svc } = setup();
    cmp.openEdit(); // no selection -> no-op
    expect(cmp.editOpen()).toBe(false);
    cmp.select(PENDING);
    rerender(fixture);
    Array.from(el.querySelectorAll('button')).find((b) => b.textContent?.includes('edit'))!.click();
    rerender(fixture);
    vi.advanceTimersByTime(0);
    expect(L.polygon).toHaveBeenCalled();
    expect(cmp.shapeGeometry()).toContain('Polygon');
    rerender(fixture);
    cmp.startShapeDraw();
    rerender(fixture);
    expect(el.querySelector('.shape-map-hint')).not.toBeNull();
    cmp.cancelShapeDraw();
    expect(cmp.shapeDrawing()).toBe(false);
    rerender(fixture);

    svc.adminEdit.mockReturnValueOnce(
      throwError(() => http(409, { detail: { overlaps: [{ boundary_id: 13, overlap_area_sqm: 2 }] } })) as never,
    );
    cmp.confirmEdit();
    rerender(fixture);
    expect(cmp.editConfirmOverlap()).toBe(true);
    const ov = el.querySelector<HTMLInputElement>('.modal-backdrop .pb-switch input')!;
    ov.checked = true;
    ov.dispatchEvent(new Event('change'));
    cmp.confirmEdit(true);
    expect(svc.adminEdit).toHaveBeenLastCalledWith(11, expect.any(Object), true);
    expect(cmp.editOpen()).toBe(false);
    cmp.shapeGeometry.set('');
    cmp.confirmEdit();
    expect(svc.adminEdit).toHaveBeenCalledTimes(2);
  });

  it('shows version history states: loading, empty, rows and failure', () => {
    const { el, cmp, fixture, svc } = setup();
    cmp.openVersions(); // no selection
    expect(cmp.versionsOpen()).toBe(false);
    cmp.select(PENDING);
    cmp.openVersions();
    rerender(fixture);
    expect(el.textContent).toContain('admin #2');
    expect(el.textContent).toContain('member #5');
    cmp.versionsLoading.set(true);
    rerender(fixture);
    cmp.versionsLoading.set(false);
    cmp.versions.set([]);
    rerender(fixture);
    expect(el.querySelector('.pb-empty')).not.toBeNull();
    svc.adminVersions.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    cmp.openVersions();
    expect(cmp.versionsLoading()).toBe(false);
    rerender(fixture);
    (el.querySelector('.modal-backdrop') as HTMLElement).click();
    expect(cmp.versionsOpen()).toBe(false);
  });

  it('downloads the evidence bundle and reports export failures', () => {
    const createObjectURL = vi.fn(() => 'blob:e');
    const revokeObjectURL = vi.fn();
    vi.stubGlobal('URL', Object.assign(URL, { createObjectURL, revokeObjectURL }));
    const click = vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(() => {});
    const { cmp, svc } = setup();
    cmp.exportEvidence(); // no selection
    cmp.select(PENDING);
    cmp.exportEvidence();
    expect(click).toHaveBeenCalled();
    expect(revokeObjectURL).toHaveBeenCalledWith('blob:e');
    svc.evidence.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    cmp.exportEvidence();
    expect(cmp.actionErrorKey()).toBe('admin.plotBoundaries.errors.generic');
  });

  it('runs the disputes tab: filters, load error, resolve modal and errors', () => {
    const { el, cmp, fixture, svc } = setup();
    Array.from(el.querySelectorAll('button')).find((b) => b.textContent?.includes('disputes'))!.click();
    rerender(fixture);
    expect(cmp.tab()).toBe('disputes');
    cmp.selectTab('disputes'); // same tab -> no-op
    cmp.applyDisputeFilter('resolved');
    expect(svc.listDisputes).toHaveBeenLastCalledWith('resolved');
    svc.listDisputes.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    cmp.load();
    expect(cmp.loadErrorKey()).toBe('admin.plotBoundaries.errors.loadFailed');
    cmp.load();
    rerender(fixture);

    cmp.openDisputeResolve(DISPUTE, true);
    rerender(fixture);
    cmp.confirmDisputeResolve(); // empty note
    expect(svc.resolveDispute).not.toHaveBeenCalled();
    type(el.querySelector('.modal-backdrop textarea'), 'done');
    svc.resolveDispute.mockReturnValueOnce(throwError(() => http(403)) as never);
    cmp.confirmDisputeResolve();
    rerender(fixture);
    expect(cmp.disputeErrorKey()).toBe('admin.plotBoundaries.errors.forbidden');
    cmp.confirmDisputeResolve();
    expect(svc.resolveDispute).toHaveBeenLastCalledWith(4, 'done', true);
    expect(cmp.disputeResolveTarget()).toBeNull();
    cmp.openDisputeResolve(DISPUTE, false);
    rerender(fixture);
    (el.querySelector('.modal-backdrop') as HTMLElement).click();
    expect(cmp.disputeResolveTarget()).toBeNull();
    cmp.selectTab('queue');
    expect(cmp.tab()).toBe('queue');
  });

  it('formats digits and tones and cleans up on destroy', () => {
    const { cmp, fixture } = setup();
    expect(cmp.digits(12)).toBe('12');
    expect(cmp.boundaryTone('approved')).toBeTruthy();
    cmp.onSearch('x');
    cmp.select(PENDING);
    fixture.detectChanges();
    vi.advanceTimersByTime(0);
    fixture.destroy();
  });
});
