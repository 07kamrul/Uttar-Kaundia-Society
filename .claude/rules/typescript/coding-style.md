---
paths:
  - "frontend/src/**/*.ts"
  - "frontend/*.config.*"
  - "frontend/*.mjs"
---
# TypeScript/JavaScript Coding Style

> This file extends [common/coding-style.md](../common/coding-style.md) with TypeScript/JavaScript specific content.

## Types and Interfaces

Use types to make public APIs, shared models, and component props explicit, readable, and reusable.

### Public APIs

- Add parameter and return types to exported functions, shared utilities, and public class methods
- Let TypeScript infer obvious local variable types
- Extract repeated inline object shapes into named types or interfaces

```typescript
// WRONG: Exported function without explicit types
export function formatUser(user) {
  return `${user.firstName} ${user.lastName}`
}

// CORRECT: Explicit types on public APIs
interface User {
  firstName: string
  lastName: string
}

export function formatUser(user: User): string {
  return `${user.firstName} ${user.lastName}`
}
```

### Interfaces vs. Type Aliases

- Use `interface` for object shapes that may be extended or implemented
- Use `type` for unions, intersections, tuples, mapped types, and utility types
- Prefer string literal unions over `enum` unless an `enum` is required for interoperability

```typescript
interface User {
  id: string
  email: string
}

type UserRole = 'admin' | 'member'
type UserWithRole = User & {
  role: UserRole
}
```

### Avoid `any`

- Avoid `any` in application code
- Use `unknown` for external or untrusted input, then narrow it safely
- Use generics when a value's type depends on the caller

```typescript
// WRONG: any removes type safety
function getErrorMessage(error: any) {
  return error.message
}

// CORRECT: unknown forces safe narrowing
function getErrorMessage(error: unknown): string {
  if (error instanceof Error) {
    return error.message
  }

  return 'Unexpected error'
}
```

## Immutability

Use spread operator for immutable updates:

```typescript
interface User {
  id: string
  name: string
}

// WRONG: Mutation
function updateUser(user: User, name: string): User {
  user.name = name // MUTATION!
  return user
}

// CORRECT: Immutability
function updateUser(user: Readonly<User>, name: string): User {
  return {
    ...user,
    name
  }
}
```

## Error Handling

HTTP errors from the FastAPI backend are turned into translated, user-facing messages with
the helpers in `src/app/core/errors/user-error.ts` — reuse them, don't parse
`HttpErrorResponse` by hand:

```typescript
import { toUserMessageKey } from '../../core/errors/user-error';

this.api.submit(payload).subscribe({
  next: (res) => this.result.set(res),
  error: (err: unknown) => this.errorKey.set(toUserMessageKey(err)), // i18n key, rendered via translate pipe
});
```

- `errorCodeOf(err)` reads the backend machine code (`detail.code`); new codes get their own
  i18n key (`bn.json` + `en.json`) and an entry in `KNOWN_DETAIL_CODES`.
- `fieldErrorKey(control.errors)` maps form-control errors to i18n keys.
- Narrow `unknown` errors; never `catch (e: any)`. Never swallow an error silently — show an
  error state (with retry where it makes sense).

## Input Validation

Zod is not in the stack. Validate user input with Angular Reactive Forms validators and the
shared Bangladesh-specific helpers in `src/app/core/utils/bd-input.ts`. The backend
(Pydantic) is the final authority; mirror its rules client-side for UX only.

## Formatting

Prettier (`frontend/.prettierrc`): `printWidth: 100`, `singleQuote: true`, Angular parser
for `*.html`. TypeScript is `~6.0` (`frontend/tsconfig.json`: `noImplicitReturns`,
`noPropertyAccessFromIndexSignature`, `strictInjectionParameters`, …). Avoid `any`; use
`unknown` and narrow.

## Console

- No `console.log` / `console.debug` in application code (currently zero — keep it that way).
- Surface failures to the user via error state; don't log-and-continue.
