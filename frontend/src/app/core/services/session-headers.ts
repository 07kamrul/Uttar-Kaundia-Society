import { HttpHeaders } from '@angular/common/http';

/**
 * Sent on every session call from the web app. Must match backend
 * app/core/session_cookie.py CSRF_HEADER / CSRF_HEADER_VALUE: the API requires
 * it for cookie-based refresh, and on login/password change it marks the caller
 * as the web app so the refresh token stays out of the JSON body.
 */
export const CSRF_HEADERS = new HttpHeaders({ 'X-Requested-With': 'krmf' });
