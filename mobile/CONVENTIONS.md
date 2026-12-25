# Mobile port conventions (read before writing any feature code)

Source of truth: the Angular app in `frontend/` (see `frontend/src/app/...`). Port each screen's
layout, fields, validation and states from the corresponding Angular component/template/SCSS —
adapted to mobile idioms, NOT pixel-copied web layouts. Do not change backend contracts.

## Layout
- Feature-first Clean Architecture under `lib/features/<area>/`:
  - `data/` — DTOs (snake_case JSON), repositories (use `ApiClient`), hand-written mappers
    (extension methods `toEntity()` / `toDto()`; `<entity>FromApi(raw)` style is fine).
    NO code-gen mappers for DTO<->entity; `json_serializable` allowed for DTOs only.
  - `domain/` — entities (camelCase) and rules; a repository interface only if it is needed.
    Imports nothing from `data/`, Flutter or dio.
  - `presentation/bloc/` — BLoC/Cubit per feature (`equatable` events/states).
  - `presentation/pages/`, `presentation/widgets/`.
- Older areas keep pages in `<area>/pages/`: inside an existing area follow its layout.
- Allowed imports, dependency injection and the new-feature checklist:
  `.claude/rules/dart/architecture.md`.
- NO API calls or business logic in widgets. Widgets read state + dispatch events only.
- Enums for string variants (see `lib/core/enums/enums.dart`). Never scatter raw status strings.

## Core APIs available (do not re-create)
- `sl<T>()` from `lib/core/di/injector.dart` — `ApiClient`, `AuthRepository`, `AppPreferences`,
  `SessionManager` (`.session!` gives `Session` with `.can(permissionKey)`, `.landingTier`).
- `ApiClient` (`lib/core/network/api_client.dart`): `getUri(path, query)`, `post`, `put`, `patch`,
  `delete`, `postMultipart(path, FormData)`, `putMultipart`, `downloadBytes(path)` (throws
  `ApiException`). All throw `ApiException` (`isNetwork`, `isUnauthorized`, `isValidation` with
  `.fieldErrors` snake_case map, `isBusiness` with `.businessMessage`, `isServer`).
- `AppConfig.fileUrl(rawPath)` for attachment URLs (percent-encodes Bengali segments).
- `AppPreferences`: theme/language + registration draft JSON string get/set/clear.
- l10n: `AppLocalizations.of(context)` — all Angular keys as camelCase getters
  (e.g. `registration.stepTitles.member` → `registrationStepTitlesMember`).
  Add MISSING keys to BOTH `lib/l10n/app_bn.arb` (template, Bangla) and `app_en.arb`, then run
  `flutter gen-l10n`. Bangla default. NEVER hard-code user-visible strings outside ARB.
  gen-l10n orders parameters by placeholder, not by sentence: check the generated signature.
- Numbers, dates and money: `bnNumber`, `bnDate`, `bnDateTime`, `taka` from
  `lib/core/format/bn_format.dart` with `locale: loc.localeName`, so digits follow the language.
- Errors shown to people: `apiErrorMessage` (never raw server text).
- Router: `lib/core/router/app_router.dart` — pages already routed with `id` / `propertyId` /
  `returnUrl` params. Use `context.go('/path')`. Guards/permissions already wired in
  `lib/core/router/guards.dart`.
- Theme: `Theme.of(context)`; tokens in `lib/core/theme/app_theme.dart` (`AppColors`, `AppRadius`).

## Shared widgets (`lib/shared/widgets/widgets.dart`)
`PageHeader`, `AppCard`, `AppButton` (primary/secondary/danger/ghost), `StatusBadge`
(`StatusKind.pending/approved/rejected/neutral`), `EmptyState`, `InlineError(message, onRetry)`,
`SkeletonLoader`, `AppTabs`, `AppCheckbox` (whole row is one labelled tap target),
`AppDialog.confirm`, `showAppToast(context, msg, error:)`, `AppDataTableCards` (mobile
list-cards instead of wide tables). Need more shared widgets? Put them in a NEW file
`lib/shared/widgets/widgets_<area>.dart`; edit `widgets.dart` only to fix an existing widget.
Charts are drawn by hand in `lib/shared/charts/` (no chart package).

## Every async screen must have
loading skeleton → data → `EmptyState` when list empty → `InlineError` with retry on failure.

## Multipart/files
Images: `prepareImage()` then `toMultipart()` from `lib/shared/utils/file_utils.dart`
(compress + ≤5MB guard). Docs: `prepareAnyFile` + `isAllowedDocType` (JPG/PNG/PDF ≤5MB).
Attach file bytes via `MultipartFile.fromFile` mirroring the Angular FormData field names exactly
(`payload` JSON + `member_photo` + `receipt_photo` + `doc_files[]` for registration).

## snake_case ↔ camelCase
Backend JSON is snake_case; entities are camelCase. Hand-write every field mapping and TEST it
(a past Angular bug: raw snake_case typed as camelCase). IDs become String client-side.
`is_active: 1` → bool. Bengali sentinels: ownership 'যৌথ' = joint.

## Responsive
`LayoutBuilder`: >= 600dp width → two-column form grids / tablet layouts; below → single column.
Touch targets ≥ 48dp. No overflow with Bangla text (taller glyphs) or in dark mode.

## Tests
- Bloc: `bloc_test` — happy path + each failure shape (validation field errors, business 400,
  network).
- Mappers: assert EVERY field incl. snake_case spelling (write the raw JSON literal yourself).
- Repository: mock `ApiClient` with `mocktail` (mock `getUri` etc.).
- Widget tests for critical interactions only; helpers in `test/support/` (`pumpBn`, `useFlags`,
  `pumpAppRouter`).
- `test/conventions/architecture_test.dart` fails on imports that cross layers the wrong way or
  make two features depend on each other. Fix the import; never extend its `_known…` lists.
- `test/conventions/source_text_test.dart` fails on hard-coded amounts and Bangla/English label pairs.
Run: `flutter analyze` (must be clean) and `flutter test` (all green) before finishing.
