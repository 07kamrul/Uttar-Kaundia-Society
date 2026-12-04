---
paths:
  - "backend/**/*.py"
---
# Python Patterns (backend/)

> Extends [common/patterns.md](../common/patterns.md). FastAPI-specific rules are in
> [fastapi.md](fastapi.md).

## Layers

| Layer | Location | Responsibility |
|---|---|---|
| Routes | `app/api/routes/<area>.py` | HTTP only: parse, `Depends`, call service, return schema |
| Services | `app/services/<area>.py` | Business logic, queries, transactions |
| Models | `app/models/` | SQLAlchemy 2 declarative models |
| Schemas | `app/schemas/` | Pydantic v2 request/response models |
| Core | `app/core/` | config, deps, permissions, cache, rate limit, security, feature flags |

There is no generic repository layer — services query with SQLAlchemy 2 `select()` on the
`AsyncSession` they receive. Follow the existing service in the area you touch.

## Queries

- Async SQLAlchemy 2.x only: `await db.execute(select(...))`, `.scalars()`,
  `.scalar_one_or_none()`.
- Avoid N+1: `selectinload` / `joinedload` or a single join (guarded by tests such as
  `tests/test_fee_types_query_count.py`).
- Paginate list endpoints; never return unbounded tables.

## Caching

Read caches live in `app/core/cache.py` (`get_or_load`, `cached_response`, `invalidate`).
Every table backing a cached read must appear in `TABLE_DEPENDENCIES`, or writes won't
invalidate it and users see stale data. See `CACHE_INTEGRATION.md`.

## Feature flags

Check flags with `is_enabled(db, "<key>")` from `app/core/feature_flags.py`. Disabled
features return the `FEATURE_DISABLED` code the frontend already maps.
