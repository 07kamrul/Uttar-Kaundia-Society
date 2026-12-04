---
paths:
  - "frontend/src/**/*.spec.ts"
---
# TypeScript Testing (frontend/)

> Extends [common/testing.md](../common/testing.md). Angular test patterns are in
> [angular/testing.md](../angular/testing.md).

## Unit / component tests

Vitest 4 via the Angular builder: `npm test` (`ng test`), config in
`frontend/vitest-base.config.mjs`, coverage via `@vitest/coverage-v8`.
Spec files sit next to the code they test (`*.spec.ts`). Jest, Karma and Jasmine are not used.

## E2E

Playwright is the intended E2E tool but is **not configured yet** — don't add Cypress, and
ask before scaffolding Playwright.
