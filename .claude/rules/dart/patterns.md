---
paths:
  - "mobile/**/*.dart"
  - "mobile/pubspec.yaml"
  - "mobile/analysis_options.yaml"
  - "mobile/**/AndroidManifest.xml"
  - "mobile/**/Info.plist"
---
# Dart/Flutter Patterns (mobile/)

> Extends [common/patterns.md](../common/patterns.md). `mobile/CONVENTIONS.md` is the
> authority for this app and wins on any conflict. Behavior, fields, validation and states
> are ported from the Angular app — see `mobile/ANGULAR_SOURCE_OF_TRUTH.md`.
> Layers, folders, repositories, dependency injection and where mappers go:
> [architecture.md](architecture.md).

Stack actually in use: `flutter_bloc` + `equatable`, `get_it`, `dio` (wrapped by `ApiClient`),
`go_router`, `bloc_test` + `mocktail`.
Not used — do not introduce: Riverpod, Provider-based state, `freezed`, ChangeNotifier
view-models, `auto_route`, `injectable`.

## Reuse the core APIs

`sl<T>()` (`lib/core/di/injector.dart`), `ApiClient` + `ApiException` (`lib/core/network/`),
`SessionManager`/`Session.can()`, `AppConfig.fileUrl()`, `AppPreferences`, enums in
`lib/core/enums/enums.dart`. The full list is in `mobile/CONVENTIONS.md`.

## Mappers (hand-written)

```dart
extension OwnPropertyDtoX on OwnPropertyDto {
  OwnProperty toEntity() => OwnProperty(propertyId: '$propertyId', rsDag: rsDag ?? '');
}
```

- Backend JSON is snake_case; entities are camelCase. Map every field explicitly.
- IDs become `String` client-side; `is_active: 1` becomes `bool`.
- No code-gen for DTO↔entity mapping.

## State: Bloc / Cubit

```dart
enum MyBoundariesStatus { initial, loading, ready, failure }

class MyBoundariesState extends Equatable {
  const MyBoundariesState({this.status = MyBoundariesStatus.initial, this.items = const []});
  final MyBoundariesStatus status;
  final List<PlotBoundary> items;

  MyBoundariesState copyWith({MyBoundariesStatus? status, List<PlotBoundary>? items}) =>
      MyBoundariesState(status: status ?? this.status, items: items ?? this.items);

  @override
  List<Object?> get props => [status, items];
}
```

- States are immutable (`Equatable` + `copyWith`); emit new instances, never mutate lists.
- In a Cubit, check `if (isClosed) return;` after every `await` and before `emit`: the user may
  have left the screen. The `emit` of a Bloc event handler ignores a closed Bloc by itself.
- Ignore a second submit while the first is running (a `busy` flag in the state).

## Errors

- Keep the error object, or its `ApiException` kind and `fieldErrors`, in the state. Never show
  server text such as `businessMessage`.
- The widget turns it into words with `apiErrorMessage(loc, error)`
  (`lib/core/network/api_error_messages.dart`). A new server code gets a case in
  `apiErrorCodeMessage` and a text in both ARB files.
- Show field errors (`isValidation` → `fieldErrors`, snake_case keys) next to their field.

## Screens

Every async screen: skeleton (`SkeletonLoader`) → data → `EmptyState` when empty →
`InlineError(message, onRetry)` on failure. Use shared widgets from
`lib/shared/widgets/widgets.dart`; add new shared widgets in
`lib/shared/widgets/widgets_<area>.dart`; edit `widgets.dart` only to fix an existing widget.

## Navigation

Routes live in `lib/core/router/app_router.dart`; guards/permissions in
`lib/core/router/guards.dart`. Navigate with `context.go('/path')`; use `context.push`
only when the page must return to its caller. Don't add ad-hoc auth checks in pages: show or
hide actions with `Session.can(permissionKey)`.

## Strings and layout

- All user-visible text via `AppLocalizations.of(context)`; add keys to both
  `lib/l10n/app_bn.arb` (template) and `app_en.arb`, then `flutter gen-l10n`.
- `LayoutBuilder`: ≥ 600dp → two-column/tablet layout; below → single column.
  Touch targets ≥ 48dp; no overflow with Bangla glyphs or in dark mode.
- Numbers, dates and money: `bnNumber`, `bnDate`, `bnDateTime`, `taka` from
  `lib/core/format/bn_format.dart`, so digits follow the language.
- Colours: `Theme.of(context).colorScheme`, then `AppTones.of(context)` for status colours, then
  `AppColors`. No new `Color(0x…)` in features, except fixed-colour drawings (map layers, the ID
  card, shared images). Corner sizes: `AppRadius`.

## Files / multipart

Images: `prepareImage()` → `toMultipart()`; documents: `prepareAnyFile` +
`isAllowedDocType` (JPG/PNG/PDF ≤ 5MB), from `lib/shared/utils/file_utils.dart`.
Multipart field names must match the Angular FormData names exactly.
