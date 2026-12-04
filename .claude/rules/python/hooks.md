---
paths:
  - "backend/**/*.py"
---
# Python Hooks (backend/)

> Extends [common/hooks.md](../common/hooks.md).

Hooks live in `~/.claude/settings.json` (user scope). The repo's `.claude/settings.json` and
the `scripts/ai/block-infra.sh` hook are guardrails only — never weaken them.

## Checks after editing backend code

```bash
cd backend
black --check app tests && isort --check-only app tests
ruff check app tests
mypy app
pytest
```

Never run Alembic commands or any DB client — write the migration file under
`alembic/versions/` and ask the user to run it.
