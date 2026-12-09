import { TestBed } from '@angular/core/testing';
import { HttpClient, provideHttpClient, withInterceptors } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { vi } from 'vitest';
import { of } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AuthService } from '../services/auth.service';
import { authInterceptor } from './auth.interceptor';

const TEST_TOKEN = 'test-token-not-a-real-jwt';
const API = environment.apiBaseUrl;
const THIRD_PARTY = 'https://tile.openstreetmap.org/1/2/3.png';

describe('authInterceptor', () => {
  let http: HttpClient;
  let backend: HttpTestingController;
  let auth: {
    token: string | null;
    handleUnauthorized: ReturnType<typeof vi.fn>;
    restoreSession: ReturnType<typeof vi.fn>;
  };

  function setup(token: string | null, refreshedToken: string | null = null): void {
    auth = {
      token,
      handleUnauthorized: vi.fn(),
      // Default: no refresh cookie, so a 401 ends the session.
      restoreSession: vi.fn(() => {
        if (refreshedToken) auth.token = refreshedToken;
        return of(refreshedToken !== null);
      }),
    };
    TestBed.configureTestingModule({
      providers: [
        provideHttpClient(withInterceptors([authInterceptor])),
        provideHttpClientTesting(),
        { provide: AuthService, useValue: auth },
      ],
    });
    http = TestBed.inject(HttpClient);
    backend = TestBed.inject(HttpTestingController);
  }

  afterEach(() => {
    backend.verify();
    vi.restoreAllMocks();
  });

  describe('Authorization header', () => {
    it('attaches the Bearer token to API requests', () => {
      setup(TEST_TOKEN);

      http.get(`${API}/profile`).subscribe();

      const req = backend.expectOne(`${API}/profile`);
      expect(req.request.headers.get('Authorization')).toBe(`Bearer ${TEST_TOKEN}`);
      req.flush({});
    });

    it('does not leak the token to a third-party origin', () => {
      setup(TEST_TOKEN);

      http.get(THIRD_PARTY, { responseType: 'blob' }).subscribe();

      const req = backend.expectOne(THIRD_PARTY);
      expect(req.request.headers.has('Authorization')).toBe(false);
      req.flush(new Blob());
    });

    it('does not leak the token to a lookalike host that merely starts with the API URL', () => {
      setup(TEST_TOKEN);
      const lookalike = `${API}.evil.example/steal`;

      http.get(lookalike).subscribe();

      const req = backend.expectOne(lookalike);
      expect(req.request.headers.has('Authorization')).toBe(false);
      req.flush({});
    });

    it('attaches the token to same-origin relative URLs', () => {
      setup(TEST_TOKEN);

      http.get('/data/x').subscribe();

      const req = backend.expectOne('/data/x');
      expect(req.request.headers.get('Authorization')).toBe(`Bearer ${TEST_TOKEN}`);
      req.flush({});
    });

    it('does not attach the token to a protocol-relative URL (another origin)', () => {
      setup(TEST_TOKEN);

      http.get('//evil.example/steal').subscribe();

      const req = backend.expectOne('//evil.example/steal');
      expect(req.request.headers.has('Authorization')).toBe(false);
      req.flush({});
    });

    // Browsers treat `\` as `/` and strip tabs/newlines, so these resolve to
    // `//evil.example/steal` (another origin) even though they start with a
    // single `/`.
    it.each(['/\\evil.example/steal', '/\t/evil.example/steal', '/\n/evil.example/steal'])(
      'does not attach the token to the cross-origin URL %j',
      (url) => {
        setup(TEST_TOKEN);

        http.get(url).subscribe();

        const req = backend.expectOne(url);
        expect(req.request.headers.has('Authorization')).toBe(false);
        req.flush({});
      },
    );

    it('sends no Authorization header when signed out', () => {
      setup(null);

      http.get(`${API}/public/stats`).subscribe();

      const req = backend.expectOne(`${API}/public/stats`);
      expect(req.request.headers.has('Authorization')).toBe(false);
      req.flush({});
    });
  });

  describe('401 handling', () => {
    it('renews the session once and replays the request with the new token', () => {
      setup(TEST_TOKEN, 'renewed-token');
      let body: unknown;

      http.get(`${API}/profile`).subscribe((b) => (body = b));
      backend.expectOne(`${API}/profile`).flush({}, { status: 401, statusText: 'Unauthorized' });
      const retry = backend.expectOne(`${API}/profile`);
      expect(retry.request.headers.get('Authorization')).toBe('Bearer renewed-token');
      retry.flush({ ok: true });

      expect(body).toEqual({ ok: true });
      expect(auth.restoreSession).toHaveBeenCalledTimes(1);
      expect(auth.handleUnauthorized).not.toHaveBeenCalled();
    });

    it('ends the session when the replayed request is still unauthorized', () => {
      setup(TEST_TOKEN, 'renewed-token');

      http.get(`${API}/profile`).subscribe({ error: () => undefined });
      backend.expectOne(`${API}/profile`).flush({}, { status: 401, statusText: 'Unauthorized' });
      backend.expectOne(`${API}/profile`).flush({}, { status: 401, statusText: 'Unauthorized' });

      expect(auth.restoreSession).toHaveBeenCalledTimes(1);
      expect(auth.handleUnauthorized).toHaveBeenCalledTimes(1);
    });

    it.each(['/refresh', '/logout'])(
      'never tries to refresh when %s itself returns 401',
      (path) => {
        setup(TEST_TOKEN, 'renewed-token');

        http.post(`${API}${path}`, null).subscribe({ error: () => undefined });
        backend.expectOne(`${API}${path}`).flush({}, { status: 401, statusText: 'Unauthorized' });

        expect(auth.restoreSession).not.toHaveBeenCalled();
        expect(auth.handleUnauthorized).not.toHaveBeenCalled();
      },
    );

    it('ends the session when an authenticated API call returns 401', () => {
      setup(TEST_TOKEN);

      http.get(`${API}/profile`).subscribe({ error: () => undefined });
      backend.expectOne(`${API}/profile`).flush({}, { status: 401, statusText: 'Unauthorized' });

      expect(auth.handleUnauthorized).toHaveBeenCalledTimes(1);
    });

    it.each(['/login', '/admin/login', '/member/login'])(
      'does not log out or redirect when %s itself returns 401 (wrong password)',
      (path) => {
        setup(null);
        let status: number | undefined;

        http
          .post(`${API}${path}`, {})
          .subscribe({ error: (e: { status: number }) => (status = e.status) });
        backend.expectOne(`${API}${path}`).flush({}, { status: 401, statusText: 'Unauthorized' });

        expect(auth.handleUnauthorized).not.toHaveBeenCalled();
        expect(status).toBe(401);
      },
    );

    it('treats a login URL with a query string as a login (no logout on 401)', () => {
      setup(null);

      http.post(`${API}/login?next=%2Fhome`, {}).subscribe({ error: () => undefined });
      backend
        .expectOne(`${API}/login?next=%2Fhome`)
        .flush({}, { status: 401, statusText: 'Unauthorized' });

      expect(auth.handleUnauthorized).not.toHaveBeenCalled();
    });

    it('ends the session when a same-origin relative call returns 401', () => {
      setup(TEST_TOKEN);

      http.get('/data/x').subscribe({ error: () => undefined });
      backend.expectOne('/data/x').flush({}, { status: 401, statusText: 'Unauthorized' });

      expect(auth.handleUnauthorized).toHaveBeenCalledTimes(1);
    });

    it('does not end the session on a network error (status 0)', () => {
      setup(TEST_TOKEN);
      let status: number | undefined;

      http
        .get(`${API}/profile`)
        .subscribe({ error: (e: { status: number }) => (status = e.status) });
      backend.expectOne(`${API}/profile`).error(new ProgressEvent('error'));

      expect(status).toBe(0);
      expect(auth.handleUnauthorized).not.toHaveBeenCalled();
    });

    it('does not end the session when a third-party origin returns 401', () => {
      setup(TEST_TOKEN);

      http.get(THIRD_PARTY, { responseType: 'blob' }).subscribe({ error: () => undefined });
      backend.expectOne(THIRD_PARTY).flush(new Blob(), { status: 401, statusText: 'Unauthorized' });

      expect(auth.handleUnauthorized).not.toHaveBeenCalled();
    });

    it('re-throws the original error so callers can still show a message', () => {
      setup(TEST_TOKEN);
      let status: number | undefined;

      http
        .get(`${API}/profile`)
        .subscribe({ error: (e: { status: number }) => (status = e.status) });
      backend.expectOne(`${API}/profile`).flush({}, { status: 403, statusText: 'Forbidden' });

      expect(status).toBe(403);
      expect(auth.handleUnauthorized).not.toHaveBeenCalled();
    });
  });
});
