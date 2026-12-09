import { Injectable, inject, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Router } from '@angular/router';
import { Observable, catchError, finalize, map, of, shareReplay, switchMap, tap } from 'rxjs';
import { environment } from '../../../environments/environment';
import { MemberService, type SessionTokens } from './member.service';
import { MediaTokenService } from './media-token.service';
import { CSRF_HEADERS } from './session-headers';
import { LandDataService } from './land-data.service';
import { clearHttpCache } from '../interceptors/cache.interceptor';

export type UserRole =
  | 'super_admin'
  | 'executive_committee'
  | 'administrator'
  | 'member'
  | 'applicant';

/**
 * Rejected applicant's limited area: their application, corrections and
 * password only. Every other authenticated route redirects here.
 */
export const APPLICANT_HOME = '/application';
export const APPLICANT_CHANGE_PASSWORD = '/application/change-password';

export type LandingTier = 'super_admin' | 'management' | 'member';

// Mirrors backend/app/core/permissions.py ROLE_DEFAULT_PERMISSIONS: these keys
// exist only in the Super Admin's full-catalog tuple, so holding any of them
// is a permission-based (not role-name) way to detect Super Admin tier.
export const SUPER_ADMIN_AREA_PERMISSIONS = ['manage_users', 'manage_roles', 'view_audit_log'];

// The single shared gate for everything fee-settings related (Fee Settings
// page/menu, "Go to Fee Settings" on the picnic payment page). Super Admin's
// full permission catalog includes it, so no role-name checks are needed.
export const FEE_MANAGER_PERMISSION = 'manage_fee_settings';

// The one shared gate for the member payment page (Picnic Fee): only roles
// that pay as members see it - in the sidebar, the route guard, and the
// backend's member payment endpoints (which 403 fee managers, see
// backend/app/api/routes/member.py). Management-tier roles configure fees in
// Fee Settings and review all payments under Picnic Payments instead.
export const MEMBER_PAYMENT_ROLES: readonly UserRole[] = ['member'];

// Union of EXECUTIVE_COMMITTEE + ADMINISTRATOR default tuples - holding any
// of these means "management tier or above" for area-guard/landing purposes.
export const MANAGEMENT_AREA_PERMISSIONS = [
  'member.view_all',
  'member.manage',
  'property.view_all',
  'property.review',
  'membership.review',
  'approve_membership',
  'complaint.view_all',
  'complaint.review',
  'manage_notices',
  'report.view',
  'manage_fee_settings',
  'manage_system_config',
  'member.register',
  'member.verify',
  'document.verify',
  'complaint.view_assigned',
  'complaint.process',
  'report.view_operational',
  'boundary.review',
  'manage_costs',
  'manage_finance',
  'manage_roadmap',
];

interface TokenResponse {
  access_token: string;
  refresh_token: string;
  must_change_password?: boolean;
  role: UserRole;
  permissions?: string[];
}

/**
 * Keys older app versions kept the session in. Tokens now live only in memory
 * (the refresh token is an HttpOnly cookie the page cannot read), so any copy
 * left in storage is wiped on startup where XSS could otherwise steal it.
 */
const LEGACY_SESSION_KEYS = [
  'krmf_access_token',
  'krmf_refresh_token',
  'krmf_role',
  'krmf_permissions',
  'krmf_must_change_password',
];


function purgeLegacySession(): void {
  try {
    LEGACY_SESSION_KEYS.forEach((key) => localStorage.removeItem(key));
  } catch {
    // Storage unavailable (private mode): nothing could have been stored either.
  }
}

@Injectable({ providedIn: 'root' })
export class AuthService {
  private accessToken = signal<string | null>(null);
  private roleValue = signal<UserRole | null>(null);
  private permissionsValue = signal<string[]>([]);
  private mustChangePasswordValue = signal<boolean>(false);

  readonly isAuthenticated = signal<boolean>(false);

  /** In-flight refresh, shared so parallel 401s trigger a single /refresh call. */
  private pendingRefresh: Observable<boolean> | null = null;

  private readonly mediaToken = inject(MediaTokenService);
  private readonly landData = inject(LandDataService);

  constructor(
    private http: HttpClient,
    private router: Router,
    private memberService: MemberService,
  ) {
    purgeLegacySession();
  }

  get token(): string | null {
    return this.accessToken();
  }

  get role(): UserRole | null {
    return this.roleValue();
  }

  get permissions(): string[] {
    return this.permissionsValue();
  }

