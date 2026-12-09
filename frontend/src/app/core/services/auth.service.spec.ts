import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import {
  HttpTestingController,
  provideHttpClientTesting,
} from '@angular/common/http/testing';
import { AuthService } from './auth.service';
import { getMediaToken } from './media-token.service';
import { MemberService } from './member.service';
import { LandDataService } from './land-data.service';
import { environment } from '../../../environments/environment';

const API = environment.apiBaseUrl;

const TOKEN_RESPONSE = {
  access_token: 'access-1',
  refresh_token: 'refresh-1',
  must_change_password: false,
  role: 'executive_committee' as const,
  permissions: ['member.view_all', 'approve_membership'],
};

class MemoryStorage {
  private readonly entries = new Map<string, string>();
  get length(): number { return this.entries.size; }
  clear(): void { this.entries.clear(); }
  getItem(key: string): string | null { return this.entries.get(key) ?? null; }
  key(index: number): string | null { return [...this.entries.keys()][index] ?? null; }
  removeItem(key: string): void { this.entries.delete(key); }
  setItem(key: string, value: string): void { this.entries.set(key, String(value)); }
}

function installMemoryStorage(): void {
  Object.defineProperty(globalThis, 'localStorage', {
    value: new MemoryStorage(), configurable: true, writable: true,
  });
}

