import { TestBed } from '@angular/core/testing';
import { Router, UrlTree, provideRouter } from '@angular/router';
import type { ActivatedRouteSnapshot, CanActivateFn, Route, RouterStateSnapshot } from '@angular/router';
import { describe, expect, it } from 'vitest';
import { AuthService } from './core/services/auth.service';
import { MANAGEMENT_ROUTES } from './management.routes';

const routes: Route[] = MANAGEMENT_ROUTES;

function runGuard(guard: CanActivateFn, token: string | null, granted: boolean) {
  TestBed.resetTestingModule();
  TestBed.configureTestingModule({
    providers: [
      provideRouter([]),
      { provide: AuthService, useValue: { token, hasAnyPermission: () => granted } },
    ],
  });
  const state = { url: '/admin/x' } as RouterStateSnapshot;
  return TestBed.runInInjectionContext(() => guard({} as ActivatedRouteSnapshot, state));
}

describe('management.routes (coverage)', () => {
  it('resolves every loadComponent factory to a component class', async () => {
    // Arrange
    const loaders = routes.filter((r) => typeof r.loadComponent === 'function');
    expect(loaders.length).toBeGreaterThan(20);

    // Act + Assert
    for (const r of loaders) {
      const cmp = await (r.loadComponent as () => Promise<unknown>)();
      expect(typeof cmp, `route ${r.path}`).toBe('function');
    }
  }, 180_000);

  it('resolves any loadChildren factory to a routes array', async () => {
    for (const r of routes.filter((x) => typeof x.loadChildren === 'function')) {
      const children = await (r.loadChildren as () => Promise<unknown>)();
      expect(Array.isArray(children)).toBe(true);
    }
  });

  it('redirects the legacy picnic-payments path to the picnic fee filter', () => {
    const r = routes.find((x) => x.path === 'picnic-payments');
    const target = (r!.redirectTo as (...a: unknown[]) => string)({} as never);
    expect(target).toBe('/fees-management?feeType=picnic');
  });

  it('guards every lazy route with a permission guard', () => {
    for (const r of routes.filter((x) => x.loadComponent)) {
      expect(r.canActivate?.length, `route ${r.path}`).toBeGreaterThan(0);
    }
  });

  it('allows access when the user holds a required permission', () => {
    for (const r of routes) {
      for (const g of r.canActivate ?? []) {
        expect(runGuard(g as CanActivateFn, 'tok', true)).toBe(true);
      }
    }
  });

  it('redirects to /403 when permission is missing and /login when signed out', () => {
    const guard = routes.find((x) => x.path === 'finance-management')!.canActivate![0] as CanActivateFn;

    const denied = runGuard(guard, 'tok', false) as UrlTree;
    const router = TestBed.inject(Router);
    expect(router.serializeUrl(denied)).toBe('/403');

    const anon = runGuard(guard, null, false) as UrlTree;
    expect(TestBed.inject(Router).serializeUrl(anon)).toBe('/login?returnUrl=%2Fadmin%2Fx');
  });
});
