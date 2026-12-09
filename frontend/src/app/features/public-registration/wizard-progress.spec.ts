import { describe, expect, it } from 'vitest';
import { progressPercent, stepState } from './wizard-progress';

describe('stepState', () => {
  it('marks earlier steps done, the current one current and later ones upcoming', () => {
    // Arrange
    const current = 3;

    // Act
    const states = [1, 2, 3, 4, 5, 6].map((id) => stepState(id, current));

    // Assert
    expect(states).toEqual(['done', 'done', 'current', 'upcoming', 'upcoming', 'upcoming']);
  });

  it('has no done step on the first step', () => {
    expect(stepState(1, 1)).toBe('current');
    expect(stepState(2, 1)).toBe('upcoming');
  });
});

describe('progressPercent', () => {
  it('fills one sixth per step of a six-step wizard', () => {
    expect(progressPercent(1, 6)).toBe(17);
    expect(progressPercent(3, 6)).toBe(50);
    expect(progressPercent(6, 6)).toBe(100);
  });

  it('stays within 0..100 for out-of-range input', () => {
    expect(progressPercent(0, 6)).toBe(0);
    expect(progressPercent(9, 6)).toBe(100);
    expect(progressPercent(1, 0)).toBe(0);
  });
});
