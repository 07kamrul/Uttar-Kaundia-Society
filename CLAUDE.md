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

Full rule files live in `.claude/rules/` (loaded automatically by Claude Code):

| Folder | Covers |
|---|---|
| `.claude/rules/common/` | Architecture, coding style, patterns, security, testing, code review |
| `.claude/rules/python/` | Python + FastAPI (`fastapi.md`) |
| `.claude/rules/typescript/` | TypeScript |
| `.claude/rules/angular/` | Angular (`frontend/`) |
| `.claude/rules/dart/` | Dart/Flutter (`mobile/`; `mobile/CONVENTIONS.md` wins on conflict) |

Precedence: `AGENTS.md` FORBIDDEN ACTIONS and working rules win over everything; a more
specific rule file wins over a general one. Rules listed under "Skipped" below do not apply.

Project-specific notes on top of the rule files:

- Python dev tools (black, isort, ruff, mypy, bandit, pytest-cov) are in
  `backend/requirements-dev.txt`.
- FastAPI app is built by `create_app()` in `backend/app/main.py`; keep `app = create_app()`.
- Backend coverage: `pytest --cov=app --cov-report=term-missing`; markers `unit`/`integration`.
- Angular is v22 (`frontend/package.json`); run `ng build` after Angular changes.
- No Bootstrap or shell-script rules exist. `scripts/ai/*` are guardrails (do not edit);
  deploy/entrypoint/migrate scripts are deployment files (do not edit without asking).
- E2E: Playwright is the intended tool (not yet configured).

## Skipped

| Rule | Source | Reason |
|---|---|---|
| Bootstrap rules | — | No source rules exist; Bootstrap is not in the stack. |
| Shell script rules | — | No source rules exist. |
| Consistent `{success, data, error, meta}` response envelope | common/patterns, typescript/patterns | Changes public API response schemas (frozen). |
| Use Zod for TS input validation | typescript/coding-style | Zod is not in the stack; Angular Reactive Forms validators are used. |
| React props / `React.FC` / custom hooks (`useDebounce`) | typescript/coding-style, patterns | React is not in the stack. |
| JSDoc for `.js`/`.jsx` | typescript/coding-style | No hand-written JS application code. |
| CDK component harnesses (MatButtonHarness) | angular/testing | Angular Material is not used. |
| Cypress `data-cy` selectors | angular/testing | Not the configured E2E tool; Playwright is preferred (typescript/testing). |
| SSR / hydration / TransferState rules | angular/patterns, security | App is CSR-only. |
| `withViewTransitions()` | angular/patterns | Optional UX feature, not a rule. |
| Django security | python/security | Not in the stack. |
| `load_dotenv()` secret loading | python/security | Settings already loaded via pydantic settings; `.env` is off-limits to agents. |
| PostToolUse/Stop hook setup (Prettier, ng lint, black/ruff hooks) | */hooks.md | Harness config lives in `~/.claude/settings.json`, not this repo. |
| Agent-orchestration / model-selection / git-workflow rules | common/agents, performance, git-workflow | Agent process guidance, not code rules; git rules already in AGENTS.md. |
