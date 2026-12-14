import { describe, expect, it } from 'vitest';
import type { AdminBoundary } from '../../../../core/models/plot-boundary.model';
import { dagSummary, formatDigits, hasGeometry, initials } from './plot-boundaries.utils';

function boundary(patch: Partial<AdminBoundary>): AdminBoundary {
  return { rsDag: null, csDag: null, geometry: null, ...patch } as AdminBoundary;
}

describe('formatDigits', () => {
  it('renders an em dash for null, undefined and empty values', () => {
    expect([
      formatDigits(null, 'bn'),
      formatDigits(undefined, 'en'),
      formatDigits('', 'bn'),
    ]).toEqual(['—', '—', '—']);
  });

  it('localizes digits to Bangla', () => {
    expect(formatDigits(120, 'bn')).toBe('১২০');
  });

  it('normalizes Bangla digits to ASCII for English', () => {
    expect(formatDigits('১২০', 'en')).toBe('120');
  });
});

describe('dagSummary', () => {
  it('joins RS and CS dag numbers', () => {
    expect(dagSummary(boundary({ rsDag: '12', csDag: '7' }))).toBe('RS 12 · CS 7');
  });

  it('shows only the dag that is present', () => {
    expect(dagSummary(boundary({ csDag: '7' }))).toBe('CS 7');
  });

  it('renders an em dash when no dag is known', () => {
    expect(dagSummary(boundary({}))).toBe('—');
  });
});

describe('hasGeometry', () => {
  it('is false without geometry', () => {
    expect(hasGeometry(boundary({}))).toBe(false);
  });

  it('is false for a ring with fewer than three points', () => {
    const geometry = {
      type: 'Polygon',
      coordinates: [
        [
          [0, 0],
          [1, 1],
        ],
      ],
    };
    expect(hasGeometry(boundary({ geometry } as Partial<AdminBoundary>))).toBe(false);
  });

  it('is true for a closed ring', () => {
    const geometry = {
      type: 'Polygon',
      coordinates: [
        [
          [0, 0],
          [1, 0],
          [1, 1],
          [0, 0],
        ],
      ],
    };
    expect(hasGeometry(boundary({ geometry } as Partial<AdminBoundary>))).toBe(true);
  });
});

describe('initials', () => {
  it('takes up to two leading initials, upper-cased', () => {
    expect(initials('md kamal hossain')).toBe('MK');
  });

  it('falls back to ? for a blank name', () => {
    expect(initials('   ')).toBe('?');
  });
});
