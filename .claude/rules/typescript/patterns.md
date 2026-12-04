---
paths:
  - "frontend/src/**/*.ts"
  - "frontend/*.config.*"
  - "frontend/*.mjs"
---
# TypeScript Patterns (frontend/)

> Extends [common/patterns.md](../common/patterns.md). Angular-specific patterns live in
> [angular/patterns.md](../angular/patterns.md).

## API shapes are frozen

Response schemas are defined by the FastAPI backend and are frozen. Do NOT introduce a
`{ success, data, error, meta }` envelope. Type responses with the interfaces in
`src/app/core/models/` and errors via `HttpErrorResponse` + `core/errors/user-error.ts`
(FastAPI puts errors in `detail`, machine codes in `detail.code`).

## Data access lives in services

There is no generic `Repository<T>`. Each area has an `@Injectable({ providedIn: 'root' })`
service in `src/app/core/services/` that wraps `HttpClient` and builds URLs from
`environment.apiBaseUrl`. Components never call `HttpClient` directly.

```typescript
@Injectable({ providedIn: 'root' })
export class FinanceService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiBaseUrl}/finance`;

  summary(): Observable<FinanceSummary> {
    return this.http.get<FinanceSummary>(`${this.base}/summary`);
  }
}
```

## Immutable updates

Use spreads / `map` / `filter` and `signal.update(prev => ...)`; never mutate arrays or
objects held in signals or `@Input`s.

## Not used here

React hooks (`useState`, `useEffect`, custom `useX`), Zod, NgRx.
