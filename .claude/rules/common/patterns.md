# Common Patterns

## Reuse first

Before writing something new, look for the existing helper in this repo (core services,
guards, interceptors, `app/core/*`, `lib/core/*`, shared widgets) and follow the pattern of
the nearest similar feature. Don't add new libraries without asking.

## Design Patterns

### Repository Pattern

Encapsulate data access behind a consistent interface:
- Define standard operations: findAll, findById, create, update, delete
- Concrete implementations handle storage details (database, API, file, etc.)
- Business logic depends on the abstract interface, not the storage mechanism
- Enables easy swapping of data sources and simplifies testing with mocks

### API Response Format

The backend's response schemas are **frozen public contracts** consumed unchanged by the
Angular and Flutter apps. Do not introduce a `{success, data, error, meta}` envelope or
reshape existing responses. Errors follow FastAPI's `detail` shape, with machine codes in
`detail.code` and field errors in `detail.errors`. Changes are additive only and must follow
the matching `docs/batch*-contract.md`.
