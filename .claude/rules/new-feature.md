---
paths:
  - "app/lib/**/*.dart"
  - "modules/*/lib/**/*.dart"
---

# New feature rules

A feature is spread across the layers, not put in one folder. Mirror the **auth** example:
`AuthRepository` → `AuthRepositoryImpl` → `AuthService` → `AuthCubit` → `LoginPage` / `LoginForm`.
Step-by-step guide with code: [docs/development/feature-guide.md](../../docs/development/feature-guide.md).
In Claude Code, run the `/new-feature` skill.

## Before writing code

1. Restate the requirement: screens, data shown, actions, error cases, whether login is required.
2. Placement: the existing layers (default) or a new module (only for a large, reusable capability).
3. Find what to reuse: `BaseCubit`, `ListBlocState`, `ResultType`, `Failure`, `PrimaryButton`, `FailureWidget`,
   `LoadingScreen`, `Dimen`, theme, `FormValidator`, existing `.arb` keys.
4. Decide which cubit is global (rare) and which is screen-scoped (default).
5. List the tests you will add.

## Files, in build order (`products` as the example name)

| # | Package | File | Notes |
|---|---|---|---|
| 1 | domain | `lib/models/product.dart` | Immutable, no JSON |
| 2 | domain | `lib/repositories/product_repository.dart` | `abstract class`, returns `Future<ResultType<T>>` |
| 3 | domain | `lib/services/product_service.dart` | Business rules; register in `DomainInit` |
| 4 | domain | `lib/bloc/products/products_cubit.dart` (+ `products_state.dart` if the state is its own type) | `extends BaseCubit<T>` |
| 5 | data | `lib/dtos/product_dto.dart` (or next to the repository) | `fromJson` + `toModel()` |
| 6 | data | `lib/repositories/product_repository_impl.dart` | Dio + `DioException` → `TError(e.toFailure())`; register in `DataInit` |
| 7 | data | `lib/network/config/network_constants.dart` | Endpoint path constants |
| 8 | app | `lib/presentation/navigation/routers.dart` | `Routes` value + `GoRoute` |
| 9 | app | `lib/presentation/ui/pages/<area>/products/products_page.dart` + `products_view.dart` | Page provides the cubit; view renders `Resource` |
| 10 | app | `lib/presentation/resources/locale/intl_en.arb`, `intl_es.arb` → `melos run gen:l10n` | Every new string, both languages |
| 11 | app | `lib/presentation/resources/dim.dart`, `images.dart` | Only if new sizes or assets |
| 12 | tests | `modules/domain/test/...`, `modules/data/test/...`, `app/test/...` | Cubit, repository, widget |

Skip files the feature doesn't need (a purely local feature has no DTO or Dio; a settings toggle may only extend
`CommonRepository` + `AppCubit`). Don't create empty placeholders.

## Rules while building

- Respect the dependency direction in every new import ([architecture.md](architecture.md)).
- No strings, colors or sizes inlined in widgets ([localization.md](localization.md), [theme.md](theme.md), [presentation.md](presentation.md)).
- No new state, HTTP, DI or serialization library.
- Template repository: keep the feature generic or clearly an example; no real endpoints or product names.
- Unknown requirement details: ask, or leave a `// TODO(<context>):` and list it in the PR. Don't invent APIs.

## Done when

- [ ] `melos run verify` passes (format, analyze with `--fatal-infos`, tests).
- [ ] Tests cover the cubit (success + error), the repository (mapping + failures) and the page (loading, error, success).
- [ ] `.arb` updated in all locales and the generated l10n committed.
- [ ] Registrations in the right `init.dart`; screen cubits not in GetIt.
- [ ] The app launches on the dev entrypoint and the feature works (`cd app && fvm flutter run -t lib/main/env/main_dev.dart --dart-define-from-file=env/.dev`).
- [ ] Docs updated if a boundary, command or extension point changed.
- [ ] PR follows `.github/pull_request_template.md` (description, issue, preview screenshots).
