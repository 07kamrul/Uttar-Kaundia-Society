import { inject } from '@angular/core';
import type { HttpHandlerFn, HttpInterceptorFn, HttpRequest } from '@angular/common/http';
import { catchError, switchMap, throwError } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AuthService } from '../services/auth.service';

/**
 * Session endpoints never trigger a refresh-and-retry: login answers 401 for a
 * wrong password, and a 401 from /refresh or /logout means there is no session.
 */
const SESSION_PATH = /\/(?:(?:admin\/|member\/)?login|refresh|logout)$/;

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

function isSessionRequest(url: string): boolean {
  return SESSION_PATH.test(url.split('?')[0] ?? '');
}

function isUnauthorized(error: unknown): boolean {
  return (
    error instanceof Object && 'status' in error && (error as { status: number }).status === 401
  );
}

function withToken(req: HttpRequest<unknown>, token: string | null): HttpRequest<unknown> {
  return token ? req.clone({ setHeaders: { Authorization: `Bearer ${token}` } }) : req;
}

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const auth = inject(AuthService);
  const token = auth.token;
  const isApi = isApiRequest(req.url);

  // The JWT must only ever be sent to our own API, never to tile servers,
  // CDNs or any other origin the app happens to fetch from.
  const authorizedReq = isApi ? withToken(req, token) : req;

  return next(authorizedReq).pipe(
    catchError((error: unknown) => {
      if (!isApi || isSessionRequest(req.url) || !isUnauthorized(error)) {
        return throwError(() => error);
      }
      return retryAfterRefresh(req, next, auth, error);
    }),
  );
};

/** The access token expired: renew it from the refresh cookie once, then replay the request. */
function retryAfterRefresh(
  req: HttpRequest<unknown>,
  next: HttpHandlerFn,
  auth: AuthService,
  originalError: unknown,
) {
  return auth.restoreSession().pipe(
    switchMap((restored) => {
      if (!restored) {
        auth.handleUnauthorized();
        return throwError(() => originalError);
      }
      return next(withToken(req, auth.token)).pipe(
        catchError((retryError: unknown) => {
          if (isUnauthorized(retryError)) auth.handleUnauthorized();
          return throwError(() => retryError);
        }),
      );
    }),
  );
}
