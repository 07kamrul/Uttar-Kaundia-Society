# Testing Requirements

## Minimum Test Coverage: 80%

Test Types (ALL required):
1. **Unit Tests** - Individual functions, utilities, components
2. **Integration Tests** - API endpoints, database operations
3. **E2E Tests** - Critical user flows. Playwright is the intended tool but is not configured
   yet — ask before scaffolding it.

## Test-Driven Development

MANDATORY workflow:
1. Write test first (RED)
2. Run test - it should FAIL
3. Write minimal implementation (GREEN)
4. Run test - it should PASS
5. Refactor (IMPROVE)
6. Verify coverage (80%+)

## Commands per area

| Area | Run | Coverage |
|---|---|---|
| `backend/` | `pytest` (markers `unit` / `integration`) | `pytest --cov=app --cov-report=term-missing` |
| `frontend/` | `npm test` (`ng test`, Vitest) | `npx ng test --coverage` |
| `mobile/` | `flutter test` (+ `flutter analyze` clean) | `flutter test --coverage` |

Tests never touch a real database: backend tests use SQLite via fixtures; frontend uses
`HttpTestingController`; mobile mocks `ApiClient` with `mocktail`.

## Troubleshooting Test Failures

1. Check test isolation (backend autouse fixtures clear caches/rate limits; frontend
   Vitest runs `pool: 'forks'`, `isolate: true`)
2. Verify mocks match the real contract (snake_case JSON from the backend)
3. Fix the implementation, not the test — unless the test is wrong

## Test Structure (AAA Pattern)

Prefer Arrange-Act-Assert structure for tests:

```typescript
test('calculates similarity correctly', () => {
  // Arrange
  const vector1 = [1, 0, 0]
  const vector2 = [0, 1, 0]

  // Act
  const similarity = calculateCosineSimilarity(vector1, vector2)

  // Assert
  expect(similarity).toBe(0)
})
```

### Test Naming

Use descriptive names that explain the behavior under test:

```typescript
test('returns empty array when no markets match query', () => {})
test('throws error when API key is missing', () => {})
test('falls back to substring search when Redis is unavailable', () => {})
```
