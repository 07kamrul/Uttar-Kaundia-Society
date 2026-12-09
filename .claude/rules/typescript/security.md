---
paths:
  - "frontend/src/**/*.ts"
  - "frontend/*.config.*"
  - "frontend/*.mjs"
---
# TypeScript Security (frontend/)

> Extends [common/security.md](../common/security.md). Angular-specific rules are in
> [angular/security.md](../angular/security.md).

## No secrets in the browser bundle

This is a CSR-only SPA — everything compiled into it is public. The `environment` files
only hold non-secret config (e.g. `apiBaseUrl`). Never put API keys, SMTP credentials, JWT
secrets or tokens in frontend source; secrets belong to the backend.

## Auth tokens

The access token lives in memory only (`AuthService`); the refresh token is an HttpOnly
cookie the page cannot read. Never store tokens, roles or permissions in `localStorage` /
`sessionStorage`. The interceptor (`src/app/core/interceptors/auth.interceptor.ts`) attaches
the Bearer token and, on a 401, renews once via `AuthService.restoreSession()`. Session calls
send `CSRF_HEADERS` (`core/services/session-headers.ts`) with `withCredentials: true`.
Don't add `Authorization` headers manually in services, and never log tokens.

## Agent support

Use the **security-reviewer** agent for auth, payment, upload or user-input changes.
