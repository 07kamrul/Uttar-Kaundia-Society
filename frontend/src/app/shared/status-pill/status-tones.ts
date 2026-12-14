import type { AmendmentStatus } from '../../core/services/amendments.service';
import type { FinanceStatus } from '../../core/services/finance.service';
import type { PropertyRequestStatus } from '../../core/services/member.service';
import type { AssetCondition } from '../../core/services/registers.service';
import type { RoadmapStatus } from '../../core/services/roadmap.service';
import type { PillTone } from './status-pill.component';

/**
 * Status → status-pill tone tables (presentation only). One place, so a page
 * never re-implements a mapping. Tables keyed by a status union are exhaustive:
 * the compiler fails when a new status is added without a tone.
 */

/** Legacy `good | bad | warn` tones (statusTone() on older pages) → pill tones. */
const LEGACY_TONES: Readonly<Record<string, PillTone>> = {
  good: 'success',
  bad: 'error',
  warn: 'warning',
};

export function legacyToneToPill(tone: string, fallback: PillTone = 'neutral'): PillTone {
  return LEGACY_TONES[tone] ?? fallback;
}

/** Looks up a status that arrives as a plain string from the API, with a fallback. */
export function toneOf(
  table: Readonly<Record<string, PillTone>>,
  status: string,
  fallback: PillTone = 'neutral',
): PillTone {
  return table[status] ?? fallback;
}

export const ROADMAP_STATUS_TONES: Readonly<Record<RoadmapStatus, PillTone>> = {
  done: 'success',
  in_progress: 'warning',
  planned: 'neutral',
};

export const AMENDMENT_STATUS_TONES: Readonly<Record<AmendmentStatus, PillTone>> = {
  draft: 'neutral',
  submitted: 'info',
  scheduled: 'warning',
  adopted: 'success',
  rejected: 'neutral',
  withdrawn: 'neutral',
};

export const ASSET_CONDITION_TONES: Readonly<Record<AssetCondition, PillTone>> = {
  good: 'success',
  fair: 'info',
  poor: 'warning',
  lost: 'error',
};

export const PROPERTY_REQUEST_TONES: Readonly<Record<PropertyRequestStatus, PillTone>> = {
  approved: 'success',
  cancelled: 'error',
  pending: 'warning',
};

export const FINANCE_STATUS_TONES: Readonly<Record<FinanceStatus, PillTone>> = {
  approved: 'success',
  pending: 'warning',
  rejected: 'error',
  draft: 'neutral',
};

/** Statuses below arrive as plain strings; look them up with toneOf(). */
export const MEMBERSHIP_STATUS_TONES: Readonly<Record<string, PillTone>> = {
  approved: 'success',
  rejected: 'error',
  pending: 'warning',
};

export const BOUNDARY_STATUS_TONES: Readonly<Record<string, PillTone>> = {
  approved: 'success',
  pending: 'warning',
  rejected: 'error',
  disputed: 'error',
  deleted: 'neutral',
};

export const DISPUTE_STATUS_TONES: Readonly<Record<string, PillTone>> = {
  open: 'error',
  resolved: 'success',
  dismissed: 'neutral',
};

/** Election, nomination and election-complaint statuses (fallback: info). */
export const ELECTION_STATUS_TONES: Readonly<Record<string, PillTone>> = {
  confirmed: 'success',
  approved: 'success',
  resolved: 'success',
  cancelled: 'warning',
  rejected: 'warning',
};

export const WELFARE_STATUS_TONES: Readonly<Record<string, PillTone>> = {
  approved: 'success',
  disbursed: 'success',
  rejected: 'warning',
  submitted: 'info',
  under_review: 'info',
};
