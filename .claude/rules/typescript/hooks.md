---
paths:
  - "frontend/src/**/*.ts"
  - "frontend/*.config.*"
  - "frontend/*.mjs"
---
# TypeScript/JavaScript Hooks

> This file extends [common/hooks.md](../common/hooks.md) with TypeScript/JavaScript specific content.

## Hooks

Formatting/type-check hooks belong in `~/.claude/settings.json` (user scope); the repo's
`.claude/settings.json` only holds guardrails.

## Manual checks after editing frontend code

```bash
cd frontend
npx prettier --check "src/**/*.{ts,html,scss}"
npm run build      # ng build — catches template and type errors (there is no ng lint/ESLint)
npm test           # ng test (Vitest)
```
