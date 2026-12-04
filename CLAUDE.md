# CLAUDE.md

Claude Code loads this file at session start. Project-wide rules, commands and
conventions live in `AGENTS.md` (single source of truth, shared with every AI tool).

@AGENTS.md

## Claude Code specifics

- Guardrails: `.claude/settings.json` deny-rules plus the `scripts/ai/block-infra.sh`
  PreToolUse hook enforce the FORBIDDEN ACTIONS in `AGENTS.md`. Never weaken them.
- Useful review agents for this stack: `python-reviewer` (backend), `typescript-reviewer`
  (Angular frontend), `flutter-reviewer` / `dart-build-resolver` (mobile).
- Feature contracts (batch specs) live in `docs/batch*-contract.md` — read the relevant
  one before changing public registration, payments, navigation, map, admin, login or
  performance/a11y behavior.
- Cache rules (`CACHE_INTEGRATION.md`): any route reading cached data must be listed in
  `TABLE_DEPENDENCIES` in `backend/app/core/cache.py`; new tables that back cached reads
  must be added there or stale data ships.

## Directory notes

- `backend/` — FastAPI app. Rules in the "Per-Area Layout & Conventions" section of `AGENTS.md`.
- `frontend/` — Angular 22 member/admin web app (source of truth for behavior & design).
- `mobile/` — Flutter port of the Angular app. Rules in `AGENTS.md` plus `mobile/CONVENTIONS.md`.
- `web/` — legacy/scratch Angular workspace (hr/operations); do not extend without asking.
- Root `README.md` documents the LEGACY Google-Sheets prototype flow — superseded by the
  FastAPI/Angular app; see `docs/BUSINESS.md` for current business logic.

# Coding Rules

Rule files live in `.claude/rules/` and are written for THIS repo (real tools, paths and
idioms). Language folders are path-scoped, so they load only for their area:

| Folder | Scope | Covers |
|---|---|---|
| `common/` | everywhere | Coding style, patterns, security, testing, review, workflow, git |
| `python/` | `backend/**` (`fastapi.md`: `backend/app/**`) | FastAPI, async SQLAlchemy, cache, permissions, pytest |
| `typescript/` | `frontend/src/**` | TS style, error helpers, services, Vitest |
| `angular/` | `frontend/src/**` | Angular 22 components, forms, i18n, guards, interceptors, testing |
| `dart/` | `mobile/**` | Flutter BLoC, get_it, mappers, l10n, bloc_test/mocktail |

Precedence: `AGENTS.md` FORBIDDEN ACTIONS and working rules win over everything; a more
specific rule file wins over a general one; `mobile/CONVENTIONS.md` wins for `mobile/`.
Legacy `web/` is intentionally not covered — don't extend it without asking.

Keeping rules in sync: when the stack changes (new library, test runner, folder, core
helper), update the matching rule file in the same change. Rules must describe what the
code actually does — if a rule and the code disagree, fix one of them; don't add exceptions.

Not covered by any rule file (intentionally): Bootstrap and shell scripts. `scripts/ai/*`
are guardrails (do not edit); deploy/entrypoint/migrate scripts are deployment files (do
not edit without asking).
