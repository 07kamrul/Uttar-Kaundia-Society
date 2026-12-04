# Hooks

- Formatter/linter hooks (Prettier, black/ruff, `dart format`) are configured in
  `~/.claude/settings.json` (user scope), not in this repo.
- The repo's `.claude/settings.json` deny-rules and the `scripts/ai/block-infra.sh`
  PreToolUse hook enforce the `AGENTS.md` FORBIDDEN ACTIONS. Never disable, edit or work
  around them; if a blocked action is really needed, give the user the exact command to run.
- Never use `--dangerously-skip-permissions`.
- Track multi-step tasks with a todo list so the user can follow progress.
