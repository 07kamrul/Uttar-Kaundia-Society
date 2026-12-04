---
paths:
  - "backend/**/*.py"
---
# Python Coding Style (backend/)

> Extends [common/coding-style.md](../common/coding-style.md).

## Standards

- PEP 8; type annotations on every function signature, including return types
  (`-> ResetPasswordOK`, `-> AsyncGenerator[AsyncSession, None]`).
- Modern syntax: `X | None`, built-in generics (`list[str]`, `dict[str, int]`).
- Constants in `UPPER_SNAKE_CASE` (see `app/core/constants.py`); no magic numbers in routes.

## Immutability

- Pydantic models for API data; `@dataclass(frozen=True)` for internal value objects
  (as in `app/core/permissions.py` / `app/core/deps.py`).
- Return new dicts/lists instead of mutating arguments. SQLAlchemy ORM rows are the
  exception — they are mutated inside a session by design.

## Formatting & linting (`backend/requirements-dev.txt`)

```bash
cd backend
black app tests
isort app tests
ruff check app tests
mypy app
```

## Logging

Use `logging.getLogger(__name__)`; no `print()` in `app/` request paths (seed scripts and
CLI entry points such as the phone-migration report excepted).
Never log passwords, tokens, OTPs or full request bodies.
