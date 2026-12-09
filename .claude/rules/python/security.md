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

- JWT access + refresh; passwords hashed with bcrypt (`app/core/security.py`). The web app's
  refresh token is an HttpOnly cookie (`app/core/session_cookie.py`, `POST /api/refresh`);
  any new endpoint that issues tokens must call `set_refresh_cookie` and return
  `for_client(request, tokens)` so web clients never get the refresh token in JSON.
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
Document uploads are encrypted at rest by `save_upload_file`: serve them with
`upload_file_response()` / read them with `read_upload_bytes()` (`app/services/storage.py`),
never `FileResponse` or `Path.read_bytes()`, which would return ciphertext.

## Personal data at rest

Identity/address columns on `Member` use `EncryptedString` (`app/core/crypto.py`, key
`FIELD_ENCRYPTION_KEY`). Use it for new personal-data columns. Encrypted columns cannot be
compared or searched in SQL: add a blind-index column (`blind_index()`, like `nid_hash`)
for exact-match lookups, and keep searchable operational fields (mobile, email) plaintext.

## Scanning

```bash
cd backend && bandit -r app
```
