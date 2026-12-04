import { TestBed } from '@angular/core/testing';
import {
  provideRouter,
  Router,
  UrlTree,
  type ActivatedRouteSnapshot,
  type RouterStateSnapshot,
} from '@angular/router';
import { authGuard } from './auth.guard';
import {
  APPLICANT_CHANGE_PASSWORD,
  APPLICANT_HOME,
  AuthService,
  type UserRole,
} from '../services/auth.service';

interface FakeAuthOptions {
  role: UserRole;
  mustChangePassword: boolean;
}

function fakeAuth({ role, mustChangePassword }: FakeAuthOptions): AuthService {
  return {
    token: 'token',
    role,
    mustChangePassword,
  } as unknown as AuthService;
}

function runGuard(
  auth: AuthService,
  url: string,
  routePath?: string,
): { result: unknown; router: Router } {
  TestBed.configureTestingModule({
    providers: [provideRouter([]), { provide: AuthService, useValue: auth }],
  });
  const router = TestBed.inject(Router);
  const route = { routeConfig: routePath ? { path: routePath } : null } as ActivatedRouteSnapshot;
  const state = { url } as RouterStateSnapshot;
  const result = TestBed.runInInjectionContext(() => authGuard(route, state));
  return { result, router };
}

function redirectTarget(result: unknown, router: Router): string {
  expect(result).toBeInstanceOf(UrlTree);
  return router.serializeUrl(result as UrlTree);
}

describe('authGuard — forced password change and applicant area', () => {
  it('sends a member with a temporary password to /change-password', () => {
    // Arrange
    const auth = fakeAuth({ role: 'member', mustChangePassword: true });

    // Act
    const { result, router } = runGuard(auth, '/dashboard');

    // Assert
    expect(redirectTarget(result, router)).toBe('/change-password');
  });

  it('lets a member with a temporary password reach /change-password itself', () => {
    const auth = fakeAuth({ role: 'member', mustChangePassword: true });

    const { result } = runGuard(auth, '/change-password', 'change-password');

    expect(result).toBe(true);
  });

  it('does not block an admin-tier account that has a temporary password', () => {
    const auth = fakeAuth({ role: 'administrator', mustChangePassword: true });

    const { result } = runGuard(auth, '/dashboard');

    expect(result).toBe(true);
  });

  it('keeps an applicant inside the application area', () => {
    const auth = fakeAuth({ role: 'applicant', mustChangePassword: false });

    const { result, router } = runGuard(auth, '/dashboard');

    expect(redirectTarget(result, router)).toBe(APPLICANT_HOME);
  });

  it('lets an applicant open the application home and its sub-pages', () => {
    const auth = fakeAuth({ role: 'applicant', mustChangePassword: false });

    expect(runGuard(auth, `${APPLICANT_HOME}?tab=1`).result).toBe(true);
    TestBed.resetTestingModule();
    expect(runGuard(auth, `${APPLICANT_HOME}/edit`).result).toBe(true);
  });

  it('does not treat a lookalike prefix as the application area', () => {
    const auth = fakeAuth({ role: 'applicant', mustChangePassword: false });

    const { result, router } = runGuard(auth, `${APPLICANT_HOME}s`);

    expect(redirectTarget(result, router)).toBe(APPLICANT_HOME);
  });

  it('sends an applicant with a temporary password to the applicant change-password page', () => {
    const auth = fakeAuth({ role: 'applicant', mustChangePassword: true });

    const { result, router } = runGuard(auth, APPLICANT_HOME);

    expect(redirectTarget(result, router)).toBe(APPLICANT_CHANGE_PASSWORD);
  });

  it('lets an applicant with a temporary password open the applicant change-password page', () => {
    const auth = fakeAuth({ role: 'applicant', mustChangePassword: true });

    const { result } = runGuard(auth, APPLICANT_CHANGE_PASSWORD);

    expect(result).toBe(true);
  });
});