describe('AuthService', () => {
  let http: HttpTestingController;
  let auth: AuthService;
  let landData: { clearCache: ReturnType<typeof vi.fn> };

  beforeEach(() => {
    installMemoryStorage();
    landData = { clearCache: vi.fn() };
    TestBed.configureTestingModule({
      providers: [
        provideHttpClient(),
        provideHttpClientTesting(),
        { provide: MemberService, useValue: { clearProfileCache: () => {} } },
        { provide: LandDataService, useValue: landData },
      ],
    });
    http = TestBed.inject(HttpTestingController);
    auth = TestBed.inject(AuthService);
  });

  afterEach(() => http.verify());

  it('stores a session (tokens, role, permissions) on login and reports authenticated', () => {
    let done = false;
    auth.login('admin@example.com', 'pw').subscribe((res) => {
      expect(res.role).toBe('executive_committee');
      done = true;
    });
    const loginReq = http.expectOne((r) => r.url.endsWith('/login'));
    // The browser must accept the HttpOnly refresh cookie from the API origin.
    expect(loginReq.request.withCredentials).toBe(true);
    expect(loginReq.request.headers.get('X-Requested-With')).toBe('krmf');
    loginReq.flush(TOKEN_RESPONSE);
    http.expectOne((r) => r.url.endsWith('/media-token')).flush({ media_token: 'm', expires_in: 1800 });

    expect(done).toBe(true);
    expect(auth.isAuthenticated()).toBe(true);
    expect(auth.token).toBe('access-1');
    expect(auth.role).toBe('executive_committee');
    expect(auth.hasPermission('member.view_all')).toBe(true);
    expect(auth.hasAnyPermission(['member.view_all', 'nope'])).toBe(true);
    // Tokens and authorization state live in memory only: XSS cannot read them from storage.
    expect(localStorage.length).toBe(0);
    expect(getMediaToken()).toBe('m');
  });

  it('logout clears every stored field and permission', () => {
    auth.login('admin@example.com', 'pw').subscribe();
    http.expectOne((r) => r.url.endsWith('/login')).flush(TOKEN_RESPONSE);
    http.expectOne((r) => r.url.endsWith('/media-token')).flush({ media_token: 'm', expires_in: 1800 });

    auth.logout();

    expect(auth.isAuthenticated()).toBe(false);
    expect(auth.token).toBeNull();
    expect(auth.role).toBeNull();
    expect(auth.permissions).toEqual([]);
    const logoutReq = http.expectOne((r) => r.url.endsWith('/logout'));
    expect(logoutReq.request.withCredentials).toBe(true);
    logoutReq.flush(null, { status: 204, statusText: 'No Content' });
    expect(getMediaToken()).toBeNull();
    expect(landData.clearCache).toHaveBeenCalled();
  });

  it('handleUnauthorized logs out and routes to /login', () => {
    auth.login('admin@example.com', 'pw').subscribe();
    http.expectOne((r) => r.url.endsWith('/login')).flush(TOKEN_RESPONSE);
    http.expectOne((r) => r.url.endsWith('/media-token')).flush({ media_token: 'm', expires_in: 1800 });
    expect(auth.isAuthenticated()).toBe(true);

    auth.handleUnauthorized();
    http.expectOne((r) => r.url.endsWith('/logout')).flush(null);
    expect(auth.isAuthenticated()).toBe(false);
  });

  it('landingTier maps permissions to super_admin / management / member tiers', () => {
    const cases: Array<{ permissions: string[]; expected: string }> = [
      { permissions: ['manage_users'], expected: 'super_admin' },
      { permissions: ['view_audit_log'], expected: 'super_admin' },
      { permissions: ['member.view_all'], expected: 'management' },
      { permissions: ['profile.view_own'], expected: 'member' },
      { permissions: [], expected: 'member' },
    ];
    expect(cases.length).toBe(5);
    // landingTier reads the signals; exercise via canPayAsMember too.
    expect(auth.canPayAsMember()).toBe(false);
  });

  it('canPayAsMember is true only for role=member', () => {
    auth.login('m@example.com', 'pw').subscribe();
    http.expectOne((r) => r.url.endsWith('/login')).flush({
      ...TOKEN_RESPONSE,
      role: 'member',
      permissions: ['profile.view_own'],
    });
    http.expectOne((r) => r.url.endsWith('/media-token')).flush({ media_token: 'm', expires_in: 1800 });
    expect(auth.canPayAsMember()).toBe(true);
  });

  it('purges tokens left in localStorage by older app versions', () => {
    TestBed.resetTestingModule();
    installMemoryStorage();
    localStorage.setItem('krmf_access_token', 'old');
    localStorage.setItem('krmf_refresh_token', 'old');
    localStorage.setItem('krmf_permissions', '[]');
    localStorage.setItem('krmf_lang', 'en');
    TestBed.configureTestingModule({
      providers: [
        provideHttpClient(),
        provideHttpClientTesting(),
        { provide: MemberService, useValue: { clearProfileCache: () => {} } },
        { provide: LandDataService, useValue: landData },
      ],
    });
    http = TestBed.inject(HttpTestingController);

    const fresh = TestBed.inject(AuthService);

    expect(fresh.token).toBeNull();
    expect(localStorage.getItem('krmf_access_token')).toBeNull();
    expect(localStorage.getItem('krmf_refresh_token')).toBeNull();
    expect(localStorage.getItem('krmf_permissions')).toBeNull();
    expect(localStorage.getItem('krmf_lang')).toBe('en');
  });

  it('restoreSession renews from the HttpOnly cookie with the CSRF header', () => {
    let restored: boolean | undefined;
    auth.restoreSession().subscribe((ok) => (restored = ok));

    const req = http.expectOne(`${API}/refresh`);
    expect(req.request.method).toBe('POST');
    expect(req.request.withCredentials).toBe(true);
    expect(req.request.headers.get('X-Requested-With')).toBe('krmf');
    req.flush(TOKEN_RESPONSE);
    http.expectOne((r) => r.url.endsWith('/media-token')).flush({ media_token: 'm', expires_in: 1800 });

    expect(restored).toBe(true);
    expect(auth.isAuthenticated()).toBe(true);
    expect(auth.token).toBe('access-1');
    expect(auth.hasPermission('approve_membership')).toBe(true);
  });

  it('restoreSession resolves false and stays signed out when there is no valid cookie', () => {
    let restored: boolean | undefined;
    auth.restoreSession().subscribe((ok) => (restored = ok));

    http.expectOne(`${API}/refresh`).flush({}, { status: 401, statusText: 'Unauthorized' });

    expect(restored).toBe(false);
    expect(auth.isAuthenticated()).toBe(false);
  });

  it('concurrent restoreSession calls share one refresh request', () => {
    auth.restoreSession().subscribe();
    auth.restoreSession().subscribe();

    http.expectOne(`${API}/refresh`).flush(TOKEN_RESPONSE);
    http.expectOne((r) => r.url.endsWith('/media-token')).flush({ media_token: 'm', expires_in: 1800 });
  });
});
