---
paths:
  - "frontend/src/**/*.ts"
  - "frontend/src/**/*.html"
  - "frontend/src/**/*.scss"
---
# Angular Patterns

> This file extends [common/patterns.md](../common/patterns.md) with Angular specific content.

## Smart / Dumb Component Split

Smart (container) components own data fetching and state. Dumb (presentational) components receive inputs and emit outputs only — no service injection.

```typescript
// Smart — owns data
@Component({ standalone: true, changeDetection: ChangeDetectionStrategy.OnPush })
export class UserPageComponent {
  private userService = inject(UserService);
  user = toSignal(this.userService.getUser(this.userId));
}
```

```html
<!-- Dumb — pure presentation -->
<app-user-card [user]="user()" (select)="onSelect($event)" />
```

## Service Layer

Services in `src/app/core/services/` own all data access. Components never inject
`HttpClient`. URLs are built from `environment.apiBaseUrl`.

```typescript
@Injectable({ providedIn: 'root' })
export class FinanceService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiBaseUrl}/finance`;

  list(): Observable<FinanceTransaction[]> {
    return this.http.get<FinanceTransaction[]>(this.base);
  }
}
```

## Loading data in components

```typescript
export class FinancePageComponent {
  private readonly finance = inject(FinanceService);
  private readonly destroyRef = inject(DestroyRef);

  readonly rows = signal<FinanceTransaction[]>([]);
  readonly loading = signal(true);
  readonly errorKey = signal<string | null>(null);

  constructor() {
    this.finance.list().pipe(takeUntilDestroyed(this.destroyRef)).subscribe({
      next: (rows) => { this.rows.set(rows); this.loading.set(false); },
      error: (err: unknown) => { this.errorKey.set(toUserMessageKey(err)); this.loading.set(false); },
    });
  }
}
```

Every async view has loading, empty, error (with retry) and data states.

## Signal State Patterns

```typescript
// Local mutable state
count = signal(0);

// Derived (never duplicated)
doubled = computed(() => this.count() * 2);

// Writable derived state that resets with source
selectedItem = linkedSignal(() => this.items()[0]);

// Bridge Observable to signal
users = toSignal(this.userService.getUsers(), { initialValue: [] });
```

Never store derived values in separate signals — use `computed`. Never use `effect` to sync signals — use `computed` or `linkedSignal`.

## Subscription Cleanup

Use `takeUntilDestroyed()` for all manual subscriptions. Never use manual `ngOnDestroy` + `Subject` + `takeUntil` on new code.

```typescript
export class UserComponent {
  private destroyRef = inject(DestroyRef);

  ngOnInit() {
    this.userService.updates$
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe(update => this.handleUpdate(update));
  }
}
```

## Routing

### Route Definition

```typescript
// app.routes.ts
export const routes: Routes = [
  { path: '', component: HomeComponent },
  {
    path: 'admin',
    canMatch: [authGuard],           // CanMatch prevents loading the chunk at all
    loadChildren: () => import('./admin/admin.routes').then(m => m.ADMIN_ROUTES),
  },
  {
    path: 'users/:id',
    resolve: { user: userResolver },
    component: UserDetailComponent,
  },
];
```

- Use `canMatch` over `canActivate` when the route module should not load for unauthorized users
- Lazy-load all feature modules with `loadChildren`
- Pre-fetch data with `resolve` to avoid loading states in components

### Functional Guards

```typescript
export const authGuard: CanActivateFn = () => {
  const auth = inject(AuthService);
  return auth.isAuthenticated()
    ? true
    : inject(Router).createUrlTree(['/login']);
};
```

### Guards

Use the existing guards in `src/app/core/guards/`: `authGuard`, `guestOnlyGuard`,
`permissionGuard([...keys])`, `roleGuard([...roles])`. Permission checks go through these
and `RbacService` — never ad-hoc role-string comparisons in components. Route preloading is
handled by `SelectivePreloadingStrategy` (`core/routing/`). Resolvers and view transitions
are not used.

## Dependency Injection Patterns

### Scoped Providers

Provide services at component or route level when they should not be singletons:

```typescript
@Component({
  providers: [UserEditService],   // scoped to this component subtree
})
export class UserEditComponent {}
```

### `InjectionToken`

```typescript
export const CONFIG = new InjectionToken<AppConfig>('APP_CONFIG');

// In providers:
{ provide: CONFIG, useValue: appConfig }
{ provide: CONFIG, useFactory: () => loadConfig(), deps: [] }

// Consume:
private config = inject(CONFIG);
```

### `viewProviders` vs `providers`

- `providers`: Available to the component and all its content children
- `viewProviders`: Available only to the component's own view (not projected content)

## HTTP Interceptors

Registered in `app.config.ts`, in this order:

```typescript
provideHttpClient(withInterceptors([authInterceptor, cacheInterceptor, loaderInterceptor]))
```

- `authInterceptor` attaches the Bearer token — don't set `Authorization` by hand.
- `cacheInterceptor` caches authenticated GETs for 60s and clears on any write/logout.
  New write endpoints must go through `HttpClient` (so the cache clears); opt a GET out with
  the `NO_CACHE` context token, not by bypassing the interceptor.
- `loaderInterceptor` drives the global loader; use `SKIP_LOADER` / `LOADER_MODE` tokens.

## RxJS Operators

- `switchMap` — search, navigation (cancels previous)
- `mergeMap` — independent parallel requests
- `exhaustMap` — form submissions (ignores until complete)
- Always handle errors with `catchError` — never let streams die silently

```typescript
search$ = this.query$.pipe(
  debounceTime(300),
  distinctUntilChanged(),
  switchMap(q => this.service.search(q).pipe(catchError(() => of([])))),
);
```

## Forms

Reactive Forms for validated forms; `ngModel` for simple filters. See
[coding-style.md](coding-style.md#forms). Signal Forms are not used.

## Rendering

CSR only. No SSR, hydration or prerendering — don't add `@angular/ssr`.

## Accessibility

Angular CDK is not installed. Use semantic HTML, native controls, visible focus styles and
correct ARIA; follow `docs/batch*-contract.md` (perf/a11y batch) for the app's specific
requirements. Maps use Leaflet (+ geoman) — keep keyboard alternatives for map actions.

## Skill Reference

See skill: `angular-developer` for deep guidance on signals, forms, routing, DI, SSR, and accessibility patterns.
