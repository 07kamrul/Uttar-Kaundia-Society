---
paths:
  - "frontend/src/**/*.ts"
  - "frontend/src/**/*.html"
  - "frontend/src/**/*.scss"
---
# Angular Security

> This file extends [common/security.md](../common/security.md) with Angular specific content.

## XSS Prevention

Angular auto-sanitizes bound values. Never bypass the sanitizer on user-controlled input.

```typescript
// WRONG: Bypasses sanitization — XSS risk
this.safeHtml = this.sanitizer.bypassSecurityTrustHtml(userInput);

// CORRECT: Sanitize explicitly before trusting
this.safeHtml = this.sanitizer.sanitize(SecurityContext.HTML, userInput);
```

- Never use `bypassSecurityTrust*` without a documented, reviewed reason. The app's
  existing, reviewed uses are: `shared/icon/icon.component.ts` (static SVG icons), and
  preview iframes in `features/member/pages/profile/profile.component.ts` and
  `features/management/pages/submission-detail/submission-detail.component.ts`, which must
  first pass `isSafePreviewUrl()` (`shared/utils/safe-preview-url.ts`). Reuse that helper
  for any new preview URL.
- Avoid `[innerHTML]` with untrusted content — use text interpolation or a sanitizing pipe
- Never bind `[href]`/`[src]` to user input without validation
- Attachment URLs come from `toFileUrl()` (backend `/uploads` origin) — don't build them by hand

## HTTP Security

Use `HttpClient` exclusively — never raw `fetch()` or `XHR` unless no alternative exists.

```typescript
// WRONG: Bypasses interceptors (auth headers, error handling, logging)
const res = await fetch('/api/users');

// CORRECT
users$ = this.http.get<User[]>('/api/users');
```

- Attach auth tokens via interceptors — never hardcode in individual service calls
- Type and validate API responses — treat external data as `unknown` at the boundary
- Never log HTTP responses that may contain tokens, PII, or credentials

## Secret Management

The `environment` files hold only public config (`apiBaseUrl`, flags). This is a browser
bundle — nothing in it is secret. Never add API keys, credentials or tokens.

## Route Guards

Every authenticated or permission-restricted route has a guard from `core/guards/`. Never
rely on hiding UI elements alone.

```typescript
{ path: 'login', canMatch: [guestOnlyGuard], loadComponent: () => import('...') },
{ path: 'applicant', canActivate: [authGuard, roleGuard(['applicant'])], ... },
{ path: 'member', canActivate: [authGuard], children: [
  { path: '', canActivate: [permissionGuard(MEMBER_AREA_PERMISSIONS)], ... },
]},
```

Gate UI by permission keys via `RbacService`, never by comparing role strings in components.
The backend re-checks every permission — client guards are UX, not security.

## Content Security Policy

Configure CSP headers on the serving layer (deployment config — don't edit without asking). Avoid `unsafe-inline` in `script-src`. The app is CSR-only; there is no SSR.

## Agent Support

- Use **security-reviewer** skill for comprehensive security audits
