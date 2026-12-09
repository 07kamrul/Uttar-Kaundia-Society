import { inject } from '@angular/core';
import type { HttpInterceptorFn } from '@angular/common/http';
import { catchError, throwError } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AuthService } from '../services/auth.service';

/** Login endpoints answer 401 for a wrong password; that is not an expired session. */
const LOGIN_PATH = /\/(?:admin\/|member\/)?login$/;

/**
 * True for URLs we control: under our own API, or resolving to this page's own
 * origin (e.g. `/data/x`). Never a third-party or lookalike host.
 *
 * Same-origin is decided by parsing, not by string prefix: browsers treat `\`
 * as `/` and strip tabs/newlines, so `/\evil.example` and `/\t/evil.example`
 * resolve to `//evil.example` (another origin) despite starting with `/`.
 */
function isApiRequest(url: string): boolean {
  const base = environment.apiBaseUrl;
  if (url === base || url.startsWith(`${base}/`)) {
    return true;
  }
  const pageOrigin = globalThis.location?.origin;
  if (!pageOrigin || pageOrigin === 'null') {
    return false;
  }
  try {
    return new URL(url, pageOrigin).origin === pageOrigin;
  } catch {
    return false;
  }
}

function isLoginRequest(url: string): boolean {
  return LOGIN_PATH.test(url.split('?')[0] ?? '');
}

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const auth = inject(AuthService);
  const token = auth.token;
  const isApi = isApiRequest(req.url);

  // The JWT must only ever be sent to our own API, never to tile servers,
  // CDNs or any other origin the app happens to fetch from.
  const authorizedReq =
    token && isApi ? req.clone({ setHeaders: { Authorization: `Bearer ${token}` } }) : req;

  return next(authorizedReq).pipe(
    catchError((error: unknown) => {
      if (
        isApi &&
        !isLoginRequest(req.url) &&
        error instanceof Object &&
        'status' in error &&
        (error as { status: number }).status === 401
      ) {
        auth.handleUnauthorized();
      }
      return throwError(() => error);
    }),
  );
};
