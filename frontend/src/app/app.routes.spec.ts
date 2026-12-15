import { describe, expect, it } from 'vitest';
import type { Route } from '@angular/router';
import { routes } from './app.routes';
import { authGuard } from './core/guards/auth.guard';
import { guestOnlyGuard } from './core/guards/guest-only.guard';
import {
  MANAGEMENT_AREA_PERMISSIONS,
  MEMBER_PAYMENT_ROLES,
  SUPER_ADMIN_AREA_PERMISSIONS,
} from './core/services/auth.service';

/** The public shell hosts /login among its children; the authenticated
    shell is the root-path route canActivate-guarded by authGuard (the
    applicant area at /application is also authGuard-protected). */
function findLayouts(): { publicShell: Route; shell: Route } {
  const publicShell = routes.find((r) => r.children?.some((c) => c.path === 'login'));
  const shell = routes.find((r) => r.path === '' && (r.canActivate ?? []).includes(authGuard));
  if (!publicShell || !shell) throw new Error('layout routes not found');
  return { publicShell, shell };
}

const CONTENT_PATHS = ['notices', 'notices/:id', 'events', 'events/:id'];

function childPaths(list: Route[] | undefined): string[] {
  return (list ?? []).map((r) => r.path ?? '');
}

describe('published notices/events routing (public vs authenticated layout)', () => {
  it('declares the guest-only copy inside the public shell, guarded by guestOnlyGuard', () => {
    const { publicShell } = findLayouts();
    const guestBranch = publicShell.children?.find(
      (r) => r.path === '' && (r.canMatch ?? []).includes(guestOnlyGuard),
    );
    expect(guestBranch).toBeDefined();
    expect(childPaths(guestBranch?.children)).toEqual(CONTENT_PATHS);
  });

  it('declares the same paths as direct children of the authenticated shell', () => {
    const { shell } = findLayouts();
    const shellPaths = childPaths(shell.children);
    for (const path of CONTENT_PATHS) {
      expect(shellPaths).toContain(path);
    }
  });

  it('keeps the authenticated copy outside the member-area permission branch', () => {
    const { shell } = findLayouts();
    // The member-area branch is the guarded child that owns /profile; the
    // content routes must sit beside it, readable by every signed-in tier.
    const memberBranch = shell.children?.find((r) => childPaths(r.children).includes('profile'));
    expect(memberBranch).toBeDefined();
    const memberPaths = childPaths(memberBranch?.children);
    for (const path of CONTENT_PATHS) {
      expect(memberPaths).not.toContain(path);
    }
  });
});

describe('route config shape', () => {
  const publicShell = routes.find((r) => r.children?.some((c) => c.path === 'login'))!;
  const shell = routes.find((r) => r.path === '' && (r.canActivate ?? []).includes(authGuard))!;

  it('redirects unknown URLs to the home page', () => {
    const wildcard = routes.find((r) => r.path === '**');
    expect(wildcard?.redirectTo).toBe('');
  });

  it('keeps the applicant area guarded (auth + role) and lazy', () => {
    const applicant = routes.find((r) => r.path === 'application');
    expect(applicant?.canActivate?.length).toBe(2);
    expect(applicant?.canActivate).toContain(authGuard);
    expect(applicant?.loadComponent).toBeTypeOf('function');
    expect(childPaths(applicant?.children)).toEqual(['', 'edit', 'change-password']);
  });

  it('all public-shell child pages are lazy; published content is a guest-only group', () => {
    for (const child of publicShell.children ?? []) {
      if (child.children) {
        // Grouping route for published content: guests only, no component of its own.
        expect(child.canMatch).toContain(guestOnlyGuard);
        continue;
      }
      expect(child.loadComponent).toBeTypeOf('function');
    }
    const login = publicShell.children?.find((r) => r.path === 'login');
    expect(login?.loadComponent).toBeTypeOf('function');
    // Register/forgot/reset are also guest pages but need no extra guard here.
    expect(login?.canActivate).toBeUndefined();
  });

  it('gates the member area behind a permission guard', () => {
    const memberBranch = shell.children?.find((r) => childPaths(r.children).includes('profile'));
    expect(memberBranch?.canActivate?.length).toBe(1);
    expect(memberBranch?.canActivate?.[0]).toBeTypeOf('function');
  });

  it('gates payments to member payers only', () => {
    const memberBranch = shell.children?.find((r) => childPaths(r.children).includes('profile'));
    const payments = memberBranch?.children?.find((r) => r.path === 'payments');
    expect(payments?.canActivate?.length).toBe(1);
    expect(payments?.canActivate?.[0]).toBeTypeOf('function');
  });

  it('never preloads the heavy plot-map chunk and guards it', () => {
    const memberBranch = shell.children?.find((r) => childPaths(r.children).includes('profile'));
    const plotMap = memberBranch?.children?.find((r) => r.path === 'plot-map');
    expect(plotMap?.data).toEqual({ preload: false });
    expect(plotMap?.canActivate?.length).toBe(1);
  });

  it('loads the management routes as a lazy guarded group with the management permissions', () => {
    const management = shell.children?.find((r) => r.loadChildren !== undefined);
    expect(management?.canActivate?.length).toBe(1);
    expect(management?.canActivate?.[0]).toBeTypeOf('function');
    expect(management?.data).toEqual({ requiredPermissions: MANAGEMENT_AREA_PERMISSIONS });
    expect(management?.loadChildren).toBeTypeOf('function');
  });

  it('gates the super-admin area behind the super-admin permissions', () => {
    const superArea = shell.children?.find(
      (r) =>
        childPaths(r.children).includes('roles') || childPaths(r.children).includes('audit-log'),
    );
    expect(superArea?.canActivate?.length).toBe(1);
    expect(superArea?.data).toEqual({ requiredPermissions: SUPER_ADMIN_AREA_PERMISSIONS });
    const roles = superArea?.children?.find((r) => r.path === 'roles');
    expect(roles?.canActivate?.length).toBe(1);
    const auditLog = superArea?.children?.find((r) => r.path === 'audit-log');
    expect(auditLog?.canActivate?.length).toBe(1);
  });

  it('keeps every top-level route lazy except the wildcard redirect', () => {
    for (const route of routes) {
      if (route.path === '**') {
        expect(route.redirectTo).toBeDefined();
        continue;
      }
      expect(route.loadComponent ?? route.children ?? route.loadChildren).toBeDefined();
    }
  });

  it('declares dashboard, fund-transparency and roadmap outside both area guards', () => {
    const unguardedPaths = ['dashboard', 'fund-transparency', 'roadmap', 'resolution-book'];
    for (const path of unguardedPaths) {
      const route = shell.children?.find((r) => r.path === path);
      expect(route, path).toBeDefined();
      expect(route?.canActivate).toBeUndefined();
      expect(route?.loadComponent).toBeTypeOf('function');
    }
  });
});
