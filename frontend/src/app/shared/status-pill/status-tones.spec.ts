import { describe, expect, it } from 'vitest';
import type { PillTone } from './status-pill.component';
import {
  AMENDMENT_STATUS_TONES,
  ASSET_CONDITION_TONES,
  BOUNDARY_STATUS_TONES,
  DISPUTE_STATUS_TONES,
  ELECTION_STATUS_TONES,
  FINANCE_STATUS_TONES,
  MEMBERSHIP_STATUS_TONES,
  PROPERTY_REQUEST_TONES,
  ROADMAP_STATUS_TONES,
  WELFARE_STATUS_TONES,
  legacyToneToPill,
  toneOf,
} from './status-tones';

describe('legacyToneToPill', () => {
  it.each<[string, PillTone]>([
    ['good', 'success'],
    ['bad', 'error'],
    ['warn', 'warning'],
  ])('maps the legacy %s tone to %s', (legacy, pill) => {
    expect(legacyToneToPill(legacy)).toBe(pill);
  });

  it('falls back to neutral for unknown tones', () => {
    expect(legacyToneToPill('neutral')).toBe('neutral');
  });

  it('uses the given fallback for unknown tones', () => {
    expect(legacyToneToPill('other', 'info')).toBe('info');
  });
});

describe('toneOf', () => {
  it('returns the table tone for a known status', () => {
    expect(toneOf(ROADMAP_STATUS_TONES, 'done')).toBe('success');
  });

  it('falls back to neutral for an unknown status from the API', () => {
    expect(toneOf(MEMBERSHIP_STATUS_TONES, 'archived')).toBe('neutral');
  });

  it('uses the given fallback for an unknown status', () => {
    expect(toneOf(ELECTION_STATUS_TONES, 'open', 'info')).toBe('info');
  });
});

describe('status tone tables', () => {
  it.each<[string, Readonly<Record<string, PillTone>>, Record<string, PillTone>]>([
    [
      'roadmap',
      ROADMAP_STATUS_TONES,
      { done: 'success', in_progress: 'warning', planned: 'neutral' },
    ],
    [
      'amendment',
      AMENDMENT_STATUS_TONES,
      {
        draft: 'neutral',
        submitted: 'info',
        scheduled: 'warning',
        adopted: 'success',
        rejected: 'neutral',
        withdrawn: 'neutral',
      },
    ],
    [
      'asset condition',
      ASSET_CONDITION_TONES,
      { good: 'success', fair: 'info', poor: 'warning', lost: 'error' },
    ],
    [
      'property request',
      PROPERTY_REQUEST_TONES,
      { approved: 'success', cancelled: 'error', pending: 'warning' },
    ],
    [
      'finance',
      FINANCE_STATUS_TONES,
      { approved: 'success', pending: 'warning', rejected: 'error', draft: 'neutral' },
    ],
    [
      'membership',
      MEMBERSHIP_STATUS_TONES,
      { approved: 'success', rejected: 'error', pending: 'warning' },
    ],
    [
      'boundary',
      BOUNDARY_STATUS_TONES,
      {
        approved: 'success',
        pending: 'warning',
        rejected: 'error',
        disputed: 'error',
        deleted: 'neutral',
      },
    ],
    ['dispute', DISPUTE_STATUS_TONES, { open: 'error', resolved: 'success', dismissed: 'neutral' }],
    [
      'election',
      ELECTION_STATUS_TONES,
      {
        confirmed: 'success',
        approved: 'success',
        resolved: 'success',
        cancelled: 'warning',
        rejected: 'warning',
      },
    ],
    [
      'welfare',
      WELFARE_STATUS_TONES,
      {
        approved: 'success',
        disbursed: 'success',
        rejected: 'warning',
        submitted: 'info',
        under_review: 'info',
      },
    ],
  ])('%s table maps every status exactly', (_name, table, expected) => {
    expect({ ...table }).toEqual(expected);
  });
});
