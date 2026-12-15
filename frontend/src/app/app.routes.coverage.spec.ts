import { describe, expect, it } from 'vitest';
import type { Route, Routes } from '@angular/router';
import { routes } from './app.routes';

function walk(list: Routes, acc: Route[] = []): Route[] {
  for (const r of list) {
    acc.push(r);
    if (r.children) walk(r.children, acc);
  }
  return acc;
}

const all = walk(routes);

describe('app.routes lazy factories and redirects (coverage)', () => {
  it('resolves every loadComponent factory to a defined component', async () => {
    const loaders = all.filter((r) => typeof r.loadComponent === 'function');
    expect(loaders.length).toBeGreaterThan(40);
    for (const r of loaders) {
      const cmp = await (r.loadComponent as () => Promise<unknown>)();
      expect(cmp, `route ${r.path}`).toBeDefined();
      expect(typeof cmp).toBe('function');
    }
  }, 120_000);

  it('resolves the management loadChildren factory to a routes array', async () => {
    const lazy = all.filter((r) => typeof r.loadChildren === 'function');
    expect(lazy.length).toBe(1);
    const children = await (lazy[0].loadChildren as () => Promise<unknown>)();
    expect(Array.isArray(children)).toBe(true);
    expect((children as Routes).length).toBeGreaterThan(0);
  }, 60_000);

  it('redirects legacy picnic-payment and fees paths to other-fees', () => {
    const call = (path: string) => {
      const r = all.find((x) => x.path === path);
      expect(typeof r?.redirectTo).toBe('function');
      return (r!.redirectTo as (...a: unknown[]) => string)({} as never);
    };
    expect(call('picnic-payment')).toBe('/other-fees?type=picnic');
    expect(call('fees')).toBe('/other-fees');
  });

  it('declares guard factory results as functions on guarded routes', () => {
    for (const r of all) {
      for (const g of [...(r.canActivate ?? []), ...(r.canMatch ?? [])]) {
        expect(typeof g, `guard on ${r.path}`).toBe('function');
      }
    }
    expect(routes.at(-1)).toEqual({ path: '**', redirectTo: '' });
  });
});
