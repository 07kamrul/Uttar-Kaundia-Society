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

Access/refresh JWTs are attached by `src/app/core/interceptors/auth.interceptor.ts`. Don't
add `Authorization` headers manually in services, and never log tokens.

## Agent support

Use the **security-reviewer** agent for auth, payment, upload or user-input changes.
