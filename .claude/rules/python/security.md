---
paths:
  - "backend/**/*.py"
---
# Python Security (backend/)

> Extends [common/security.md](../common/security.md).

## Secrets / config

Configuration is loaded by `pydantic-settings` (`Settings` in `app/core/config.py`, accessed
via `get_settings()`). Don't call `load_dotenv()` or read environment variables directly,
and never open, print or edit the backend's dotenv files (forbidden for AI agents — see
`AGENTS.md`). Add new settings as typed `Settings` fields and validate required ones at
startup.

## Auth & permissions

- JWT access + refresh; passwords hashed with bcrypt (`app/core/security.py`).
- Use the dependencies in `app/core/deps.py` (`get_current_admin`, `get_current_member`,
  `get_current_applicant`, …) and `require_permission("<key>")` /
  `require_member_permission("<key>")` from `app/core/permissions.py`. Never compare role
  strings inline in routes.
- After changing permission data, call `invalidate_permission_cache()`.

## Rate limiting

Auth and sensitive write endpoints use `SlidingWindowRateLimiter` (`app/core/rate_limit.py`),
as in `app/api/routes/auth.py`. Reuse it for new login/reset/OTP-style endpoints.

## Uploads

Files go under `uploads/`. Validate type and size server-side, generate server-side
filenames, and never build filesystem paths from user input (path traversal).

## Scanning

```bash
cd backend && bandit -r app
```
