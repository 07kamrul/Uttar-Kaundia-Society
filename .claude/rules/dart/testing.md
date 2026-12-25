---
paths:
  - "mobile/test/**/*.dart"
  - "mobile/integration_test/**/*.dart"
---
# Dart/Flutter Testing (mobile/)

> Extends [common/testing.md](../common/testing.md). See the "Tests" section of
> `mobile/CONVENTIONS.md`.

## Tools in use

- `flutter_test` — runner and widget tests
- `bloc_test` — Bloc/Cubit tests
- `mocktail` — mocks (no codegen). `mockito` is not used.
- Golden tests and `integration_test` are not set up; don't add them without asking.

## Layout

Tests mirror `lib/`: `test/core/...`, `test/features/<area>/...`.
Shared helpers live in `test/support/` — use them instead of re-creating:

- `pump_app.dart` — `pumpBn(tester, widget)`, `appWith(widget, locale:)`, `useTallViewport()`
- `json_api.dart` — `JsonApi` (fake `ApiClient` answering with JSON), `pumpPage`,
  `pumpRoutedPage`, `tapOn`, `bnTexts`
- `pump_router.dart` — `pumpAppRouter()` for guards and redirects
- `narrow.dart` — `pumpNarrow()` for small-phone overflow checks
- `flags.dart` (`useFlags`), `payments_fixtures.dart`, `society_accounts.dart`,
  `blank_tile_provider.dart`

## Convention tests (`test/conventions/`)

They read the source code and fail when a project rule is broken. Fix the code, not the test.

- `architecture_test.dart` — layer and feature imports ([architecture.md](architecture.md))
- `source_text_test.dart` — hard-coded money, dates, counts and Bangla/English label pairs

## What to test

| Target | Requirement |
|---|---|
| Bloc/Cubit | Happy path + each failure shape: validation (`fieldErrors`), business 400, network |
| Mappers | Assert EVERY field, starting from a hand-written snake_case JSON literal |
| Repository | Mock `ApiClient` with `mocktail` (`getUri`, `post`, …) and verify paths/payloads |
| Widgets | Critical interactions only; render in Bangla via `pumpBn` |

## Cubit example (mirrors `test/features/plot_boundary/my_boundaries_cubit_test.dart`)

```dart
class _MockRepo extends Mock implements PlotBoundaryRepository {}

void main() {
  late _MockRepo repo;
  late MyBoundariesCubit cubit;

  setUp(() {
    repo = _MockRepo();
    when(repo.getMyProperties).thenAnswer((_) async => [_p1, _p2]);
    cubit = MyBoundariesCubit(getMyProperties: GetMyProperties(repo), /* ... */);
  });

  tearDown(() => cubit.close());

  test('load failure reports the failure kind', () async {
    when(repo.getMyProperties)
        .thenThrow(const ApiException(type: ApiExceptionType.network));

    await cubit.load();

    expect(cubit.state.status, MyBoundariesStatus.failure);
  });
}
```

For event-driven Blocs prefer `blocTest<B, S>(build:, act:, expect:)`.

## Naming

Behavior-focused: `'load exposes only plots without a boundary as available'`,
`'submit maps validation errors to fields'`.

## Commands

```bash
cd mobile
flutter analyze            # must be clean
flutter test               # must be green
flutter test --coverage    # coverage/lcov.info; target 80%+ for domain + bloc code
```
