# Agent Usage

Process guidance, not code rules. Reviewers that fit this stack:

| Area | Reviewer |
|---|---|
| `backend/` | `python-reviewer`, `fastapi-reviewer` |
| `frontend/` | `typescript-reviewer` |
| `mobile/` | `flutter-reviewer`; `dart-build-resolver` for analyzer/build errors |
| Auth, payments, uploads, user input | `security-reviewer` |
| Migrations / queries (read-only review) | `database-reviewer` |

- Run independent reviews in parallel.
- Subagents are bound by the same `AGENTS.md` FORBIDDEN ACTIONS (no DB, servers, secrets).
