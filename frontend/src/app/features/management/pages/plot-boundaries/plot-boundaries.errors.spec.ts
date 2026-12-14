import { HttpErrorResponse } from '@angular/common/http';
import { describe, expect, it } from 'vitest';
import { reviewErrorKey, saveErrorKey } from './plot-boundaries.errors';

const GENERIC = 'admin.plotBoundaries.errors.generic';
const FORBIDDEN = 'admin.plotBoundaries.errors.forbidden';
const OVERLAP = 'admin.plotBoundaries.errors.overlapConfirm';

function httpError(status: number, body?: unknown): HttpErrorResponse {
  return new HttpErrorResponse({ status, error: body });
}

describe('reviewErrorKey', () => {
  it.each([403, 500, 404])('maps an HttpErrorResponse with status %i to its key', (status) => {
    expect(reviewErrorKey(httpError(status))).toBe(status === 403 ? FORBIDDEN : GENERIC);
  });

  it.each([undefined, null, 'boom', new Error('boom'), { status: 403 }])(
    'maps a non-HttpErrorResponse error (%j) to the generic key',
    (error) => {
      expect(reviewErrorKey(error)).toBe(GENERIC);
    },
  );
});

describe('saveErrorKey', () => {
  it('maps the overlap-confirmation code regardless of status', () => {
    const error = httpError(409, { detail: { code: 'OVERLAP_CONFIRMATION_REQUIRED' } });
    expect(saveErrorKey(error)).toBe(OVERLAP);
  });

  it('prefers the overlap code over the forbidden key when both match', () => {
    const error = httpError(403, { detail: { code: 'OVERLAP_CONFIRMATION_REQUIRED' } });
    expect(saveErrorKey(error)).toBe(OVERLAP);
  });

  it('maps 403 without the overlap code to the forbidden key', () => {
    expect(saveErrorKey(httpError(403))).toBe(FORBIDDEN);
    expect(saveErrorKey(httpError(403, { detail: { code: 'SOMETHING_ELSE' } }))).toBe(FORBIDDEN);
  });

  it('maps other statuses and bodies to the generic key', () => {
    expect(saveErrorKey(httpError(500))).toBe(GENERIC);
    expect(saveErrorKey(httpError(409, null))).toBe(GENERIC);
    expect(saveErrorKey(httpError(409, { detail: { code: 'OTHER' } }))).toBe(GENERIC);
    expect(saveErrorKey(httpError(409, { detail: null }))).toBe(GENERIC);
  });

  it.each([undefined, null, 'boom', new Error('boom')])(
    'maps a non-HttpErrorResponse error (%j) to the generic key',
    (error) => {
      expect(saveErrorKey(error)).toBe(GENERIC);
    },
  );
});