  get mustChangePassword(): boolean {
    return this.mustChangePasswordValue();
  }

  landingTier(): LandingTier {
    if (this.hasAnyPermission(SUPER_ADMIN_AREA_PERMISSIONS)) return 'super_admin';
    if (this.hasAnyPermission(MANAGEMENT_AREA_PERMISSIONS)) return 'management';
    return 'member';
  }

  hasPermission(permissionKey: string): boolean {
    return this.permissionsValue().includes(permissionKey);
  }

  hasAnyPermission(permissionKeys: string[]): boolean {
    return permissionKeys.some((key) => this.hasPermission(key));
  }

  get isApplicant(): boolean {
    return this.roleValue() === 'applicant';
  }

  /** Where to land right after sign-in or a password change. */
  homeUrl(): string {
    return this.isApplicant ? APPLICANT_HOME : '/dashboard';
  }

  canPayAsMember(): boolean {
    const role = this.roleValue();
    return role !== null && MEMBER_PAYMENT_ROLES.includes(role);
  }

  login(identifier: string, password: string): Observable<TokenResponse> {
    return this.http
      .post<TokenResponse>(
        `${environment.apiBaseUrl}/login`,
        { identifier, password },
        // CSRF header marks this as the web app: the API then keeps the refresh
        // token out of the JSON body and sets only the HttpOnly cookie.
        { withCredentials: true, headers: CSRF_HEADERS },
      )
      .pipe(
        tap((res) => this.storeSession(res, res.role)),
        // File URLs are built from the media token; have it before any page renders.
        switchMap((res) => this.mediaToken.start().pipe(map(() => res))),
      );
  }

  /**
   * Renew the session from the HttpOnly refresh cookie (page load, or after a
   * 401). Emits true when a session was restored, false otherwise; never errors.
   */
  restoreSession(): Observable<boolean> {
    if (!this.pendingRefresh) {
      this.pendingRefresh = this.http
        .post<TokenResponse>(`${environment.apiBaseUrl}/refresh`, null, {
          withCredentials: true,
          headers: CSRF_HEADERS,
        })
        .pipe(
          tap((res) => this.storeSession(res, res.role)),
          switchMap(() => this.mediaToken.start().pipe(map(() => true))),
          catchError(() => of(false)),
          finalize(() => (this.pendingRefresh = null)),
          shareReplay(1),
        );
    }
    return this.pendingRefresh;
  }

  requestPasswordReset(identifier: string): Observable<void> {
    return this.http.post<void>(`${environment.apiBaseUrl}/forgot-password`, { identifier });
  }

  resetPassword(token: string, newPassword: string): Observable<void> {
    return this.http.post<void>(`${environment.apiBaseUrl}/reset-password`, {
      token,
      new_password: newPassword,
    });
  }

  private storeSession(res: TokenResponse, role: UserRole): void {
    const permissions = res.permissions ?? [];
    this.memberService.clearProfileCache();
    // The refresh token is deliberately dropped: the browser holds it as an
    // HttpOnly cookie, so page script never keeps a long-lived credential.
    this.accessToken.set(res.access_token);
    this.roleValue.set(role);
    this.permissionsValue.set(permissions);
    this.isAuthenticated.set(true);
    this.mustChangePasswordValue.set(res.must_change_password === true);
  }

  logout(): void {
    const wasSignedIn = this.isAuthenticated();
    this.clearLocalSession();
    if (wasSignedIn) {
      // Expire the HttpOnly refresh cookie; only the server can clear it.
      this.http
        .post(`${environment.apiBaseUrl}/logout`, null, {
          withCredentials: true,
          headers: CSRF_HEADERS,
        })
        .subscribe({ error: () => undefined });
    }
  }

  private clearLocalSession(): void {
    clearHttpCache();
    this.memberService.clearProfileCache();
    this.landData.clearCache();
    this.mediaToken.clear();
    this.accessToken.set(null);
    this.roleValue.set(null);
    this.permissionsValue.set([]);
    this.isAuthenticated.set(false);
    this.mustChangePasswordValue.set(false);
  }

  /**
   * Called after the user successfully sets a new password, unlocking the app.
   * The backend revoked the old tokens, so adopt the fresh pair it returned.
   */
  markPasswordChanged(tokens?: SessionTokens): void {
    if (tokens) {
      this.accessToken.set(tokens.access_token);
    }
    this.mustChangePasswordValue.set(false);
  }

  handleUnauthorized(): void {
    this.logout();
    this.router.navigate(['/login']);
  }
}
