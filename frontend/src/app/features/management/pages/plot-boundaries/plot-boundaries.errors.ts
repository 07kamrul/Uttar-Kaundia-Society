import { HttpErrorResponse } from '@angular/common/http';

/** Maps a failed review action to an i18n key (403 vs generic). */
export function reviewErrorKey(error: unknown): string {
  if (!(error instanceof HttpErrorResponse)) return 'admin.plotBoundaries.errors.generic';
  if (error.status === 403) return 'admin.plotBoundaries.errors.forbidden';
  return 'admin.plotBoundaries.errors.generic';
}

/** Maps a failed admin save to an i18n key (overlap confirmation vs generic). */
export function saveErrorKey(error: unknown): string {
  if (!(error instanceof HttpErrorResponse)) return 'admin.plotBoundaries.errors.generic';
  const code = (error.error as { detail?: { code?: string } } | null)?.detail?.code ?? null;
  if (code === 'OVERLAP_CONFIRMATION_REQUIRED') return 'admin.plotBoundaries.errors.overlapConfirm';
  if (error.status === 403) return 'admin.plotBoundaries.errors.forbidden';
  return 'admin.plotBoundaries.errors.generic';
}
