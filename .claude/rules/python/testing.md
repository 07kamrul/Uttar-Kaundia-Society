---
paths:
  - "backend/tests/**/*.py"
  - "backend/pytest.ini"
---
# Python Testing (backend/)

> Extends [common/testing.md](../common/testing.md).

## Setup

- pytest with `asyncio_mode = auto` (`backend/pytest.ini`); async tests need no decorator.
- Tests live flat in `backend/tests/test_<area>.py`, mirroring route/service modules.
- Runs on SQLite (`aiosqlite`) — never point tests at a real database.

## Fixtures (`tests/conftest.py`) — reuse, don't re-create

- `db_session` — fresh async session; `client` — `httpx.AsyncClient` over `ASGITransport(app)`
- `admin_user` and other actor fixtures; `set_flag(db_session, key, enabled)` for feature flags
- Autouse fixtures already clear permission/read caches, reset auth rate limits and stub
  admin notification email.

## Markers

```python
@pytest.mark.unit          # fast, isolated function/class
@pytest.mark.integration   # through HTTP or the database
```

## Style

Arrange-Act-Assert; descriptive names (`test_reset_password_rejects_common_password`).
Assert the status code AND the `detail` / `detail.code` the frontend depends on.

## Commands

```bash
cd backend
pytest                                         # all
pytest tests/test_cache.py -k "name"           # one test
pytest -m unit                                 # by marker
pytest --cov=app --cov-report=term-missing     # coverage (target 80%+)
```
