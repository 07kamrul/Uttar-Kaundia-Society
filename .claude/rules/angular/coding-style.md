---
paths:
  - "frontend/src/**/*.ts"
  - "frontend/src/**/*.html"
  - "frontend/src/**/*.scss"
---
# Angular Coding Style

> This file extends [common/coding-style.md](../common/coding-style.md) with Angular specific content.

## Version Awareness

This app is Angular **22.1** (`frontend/package.json`), standalone components only (no
NgModules), CSR only (no SSR). After changing Angular code run `npm run build` (`ng build`).

## File Naming

Follow Angular CLI conventions — one artifact per file:

- `profile.component.ts` + `.html` + `.scss` + `.spec.ts` (e.g. `features/member/pages/profile/`)
- `finance.service.ts`, `auth.guard.ts`, `cache.interceptor.ts`
- Feature-first: `src/app/features/<area>/` (`auth`, `home`, `dashboard`, `member`,
  `management`, `public-registration`, `public-pages`, `public-shell`, …); app-wide code in
  `src/app/core/`, reusable UI in `src/app/shared/`
- Generate with the CLI: `ng generate component features/member/pages/<name>`

## Components

Prefer standalone components (v17+ default). Use `OnPush` change detection on all new components.

```typescript
@Component({
  selector: 'app-user-card',
  standalone: true,
  imports: [RouterModule],
  templateUrl: './user-card.component.html',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class UserCardComponent {
  user = input.required<User>();
  select = output<string>();
}
```

## Dependency Injection

Use `inject()` over constructor injection. Keep constructors empty or remove them entirely.

```typescript
// CORRECT
@Injectable({ providedIn: 'root' })
export class UserService {
  private http = inject(HttpClient);
  private router = inject(Router);
}

// WRONG: Constructor injection is verbose and harder to tree-shake
constructor(private http: HttpClient, private router: Router) {}
```

Use `InjectionToken` for non-class dependencies:

```typescript
const API_URL = new InjectionToken<string>('API_URL');

// Provide:
{ provide: API_URL, useValue: 'https://api.example.com' }

// Consume:
private apiUrl = inject(API_URL);
```

## Signals

### Core Primitives

```typescript
count = signal(0);
doubled = computed(() => this.count() * 2);

increment() {
  this.count.update(n => n + 1);
}
```

### `linkedSignal` — Writable Derived State

Use `linkedSignal` when a signal must reset or adapt when a source changes, but also be independently writable:

```typescript
selectedOption = linkedSignal(() => this.options()[0]);
// Resets to first option when options changes, but user can override
```

### Async data

`resource()` / `httpResource()` are not used in this app. Load data through the area
service (Observable), subscribe in the component, write results into signals, and clean up
with `takeUntilDestroyed(this.destroyRef)`. Follow that pattern unless the user asks to
adopt `resource()`.

### `effect` Usage

Use `effect()` only for side effects that must react to signal changes (logging, third-party DOM manipulation). Never use effects to synchronize signals — use `computed` or `linkedSignal` instead. For DOM work after render, use `afterRenderEffect`.

```typescript
// CORRECT: Side effect
effect(() => console.log('User changed:', this.user()));

// WRONG: Use computed instead
effect(() => { this.fullName.set(`${this.first()} ${this.last()}`); });
```

## Templates

Use v17+ block syntax. Always provide `track` in `@for`:

```html
@for (item of items(); track item.id) {
  <app-item [item]="item" />
}

@if (isLoading()) {
  <app-spinner />
} @else if (error()) {
  <app-error [message]="error()" />
} @else {
  <app-content [data]="data()" />
}
```

No logic in templates beyond simple conditionals — move to component methods or pipes.

## Forms

Signal Forms are not used. Match the existing approach:

- **Reactive Forms** (`FormBuilder`, `Validators`) for registration, payments, admin
  editors and anything with validation — plus the shared helpers in
  `core/utils/bd-input.ts` and `fieldErrorKey()` from `core/errors/user-error.ts`.
- **`ngModel`** only for simple filters/toggles (already used that way in list pages).

```typescript
export class LoginPageComponent {
  private readonly fb = inject(FormBuilder);

  readonly form = this.fb.nonNullable.group({
    identifier: ['', Validators.required],
    password: ['', [Validators.required, Validators.minLength(8)]],
  });
}
```

## Inputs / outputs

New code uses `input()` / `input.required()` / `output()`. Existing `@Input()`/`@Output()`
components are fine — don't migrate them as a drive-by change.

## i18n

`@ngx-translate/core`. Every user-visible string is a key in `public/i18n/bn.json` AND
`public/i18n/en.json` (Bangla is the default locale), rendered with the `translate` pipe
or `TranslateService.instant()`. Never hard-code Bangla or English text in templates/TS.

## Component Styles

Use component-level styles with `ViewEncapsulation.Emulated` (default). Avoid `ViewEncapsulation.None` unless building a design system that intentionally bleeds styles.

- Scope styles to the component — do not use global class names inside component stylesheets
- Use `:host` for host element styling
- Prefer CSS custom properties for themeable values

## Change Detection

- Default to `ChangeDetectionStrategy.OnPush` on all new components
- Signals and `async` pipe handle detection automatically — avoid `markForCheck()` and `detectChanges()`
- Never mutate `@Input()` objects in place when using OnPush
