---
paths:
  - "mobile/**/*.dart"
  - "mobile/pubspec.yaml"
  - "mobile/analysis_options.yaml"
  - "mobile/**/AndroidManifest.xml"
  - "mobile/**/Info.plist"
---
# Dart/Flutter Coding Style

> This file extends [common/coding-style.md](../common/coding-style.md) with Dart and Flutter-specific content.

## Formatting

- The app does **not** follow the `dart format` defaults, and there is no CI check. Lines run up
  to about 120 columns. Match the file you are in.
- Don't run `dart format` on existing files: it rewrites most of the app and hides the real
  change. If an editor or hook reformats a file, undo the unrelated lines.
- Trailing commas on multi-line argument/parameter lists to improve diffs and formatting

## Immutability

- Prefer `final` for local variables and `const` for compile-time constants
- Use `const` constructors wherever all fields are `final`
- Return unmodifiable collections from public APIs (`List.unmodifiable`, `Map.unmodifiable`)
- Use `copyWith()` for state mutations in immutable state classes

```dart
// BAD
var count = 0;
List<String> items = ['a', 'b'];

// GOOD
final count = 0;
const items = ['a', 'b'];
```

## Naming

Follow Dart conventions:
- `camelCase` for variables, parameters, and named constructors
- `PascalCase` for classes, enums, typedefs, and extensions
- `snake_case` for file names and library names
- `lowerCamelCase` for constants too (`maxUploadBytes`), not `SCREAMING_SNAKE_CASE`
- Prefix private members with `_`
- Extension names describe the type they extend: `StringExtensions`, not `MyHelpers`

## Null Safety

- Avoid `!` (bang operator) — prefer `?.`, `??`, `if (x != null)`, or Dart 3 pattern matching; reserve `!` only where a null value is a programming error and crashing is the right behaviour
- Avoid `late` unless initialization is guaranteed before first use (prefer nullable or constructor init)
- Use `required` for constructor parameters that must always be provided

```dart
// BAD — crashes at runtime if user is null
final name = user!.name;

// GOOD — null-aware operators
final name = user?.name ?? 'Unknown';

// GOOD — Dart 3 pattern matching (exhaustive, compiler-checked)
final name = switch (user) {
  User(:final name) => name,
  null => 'Unknown',
};

// GOOD — early-return null guard
String getUserName(User? user) {
  if (user == null) return 'Unknown';
  return user.name; // promoted to non-null after the guard
}
```

## Sealed Types and Pattern Matching (Dart 3+)

Use sealed classes to model closed state hierarchies:

```dart
sealed class AsyncState<T> {
  const AsyncState();
}

final class Loading<T> extends AsyncState<T> {
  const Loading();
}

final class Success<T> extends AsyncState<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends AsyncState<T> {
  const Failure(this.error);
  final Object error;
}
```

Always use exhaustive `switch` with sealed types — no default/wildcard:

```dart
// BAD
if (state is Loading) { ... }

// GOOD
return switch (state) {
  Loading() => const CircularProgressIndicator(),
  Success(:final data) => DataWidget(data),
  Failure(:final error) => InlineError(message: apiErrorMessage(loc, error)),
};
```

## Error Handling

- Catch a specific type when you handle a specific problem: `on ApiException catch (e)`,
  `on FileSystemException catch (e)`.
- A plain `catch (e)` is accepted only at the edge of a Bloc/Cubit action, where the error goes
  into the state, so a screen never stays on its loading skeleton.
- `catch (_)` only for something truly optional, with a comment saying why it may fail quietly.
- Never show `e.toString()` or server text to people; use `apiErrorMessage`.
- Avoid using exceptions for control flow.

```dart
// BAD: an endless skeleton, and nobody learns why
try {
  emit(state.copyWith(loading: false, items: await _repo.list()));
} catch (_) {}

// GOOD
try {
  final items = await _repo.list();
  if (isClosed) return;
  emit(state.copyWith(loading: false, items: items));
} catch (e) {
  if (isClosed) return;
  emit(state.copyWith(loading: false, loadError: e));
}
```

## Async / Futures

- Always `await` Futures or explicitly call `unawaited()` to signal intentional fire-and-forget
- Never mark a function `async` if it never `await`s anything
- Use `Future.wait` / `Future.any` for concurrent operations
- Check `context.mounted` before using `BuildContext` after any `await` (Flutter 3.7+)

```dart
// BAD — ignoring Future
fetchData(); // fire-and-forget without marking intent

// GOOD
unawaited(fetchData()); // explicit fire-and-forget
await fetchData();      // or properly awaited
```

## Imports

- Inside `lib/`, follow the existing convention: relative imports (`../`) for app code;
  `package:` imports for external packages. Tests import app code via `package:kaundia_app/...`.
- Order: `dart:` → external `package:` → internal `package:` (same package)
- No unused imports — `dart analyze` enforces this with `unused_import`

## Code Generation

- `json_serializable` + `build_runner` are installed but currently unused — DTOs are
  hand-written. If you add `@JsonSerializable`, use it on DTOs only (never for
  DTO↔entity mapping) and run `dart run build_runner build --delete-conflicting-outputs`.
- `lib/l10n/app_localizations*.dart` is generated by `flutter gen-l10n` — edit the ARB
  files, never the generated Dart.
- Never manually edit generated files.
