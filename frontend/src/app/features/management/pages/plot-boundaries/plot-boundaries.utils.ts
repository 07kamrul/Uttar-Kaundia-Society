import type * as L from 'leaflet';
import type { AdminBoundary } from '../../../../core/models/plot-boundary.model';
import { toAsciiDigits } from '../../../../core/services/digits.helper';
import { localizeDigits } from '../../../../core/services/roadmap.service';

/** Pure presentation helpers for the plot-boundaries review page and its parts. */

/** Localized digits for display; an em dash for missing values. */
export function formatDigits(value: string | number | null | undefined, lang: string): string {
  if (value === null || value === undefined || value === '') return '—';
  return localizeDigits(toAsciiDigits(String(value)), lang);
}

export function dagSummary(boundary: AdminBoundary): string {
  const parts: string[] = [];
  if (boundary.rsDag) parts.push(`RS ${boundary.rsDag}`);
  if (boundary.csDag) parts.push(`CS ${boundary.csDag}`);
  return parts.join(' · ') || '—';
}

/** A map can only render from a closed ring - anything less shows a placeholder. */
export function hasGeometry(boundary: AdminBoundary): boolean {
  return (boundary.geometry?.coordinates?.[0]?.length ?? 0) >= 3;
}

/** Up to two leading initials for the list avatar. */
export function initials(name: string): string {
  const parts = name.trim().split(/\s+/).slice(0, 2);
  return parts.map((part) => part.charAt(0).toUpperCase()).join('') || '?';
}

/**
 * A passive preview: no panning/zooming - wheel events pass through so the page
 * (or the panel's own scroll) behaves normally over the map.
 */
export const PREVIEW_MAP_OPTIONS: L.MapOptions = {
  attributionControl: false,
  dragging: false,
  touchZoom: false,
  scrollWheelZoom: false,
  doubleClickZoom: false,
  boxZoom: false,
  keyboard: false,
  zoomControl: false,
};

/** Reviewed boundary outline on the preview map. */
export const PREVIEW_BOUNDARY_STYLE: L.PathOptions = {
  color: '#c9861e',
  weight: 2,
  fillOpacity: 0.3,
};

/** RS dag reference grid drawn beneath the reviewed boundary. */
export const RS_REFERENCE_STYLE: L.PathOptions = {
  color: '#b5530a',
  weight: 1.2,
  dashArray: '5,4',
  fillColor: '#e8a15a',
  fillOpacity: 0.06,
};
