# Git Workflow

## Commits

- Commit only when the user asks.
- Conventional commits: `<type>: <description>` (optionally `<type>(scope): ...`, as in
  `feat(plot-map): ...`). Types: feat, fix, refactor, docs, test, chore, perf, ci.
- Keep the `.githooks/pre-commit` hook enabled (`git config core.hooksPath .githooks`); it
  blocks secrets, database files and stale AI-rule copies.
- Before committing changes to `docs/AI_RULES.md`, run `bash scripts/ai/sync_rules.sh`.
- Never commit dotenv files, databases, keys or tokens.

## Destructive git

Force pushes, hard resets, forced cleans, history rewrites and branch deletion need the
user's explicit approval (`AGENTS.md` FORBIDDEN ACTIONS #4).

## Pull requests

1. Review the full branch history and `git diff main...HEAD`, not only the last commit
2. Write a summary plus a test plan (commands run, results)
3. Push new branches with `-u`
