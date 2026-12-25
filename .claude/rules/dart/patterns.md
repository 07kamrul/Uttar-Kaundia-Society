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

Stack actually in use: `flutter_bloc` + `equatable`, `get_it`, `dio` (wrapped by `ApiClient`),
`go_router`, `json_serializable` (DTOs only), `bloc_test` + `mocktail`.
Not used — do not introduce: Riverpod, Provider-based state, `freezed`, ChangeNotifier
view-models, `auto_route`, `injectable`.

## Feature layout

```
lib/features/<area>/
├── data/          # DTOs (snake_case JSON), remote data source (uses ApiClient), repository impl
├── domain/        # entities (camelCase), repository interface, use cases, toEntity()/toDto() mappers
└── presentation/
    ├── bloc/      # Bloc or Cubit per screen/flow, equatable states
    ├── pages/
    └── widgets/
```

- Domain must not import `package:flutter` or data-layer code.
- Widgets read state and dispatch events only — no API calls, no business logic.
- Reuse core APIs instead of re-creating them: `sl<T>()` (`lib/core/di/injector.dart`),
  `ApiClient` + `ApiException` (`lib/core/network/`), `SessionManager`/`Session.can()`,
  `AppConfig.fileUrl()`, `AppPreferences`, enums in `lib/core/enums/enums.dart`.

## Repository + use case

```dart
abstract interface class PlotBoundaryRepository {
  Future<List<OwnProperty>> getMyProperties();
}

class GetMyProperties {
  const GetMyProperties(this._repo);
  final PlotBoundaryRepository _repo;
  Future<List<OwnProperty>> call() => _repo.getMyProperties();
}
```

Repository implementations call `ApiClient` (`getUri`, `post`, `put`, `patch`, `delete`,
`postMultipart`, …) and map DTOs to entities at the boundary. Let `ApiException` propagate;
the Bloc/Cubit turns it into a failure state.

## Mappers (hand-written)

```dart
extension OwnPropertyDtoX on OwnPropertyDto {
  OwnProperty toEntity() => OwnProperty(propertyId: '$propertyId', rsDag: rsDag ?? '');
}
```

- Backend JSON is snake_case; entities are camelCase. Map every field explicitly.
- IDs become `String` client-side; `is_active: 1` becomes `bool`.
- No code-gen for DTO↔entity mapping (`json_serializable` is for DTO JSON only).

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
- Use cases are injected through the constructor; resolve them with `sl<T>()` where the
  Bloc is created (route/page), not inside widget build logic.
- Map `ApiException` kinds (`isNetwork`, `isUnauthorized`, `isValidation` → `fieldErrors`,
  `isBusiness` → `businessMessage`, `isServer`) to state, not to raw strings.

## Screens

Every async screen: skeleton (`SkeletonLoader`) → data → `EmptyState` when empty →
`InlineError(message, onRetry)` on failure. Use shared widgets from
`lib/shared/widgets/widgets.dart`; add new shared widgets in
`lib/shared/widgets/widgets_<area>.dart`; edit `widgets.dart` only to fix an existing widget.

## Navigation

Routes live in `lib/core/router/app_router.dart`; guards/permissions in
`lib/core/router/guards.dart`. Navigate with `context.go('/path')`. Don't add ad-hoc auth
checks in pages.

## Strings and layout

- All user-visible text via `AppLocalizations.of(context)`; add keys to both
  `lib/l10n/app_bn.arb` (template) and `app_en.arb`, then `flutter gen-l10n`.
- `LayoutBuilder`: ≥ 600dp → two-column/tablet layout; below → single column.
  Touch targets ≥ 48dp; no overflow with Bangla glyphs or in dark mode.

## Files / multipart

Images: `prepareImage()` → `toMultipart()`; documents: `prepareAnyFile` +
`isAllowedDocType` (JPG/PNG/PDF ≤ 5MB), from `lib/shared/utils/file_utils.dart`.
Multipart field names must match the Angular FormData names exactly.
