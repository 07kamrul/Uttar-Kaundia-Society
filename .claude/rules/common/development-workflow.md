# Development Workflow

> Extends [git-workflow.md](./git-workflow.md). `AGENTS.md` (FORBIDDEN ACTIONS + working
> rules) overrides everything here.

## Feature workflow

0. **Read first**
   - The matching `docs/batch*-contract.md` for registration, payments, navigation, map,
     admin, login or performance/a11y changes; `docs/BUSINESS.md` for business rules.
   - The existing code in the area you touch — reuse its services/helpers and follow its
     pattern. For `mobile/`, also `mobile/CONVENTIONS.md` and
     `mobile/ANGULAR_SOURCE_OF_TRUTH.md` (Angular is the source of truth).
   - Check library behavior against the installed version (`package.json`,
     `pubspec.yaml`, `requirements*.txt`) before relying on an API. Don't add new
     dependencies without asking.

1. **Plan** — for multi-file changes, write a short plan (phases, files, risks) and get
   the user's OK before coding.

2. **TDD** — write the failing test first, make it pass, refactor; target 80%+ coverage on
   changed code. Commands are in [testing.md](./testing.md).

3. **Verify**
   - `backend/`: black/isort/ruff/mypy + `pytest`
   - `frontend/`: Prettier + `npm run build` + `npm test`
   - `mobile/`: `flutter analyze` (clean) + `flutter test` (green); `flutter gen-l10n`
     after ARB changes

4. **Review** — run a reviewer on the diff ([code-review.md](./code-review.md)); fix
   CRITICAL/HIGH before finishing.

5. **Commit** — only when the user asks, conventional format, see
   [git-workflow.md](./git-workflow.md).
