import { describe, expect, it } from 'vitest';
import { safeReturnUrl } from './safe-return-url';

describe('safeReturnUrl', () => {
  it('accepts in-app absolute paths, including query and fragment', () => {
    expect(safeReturnUrl('/dashboard')).toBe('/dashboard');
    expect(safeReturnUrl('/member/payments?tab=due#top')).toBe('/member/payments?tab=due#top');
  });

  it.each([null, undefined, ''])('returns null for empty value %s', (value) => {
    expect(safeReturnUrl(value)).toBeNull();
  });

  it.each(['//evil.com', 'https://evil.com', 'javascript:alert(1)', 'dashboard', '/\\evil.com'])(
    'rejects unsafe value %s',
    (value) => {
      expect(safeReturnUrl(value)).toBeNull();
    },
  );

  it('rejects control characters', () => {
    expect(safeReturnUrl('/dash\nboard')).toBeNull();
  });

  it('rejects the login page itself', () => {
    expect(safeReturnUrl('/login')).toBeNull();
    expect(safeReturnUrl('/login?returnUrl=/x')).toBeNull();
    expect(safeReturnUrl('/login/')).toBeNull();
  });
});
