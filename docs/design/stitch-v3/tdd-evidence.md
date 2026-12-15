# Stitch v3 redesign — verification evidence

Source plan: the `/plan` output for the Stitch v3 redesign (phases 0–7, decisions D1–D4 in
[README.md](README.md)). Branch `feat/stitch-v3-redesign`, commits `c4ee3f1` (phases 0–3)
and `0628582` (phases 4–6).

## User journeys

- As a member, I see every page in the v3 look (desktop ≥ 1024 px and phone 390 px) and every
  existing action still works the same way.
- As an admin, I see the v3 admin pages (headers, KPI tiles, status pills, phone card lists)
  with the same filters, actions, permissions and flags as before.

## Test environment note

`/Volumes/Kamrul` (external APFS) reads `node_modules` so slowly that every Vitest jsdom worker
hit the 60 s start timeout. Before this work, `ng test` ran **0 tests** there (189 worker
errors; that is not 189 failures). All results below come from a byte-identical mirror of
`frontend/` on the internal disk (`ditto`); the repo config is unchanged.

## Task report

| # | Task | Command | RED | GREEN |
|---|---|---|---|---|
| 1 | `app-page-header`, `app-stat-tile`, `app-status-pill` (new) | `ng test --include` (3 specs) | compile failure NG1010: components missing | 16/16 pass |
| 2 | Tokens, shell, global styles (phases 1–3) | full `ng test` | n/a (style-only) | 194 files / 1972 tests pass |
| 3 | 49 designed screens + undesigned screens (phases 4–6) | `ng build` + full `ng test` | n/a (presentation-only; existing specs guard behaviour) | build OK, initial 490.85 kB (< 500 kB; baseline 487.90 kB); 194 / 1972 pass |
| 4 | Review (typescript-reviewer) | diff review | — | 0 CRITICAL / HIGH / MEDIUM |

## Guarantees

| # | What is guaranteed | Evidence | Type | Result |
|---|---|---|---|---|
| 1 | Page header renders a translated h1, an optional subtitle and projected actions | `shared/page-header/page-header.component.spec.ts` | unit | PASS |
| 2 | Stat tile renders label, value (string or number), tone class and optional hint | `shared/stat-tile/stat-tile.component.spec.ts` | unit | PASS |
| 3 | Status pill shows icon + text for every tone (never colour alone) | `shared/status-pill/status-pill.component.spec.ts` | unit | PASS |
| 4 | No behaviour regressions across all pages | existing 1956 tests, unchanged (no spec edited by the port) | unit / integration | PASS |

## Known gaps / follow-ups

- No visual screenshot diff against `stitch_design/*/screen.png`. Playwright is not set up
  (repo rule: ask before scaffolding it).
- Files still above 800 lines that were already at or near it before this work:
  `plot-boundaries.component.{html,ts}` (907 / 845; its dialogs bind directly to the page's
  signals and handlers), `finance-management.component.{html,ts}` (868 / 804),
  `fund-transparency.component.html` (801), `submission-detail.component.html` (1154).
- Dropped design elements with no data source: pinned notice, home snapshot tiles,
  fee-settings monthly/last-updated tiles, finance period dropdown, header icons.
- Tone choices to confirm: amendments rejected/withdrawn are now neutral (were gold).
- Flutter `mobile/` is not ported (out of scope).

## Review-fix round (branch code review findings)

| Finding | Fix | Evidence |
|---|---|---|
| HIGH: files > 800 lines | plot-boundaries split into `plot-boundaries.utils.ts`, `plot-boundaries.errors.ts`, `boundary-facts/`, `dispute-list/`, `_pb-shared.scss` (ts 793, html 782); fund-transparency html 800 | `wc -l` |
| MEDIUM: duplicated tone mappers | `shared/status-pill/status-tones.ts` typed tables + `toneOf`/`legacyToneToPill`; 12 pages delegate | `status-tones.spec.ts` RED (module missing) → GREEN |
| MEDIUM: untested new logic | `fees-management.component.spec.ts`, `fee-settings.component.stats.spec.ts`, `plot-boundaries.utils.spec.ts` | utils spec RED (module missing) → GREEN. Getter specs were written against already-existing code: no RED step (characterization tests). |
| MEDIUM: dead `statusLabel` | removed from members-list | build |
| LOW: `string`-typed helpers / per-call tables | typed `Record<Status, PillTone>` module constants | build |

Final: `ng build` OK (initial 490.84 kB < 500 kB budget); `ng test --watch=false` → 198 files, 2007 tests passed.
