import { describe, expect, it } from 'vitest';
import type { ApplicationReview } from '../../core/models/application-review.model';
import type { ApplicantApplication } from './applicant.service';
import { applicationView, reviewHistory } from './application-status.view';

function app(overrides: Partial<ApplicantApplication> = {}): ApplicantApplication {
  return {
    id: '7',
    fullName: 'Test',
    email: 'a@b.c',
    status: 'rejected',
    canEdit: true,
    rejectionReason: 'NID unclear',
    correctionFields: ['nid'],
    reviews: [],
    resubmissionCount: 0,
    photoUrl: null,
    formValue: {},
    submittedAt: '2026-11-05T10:00:00Z',
    resubmittedAt: null,
    ...overrides,
  };
}

function rejected(round: number, createdAt: string, reason = 'x'): ApplicationReview {
  return {
    id: String(round),
    round,
    decision: 'rejected',
    reason,
    correctionFields: [],
    createdAt,
  };
}

describe('applicationView', () => {
  it('needs correction while the applicant may edit', () => {
    expect(applicationView(app({ canEdit: true }))).toBe('needsCorrection');
  });

  it('is resubmitted once a corrected application is back with the committee', () => {
    expect(applicationView(app({ canEdit: false, status: 'pending', resubmissionCount: 1 }))).toBe(
      'resubmitted',
    );
  });

  it('is under review otherwise', () => {
    expect(applicationView(app({ canEdit: false, status: 'pending', resubmissionCount: 0 }))).toBe(
      'underReview',
    );
  });
});

describe('reviewHistory', () => {
  it('lists submitted, each return with its reason, each resubmission and an upcoming approval', () => {
    // Arrange
    const a = app({
      canEdit: false,
      status: 'pending',
      resubmissionCount: 1,
      resubmittedAt: '2026-11-20T09:00:00Z',
      reviews: [rejected(1, '2026-11-10T09:00:00Z', 'দলিল অস্পষ্ট')],
    });

    // Act
    const entries = reviewHistory(a);

    // Assert
    expect(entries.map((e) => e.kind)).toEqual([
      'submitted',
      'returned',
      'resubmitted',
      'approved',
    ]);
    expect(entries.map((e) => e.state)).toEqual(['done', 'done', 'done', 'upcoming']);
    expect(entries[0].date).toBe('2026-11-05T10:00:00Z');
    expect(entries[1].reason).toBe('দলিল অস্পষ্ট');
    expect(entries[1].date).toBe('2026-11-10T09:00:00Z');
    expect(entries[2].date).toBe('2026-11-20T09:00:00Z');
  });

  it('does not invent a resubmission that has not happened yet', () => {
    const entries = reviewHistory(
      app({ reviews: [rejected(1, '2026-11-10T09:00:00Z')], resubmissionCount: 0 }),
    );
    expect(entries.map((e) => e.kind)).toEqual(['submitted', 'returned', 'approved']);
  });

  it('only dates the latest resubmission (earlier dates are not stored)', () => {
    const entries = reviewHistory(
      app({
        reviews: [rejected(1, '2026-11-10T09:00:00Z'), rejected(2, '2026-11-25T09:00:00Z')],
        resubmissionCount: 1,
        resubmittedAt: '2026-11-20T09:00:00Z',
      }),
    );
    expect(entries.map((e) => e.kind)).toEqual([
      'submitted',
      'returned',
      'resubmitted',
      'returned',
      'approved',
    ]);
    expect(entries[2].date).toBe('2026-11-20T09:00:00Z');
  });

  it('marks approval done when the committee approved', () => {
    const entries = reviewHistory(
      app({
        canEdit: false,
        status: 'approved',
        reviews: [
          {
            id: '9',
            round: 1,
            decision: 'approved',
            reason: null,
            correctionFields: [],
            createdAt: '2026-11-30T09:00:00Z',
          },
        ],
      }),
    );
    const last = entries[entries.length - 1];
    expect(last).toMatchObject({ kind: 'approved', state: 'done', date: '2026-11-30T09:00:00Z' });
  });

  it('returns a new array and leaves the reviews untouched', () => {
    const reviews = [rejected(2, '2026-11-25T09:00:00Z'), rejected(1, '2026-11-10T09:00:00Z')];
    const snapshot = reviews.map((r) => r.round);
    reviewHistory(app({ reviews }));
    expect(reviews.map((r) => r.round)).toEqual(snapshot);
  });
});
