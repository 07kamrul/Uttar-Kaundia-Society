---
paths:
  - "frontend/src/**/*.spec.ts"
  - "frontend/vitest-base.config.mjs"
---
# Angular Testing

> This file extends [common/testing.md](../common/testing.md) with Angular specific content.

## Test Runner

Vitest 4 through the Angular unit-test builder (`angular.json` → `test.options.runnerConfig`
→ `frontend/vitest-base.config.mjs`: `pool: 'forks'`, `isolate: true` — needed because some
specs `vi.mock('leaflet')`). Jest, Jasmine and Karma are not used: use `vi.fn()`,
`vi.spyOn()`, `vi.useFakeTimers()`, not `jasmine.createSpy`.

```bash
cd frontend
npm test                    # ng test
npx ng test --no-watch      # single run (CI)
npx ng test --coverage      # @vitest/coverage-v8
```

Specs live next to their source (`*.spec.ts`). Components that render translated text need
the translate service in the TestBed (`provideTranslateService(...)`), as ~80 existing specs do.

## TestBed Setup

For standalone components, import the component directly. Call `compileComponents()` for components with external templates.

```typescript
describe('UserCardComponent', () => {
  let fixture: ComponentFixture<UserCardComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [UserCardComponent],
    }).compileComponents();

    fixture = TestBed.createComponent(UserCardComponent);
  });
});
```

## Signal Inputs

Set signal-based inputs via `fixture.componentRef.setInput()`:

```typescript
fixture.componentRef.setInput('user', mockUser);
fixture.detectChanges();
```

## DOM queries

Angular CDK / Material harnesses are not available (CDK isn't installed). Query the
rendered DOM via `fixture.nativeElement` / `fixture.debugElement`, preferring roles,
labels and stable attributes over CSS classes.

## Router Testing

Use `RouterTestingHarness` for components that depend on the router:

```typescript
import { RouterTestingHarness } from '@angular/router/testing';

it('renders user on navigation', async () => {
  const harness = await RouterTestingHarness.create();
  const component = await harness.navigateByUrl('/users/1', UserDetailComponent);
  expect(component.userId()).toBe('1');
});
```

## Async Testing

`fakeAsync` is not used in this codebase. Use `vi.useFakeTimers()` /
`vi.advanceTimersByTime()` for timers and `await fixture.whenStable()` for async work.

## HTTP Testing

```typescript
import { provideHttpClientTesting } from '@angular/common/http/testing';
import { HttpTestingController } from '@angular/common/http/testing';

beforeEach(() => {
  TestBed.configureTestingModule({
    providers: [provideHttpClient(), provideHttpClientTesting()],
  });
  httpMock = TestBed.inject(HttpTestingController);
});

afterEach(() => httpMock.verify());
```

## Service Testing

Inject services directly without a component fixture:

```typescript
describe('UserService', () => {
  let service: UserService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    service = TestBed.inject(UserService);
  });
});
```

## What to Test

- **Services**: All public methods, error paths, HTTP interactions
- **Components**: Input/output bindings, rendered output for loading/empty/error/data states, user interactions
- **Pipes**: Pure transformation — plain unit tests, no TestBed needed
- **Guards**: Return values for allowed and denied states (see `core/guards/*.spec.ts`)

## E2E Testing

Playwright is the intended tool but is **not configured yet** — ask before scaffolding it.
Cypress is not used. When added, prefer role/label selectors (`getByRole`, `getByLabel`).

## Coverage

Target ≥80% for services and pipes. Components: test behaviour, not implementation details.

## Skill Reference

See skill: `angular-developer` for comprehensive testing patterns, harness usage, and async best practices.
