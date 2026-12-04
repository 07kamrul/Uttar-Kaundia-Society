---
paths:
  - "backend/app/**/*.py"
---
# FastAPI Rules (backend/app/)

## Structure

- `create_app()` in `app/main.py` builds the app; keep `app = create_app()`.
- Routers in `app/api/routes/` stay thin; logic goes in `app/services/`.
- Separate request, update and response schemas in `app/schemas/`.
- DB sessions via `Depends(get_db)` (`app/db/session.py`); auth via `app/core/deps.py`.

## Async

- `async def` for every endpoint doing I/O; async SQLAlchemy (`AsyncSession`), `httpx`,
  `aiosmtplib`.
- No `requests`, sync sessions or blocking file/network calls in async routes.

## Dependency Injection

```python
@router.get("/finance/summary", response_model=FinanceSummaryOut)
async def finance_summary(
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("manage_finance")),
) -> FinanceSummaryOut:
    return await finance_service.summary(db)
```

Never create sessions or long-lived clients inside handlers.

## Errors

Raise `HTTPException` with a structured `detail` the frontend can map
(`frontend/src/app/core/errors/user-error.ts`):

```python
raise HTTPException(
    status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
    detail={"errors": {"new_password": issue.message}, "code": issue.code},
)
```

New machine codes must also be added to the frontend's `KNOWN_DETAIL_CODES` and both i18n
files, and to the Flutter error mapping.

## Schemas & contracts

- Response schemas are frozen public contracts (Angular and Flutter consume them
  unchanged). Additive changes only; read the matching `docs/batch*-contract.md` first.
- Never expose password hashes, tokens or internal auth state in responses.
- Use `response_model` and Pydantic field constraints instead of hand-written checks.

## Data changes

- New tables/columns: write an Alembic migration file in `alembic/versions/`; never run it.
- New tables that back cached reads: add them to `TABLE_DEPENDENCIES` in `app/core/cache.py`.

## Security

- CORS origins come from settings (`settings.cors_origins_list`); no wildcard with credentials.
- Rate-limit auth and sensitive writes with `SlidingWindowRateLimiter`.
- Redact credentials, cookies, authorization headers and tokens from logs.

## Testing

Use the `client` fixture (`httpx.AsyncClient` + `ASGITransport`). If you override a
dependency, override the exact callable used in `Depends` and clear
`app.dependency_overrides` afterwards.
