---
paths:
  - "mobile/**/*.dart"
  - "mobile/pubspec.yaml"
---
# Mobile Architecture (mobile/)

> Where code goes and what may depend on what. How to write it: [patterns.md](patterns.md).
> `mobile/CONVENTIONS.md` wins on any conflict. These project rules win over user-level Dart
> rules (Riverpod, `freezed`, `package:` self-imports and similar do not apply here).

**Scope:** new code and code you are already changing. Don't refactor untouched code just to
match. Rules marked ✔ are enforced by `mobile/test/conventions/architecture_test.dart`.

## Data flow

```
page/widget --event or method--> Bloc/Cubit --> repository --> ApiClient --> backend
page/widget <------state-------- Bloc/Cubit <-- entity <-- mapper <-- JSON
```

- Widgets show state and dispatch events. No API calls, no business logic.
- The Bloc/Cubit is the only place that turns a failure into state.
- The backend contract is fixed: adapt in the mapper, don't change the response.

## What each layer may import

| Layer | Holds | May import | Must not import |
|---|---|---|---|
| `domain/` | entities, value rules, calculations | Dart, `equatable`, other `domain/`, pure helpers in `core/` | `data/`, any UI, Flutter, dio ✔ |
| `data/` | repositories, DTOs, mappers | `domain/`, `core/`, dio for `FormData`/`MultipartFile` | any UI, Flutter widgets ✔ |
| Bloc/Cubit | screen state and actions | `domain/`, repositories, `core/` | Flutter `material`/`widgets`/`cupertino`, dio ✔ |
| pages, widgets | layout and input | Bloc/Cubit, entities, `core/`, `shared/` | dio ✔; repositories, except to create a Bloc/Cubit |
| `lib/shared/` | design-system widgets, file tools, charts | `core/` | `features/` ✔ |
| `lib/core/` | network, session, router, theme, storage, formats | `core/`, `shared/utils/` | `features/` ✔ |

`lib/core/router/app_router.dart` and `lib/core/di/injector.dart` wire the app together, so only
those two may import features.

## Folders for a new feature

```
lib/features/<area>/
├── data/               # <name>_repository.dart, <name>_dtos.dart, <name>_mappers.dart
├── domain/             # <name>_entities.dart
└── presentation/
    ├── bloc/           # <name>_cubit.dart, or <name>_bloc.dart + _event.dart + _state.dart
    ├── pages/          # <name>_page.dart, one per route
    └── widgets/
```

Older areas differ: `member`, `management`, `governance`, `registers`, `superadmin` and `auth`
keep pages in `<area>/pages/`; `home`, `public_content` and `auth` use `<area>/bloc/`. Inside an
existing area follow its layout. Don't start a second layout next to it, and move files only when
that is the task.

## Repositories

- Default: one concrete class per backend resource, taking `{required ApiClient apiClient}`.
  `mocktail` can mock it, so tests need no interface.
- Add an interface in `domain/` only for a second implementation or when `domain/` itself needs
  the type. `plot_boundary` and `neighbours` have interfaces and use cases: keep them there.
- Add a use case class only when it holds logic or combines repositories, not to forward a call.
- Repositories return entities, never raw maps or dio responses, and let `ApiException` through.

## DTOs and mappers

- Mappers live in `data/`: they know the JSON, and `domain/` must not.
- Two accepted forms: a DTO with a `toEntity()` extension, or an `<entity>FromApi(raw)` function
  when a DTO would only repeat the entity. Use the form the area already uses.
- Some older mappers are in `domain/`. Leave them, but put new ones in `data/`.

## Dependency injection

- `injector.dart` registers only what lives as long as the app: `ApiClient`, `AuthRepository`,
  `SessionManager`, `AppPreferences`, `FeatureFlagsService` and similar.
- Feature repositories are created where the page creates its Bloc/Cubit, with an optional
  constructor parameter for tests:

```dart
class MyLandHubPage extends StatelessWidget {
  const MyLandHubPage({super.key, this.repository});

  /// Injected in tests; defaults to the app ApiClient.
  final MemberRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => MyLandCubit(repository ?? MemberRepository(apiClient: sl<ApiClient>()))..load(),
        child: const MyLandProperties(),
      );
}
```

- A Bloc/Cubit gets its dependencies through the constructor. Don't call `sl<T>()` in new ones.

## Between features

- A feature may use another feature's `domain/` and repositories. Avoid importing its pages and
  widgets.
- Two features must not import each other ✔. Move the common part down instead: widgets to
  `lib/shared/widgets/`, plain logic and types to `lib/core/`.
- Go to another feature's screen by route, not by building its page.

## Cubit or Bloc

- **Cubit** by default: load, reload, submit.
- **Bloc** when events matter in themselves: multi-step wizards, or several sources changing one
  state (see `registration_bloc.dart`).
- One Bloc/Cubit per screen or flow. Keep app-wide state to login, settings, network status and
  feature flags.

## Adding a feature or screen

1. Read the Angular source listed in `mobile/ANGULAR_SOURCE_OF_TRUTH.md` and the matching
   `docs/batch*-contract.md`.
2. Entity in `domain/`; DTO/mapper in `data/`, with a test that asserts every field.
3. Repository method, with a test for path and payload.
4. Bloc/Cubit, with tests for success and each failure shape.
5. Texts in `app_bn.arb` and `app_en.arb`, then `flutter gen-l10n`.
6. Page with loading, data, empty and error states.
7. Route in `app_router.dart`, permission in `guards.dart`, menu entry in
   `lib/core/navigation/nav_items.dart`.
8. Add the page to `ANGULAR_SOURCE_OF_TRUTH.md`; run `flutter analyze` and `flutter test`.

## When the architecture test fails

Fix the import. Never add to the `_known…` lists: they record what existed before the rule. If
you fixed a listed entry, delete it from the list; the test asks for that too.
