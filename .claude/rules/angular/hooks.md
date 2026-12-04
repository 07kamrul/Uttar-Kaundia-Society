---
paths:
  - "frontend/src/**/*.ts"
  - "frontend/src/**/*.html"
  - "frontend/src/**/*.scss"
---
# Angular Hooks

> This file extends [common/hooks.md](../common/hooks.md) with Angular specific content.

## Hooks

Hooks live in `~/.claude/settings.json` (user scope), not in this repo. There is no ESLint /
`ng lint` setup — don't run or add it without asking.

## Checks after editing Angular code

```bash
cd frontend
npx prettier --check "src/**/*.{ts,html,scss}"
npm run build     # ng build — template + type errors
npm test          # ng test (Vitest)
```
