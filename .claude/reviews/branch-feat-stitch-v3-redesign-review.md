# Branch Review: feat/stitch-v3-redesign — Stitch v3 redesign

**Reviewed**: 2026-12-14
**Author**: Kamrul Hasan (with Claude)
**Branch**: feat/stitch-v3-redesign → main (local review; no PR, `gh` not authenticated)
**Commits**: c4ee3f1, 0628582, 502bf1e — 148 files (19 added, 129 modified), +13164 / −5869
**Decision**: REQUEST CHANGES (HIGH = file-size rule only; no security or behaviour issues)

## Summary

A presentation-only re-skin: tokens, shell, shared primitives and about 49 screens. No security
issues, no behaviour regressions found (bindings, handlers, branches, guards, flags and
data-testids are intact), and the build and all tests pass. Changes are requested only because
the project's 800-line file rule is newly broken by 3 files and 1 already-oversized file grew
further.

## Findings

### CRITICAL
None. No secrets, `[innerHTML]`, `bypassSecurityTrust*`, `eval`, or unvalidated `[href]`/`[src]`
were added. The only `[href]`/`[src]` changes are reflowed existing bindings.

### HIGH
1. **Files newly over 800 lines (project rule: 800 max).**
   - `frontend/src/app/features/management/pages/plot-boundaries/plot-boundaries.component.ts`: 797 → 845
   - `frontend/src/app/features/management/pages/finance-management/finance-management.component.ts`: 786 → 804
   - `frontend/src/app/features/member/pages/fund-transparency/fund-transparency.component.html`: 800 → 801
   - `frontend/src/app/features/management/pages/plot-boundaries/plot-boundaries.component.html`: 851 → 907 (already over; grew by 56)

   Fix: move the new tone tables and helpers out of the component files (see MEDIUM 1). For the
   plot-boundaries template, extract presentational blocks such as the status-chip list and the
   header into small dumb child components. Leave the dialogs in place: they bind directly to the
   page's signals and handlers.

### MEDIUM
1. **Duplicated tone mappers (DRY).** About 15 new `*Tone()` / `pillTone()` helpers across
   components. The `good/bad/warn → success/error/warning` mapping appears twice:
   `member/pages/complaints/complaints.component.ts:403` and
   `management/pages/complaints-admin/complaints-admin.component.ts:683`.
   Fix: add `shared/status-pill/status-tones.ts` with typed, module-level
   `Readonly<Record<Status, PillTone>>` tables and one shared `legacyToneToPill()`.
2. **New logic without direct tests.** The tone helpers and the getters
   `fee-settings.inactiveFeeCount` / `missingVersionCount` and
   `fees-management.totalCollectedLabel` are only exercised indirectly; no spec asserts a tone or
   a count. Fix: unit-test the shared tone tables (one table-driven spec) and the three getters.
3. **Dead code.** `members-list.component.ts:156` `statusLabel()` is no longer used (replaced by
   the pill). Fix: remove it.

### LOW
1. `Record<string, PillTone>` tables are rebuilt on every call
   (`amendments.component.ts:83`, `complaints-admin.component.ts:683`), and several helpers take
   `status: string` instead of the status union, so a missing status is not caught by the
   compiler. Covered by the MEDIUM 1 fix.
2. Colour semantics changed: amendments rejected/withdrawn are now neutral (were gold), and
   elections rejected is now warning. Confirm with the product owner.
3. The two emoji in `payment-accounts.component.html` are pre-existing, `aria-hidden`, and only
   re-indented. No action needed.

## Validation Results

Run on an internal-disk mirror; the external volume times out Vitest workers.

| Check | Result |
|---|---|
| Type check (`ng build`, strict templates) | Pass |
| Lint | Skipped (no ESLint / `ng lint` configured in repo) |
| Prettier (changed files) | Pass (formatted) |
| Tests (`ng test`) | Pass — 194 files / 1972 tests |
| Build (`ng build`) | Pass — initial 490.85 kB (< 500 kB budget) |

## Files Reviewed

Added (19): shared/{page-header,stat-tile,status-pill} components and specs (6);
plot-map partials (4); plot-boundaries dialogs partial; amendments `.html` / `.scss`;
committee-registry `.scss`; installments-management `.scss`;
docs/design/stitch-v3/{README,member-design-system,admin-design-system,tdd-evidence}.md.
Modified (129): styles/_tokens, _base, _dashboard, _governance; shell; about 45 member and admin
page components (templates, styles, presentation helpers); public-registration styles;
public-pages content-page; i18n bn/en (+1 key); .gitignore.
