import type { CorrectionField } from '../../core/models/application-review.model';
import type { ApplicantApplication } from './applicant.service';

/** The three variants of the applicant status screen. */
export type ApplicationView = 'needsCorrection' | 'resubmitted' | 'underReview';

export type HistoryKind = 'submitted' | 'returned' | 'resubmitted' | 'approved';

export interface HistoryEntry {
  kind: HistoryKind;
  /** ISO timestamp, or null when the backend does not store it. */
  date: string | null;
  reason: string | null;
  fields: readonly CorrectionField[];
  state: 'done' | 'upcoming';
}

export function applicationView(app: ApplicantApplication): ApplicationView {
  if (app.canEdit) return 'needsCorrection';
  return app.resubmissionCount > 0 ? 'resubmitted' : 'underReview';
}

function entry(kind: HistoryKind, extra: Partial<HistoryEntry> = {}): HistoryEntry {
  return { kind, date: null, reason: null, fields: [], state: 'done', ...extra };
}

/**
 * জমা হয়েছে → সংশোধনের জন্য ফেরত → পুনরায় জমা → … → অনুমোদিত, built only from
 * stored data: a resubmission appears after a return only if it really happened,
 * and only the latest one has a date (the backend keeps just that timestamp).
 */
export function reviewHistory(app: ApplicantApplication): HistoryEntry[] {
  const reviews = [...app.reviews].sort((a, b) => a.round - b.round);
  const entries: HistoryEntry[] = [entry('submitted', { date: app.submittedAt ?? null })];
  let returns = 0;
  let approval: HistoryEntry | null = null;

  for (const review of reviews) {
    if (review.decision === 'approved') {
      approval = entry('approved', { date: review.createdAt });
      continue;
    }
    returns += 1;
    entries.push(
      entry('returned', {
        date: review.createdAt,
        reason: review.reason,
        fields: review.correctionFields,
      }),
    );
    if (returns <= app.resubmissionCount) {
      const isLatest = returns === app.resubmissionCount;
      entries.push(entry('resubmitted', { date: isLatest ? (app.resubmittedAt ?? null) : null }));
    }
  }

  return [...entries, approval ?? entry('approved', { state: 'upcoming' })];
}
