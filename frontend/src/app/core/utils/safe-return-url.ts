/**
 * Returns `candidate` only when it is a safe in-app path to redirect to after login:
 * it must start with a single `/` (no protocol-relative `//host`, no backslash tricks),
 * contain no control characters, and not point back at the login page.
 * Otherwise returns `null` so the caller falls back to its default route.
 */
export function safeReturnUrl(candidate: string | null | undefined): string | null {
  if (!candidate) return null;
  if (!candidate.startsWith('/') || candidate.startsWith('//')) return null;
  if (candidate.includes('\\')) return null;
  if (/[\u0000-\u001f\u007f]/.test(candidate)) return null;
  const path = candidate.split(/[?#]/)[0];
  if (path === '/login' || path.startsWith('/login/')) return null;
  return candidate;
}
