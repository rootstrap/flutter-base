---
name: new-feature
description: Build a new feature in this Flutter Base project end to end, following its layered architecture (domain model, repository interface, service, Cubit; data repository implementation; app route, page, strings; tests). Use when the user asks to add a feature, screen, flow or API integration to the app.
argument-hint: "<feature description, ticket link or name>"
---

# New feature

Build the feature described in `$ARGUMENTS` the way this repository builds features. The rules are in
`AGENTS.md` and `.claude/rules/` (especially `new-feature.md`, `architecture.md`, `state-management.md`);
the worked example is `docs/development/feature-guide.md`. The canonical reference is the auth feature.

## 1. Understand and plan (no code yet)

1. Read the requirement. If it links a ticket or a design, read it. Identify: screens, data, user actions,
   error and empty states, whether the screen needs login, and the API contract if any.
2. Read the closest existing code: `modules/domain/lib/bloc/auth/`, `modules/domain/lib/services/auth_service.dart`,
   `modules/data/lib/repositories/auth_repository_impl.dart`, `app/lib/presentation/ui/pages/auth/login/`,
   `app/lib/presentation/navigation/routers.dart`.
3. Check `flutter_base.json`. In `"template"` state, keep the feature generic and clearly an example.
4. Write a short plan for the user: the files to create or change per package (use the table in
   `.claude/rules/new-feature.md`), which cubit is global or screen-scoped, which shared widgets you reuse,
   the new `.arb` keys, and the tests. Ask about anything that would change the design (unknown endpoint shape,
   auth requirement, global vs screen state). Otherwise continue.

## 2. Domain (`modules/domain`)

1. Model in `lib/models/` (immutable, no JSON).
2. Repository interface in `lib/repositories/` returning `Future<ResultType<T>>`.
3. Service in `lib/services/`, registered with `registerLazySingleton` in `lib/init.dart`.
4. Cubit (+ state) in `lib/bloc/<feature>/`, extending `BaseCubit<T>` (or `ListBlocState<T>`); add
   `CancelableCubitMixin` for requests that can outlive the screen. Register it in `DomainInit` **only** if it is global.

## 3. Data (`modules/data`)

1. DTO with a hand-written `fromJson` and `toModel()`.
2. `<Name>RepositoryImpl implements <Name>Repository` using the injected `Dio`; catch `DioException` and return
   `TError(e.toFailure())`. Endpoint paths go in `NetworkConstants`. Local key/value data goes through `Preferences`.
3. Register against the interface in `DataInit`.

## 4. App (`app`)

1. Add the `Routes` value and the `GoRoute` (authenticated screens under `/app`).
2. Page `ui/pages/<area>/<feature>/<feature>_page.dart` with `BlocProvider(create: (_) => XCubit(getIt())..load())`,
   and a `<feature>_view.dart` with a `BlocBuilder` that handles `RLoading`, `RError` (`FailureWidget`) and `RSuccess`.
3. Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
4. Strings: add keys to `intl_en.arb` and `intl_es.arb`, run `melos run gen:l10n`, use `S.of(context)`.
5. Spacing from `Dimen`, colors and text from the theme, images through the `Images` enum.

## 5. Tests

Follow `.claude/rules/testing.md`: `blocTest` for the cubit (success and error), a repository test with a mocked
`Dio` (mapping and failures), and a widget test for the loading, error and success renderings. Use `mocktail`.
Add `bloc_test` to a package's dev dependencies and `<pkg>/test` to `sonar.tests` when needed.

## 6. Verify and report

1. `melos run verify` until it passes. Commit what `format` rewrote.
2. Run the app on the dev entrypoint and exercise the feature, including the error path if you can trigger it.
3. Check every new import against the dependency direction, and that no string, color or size is hardcoded.
4. Report to the user: files created and changed per package, tests added and their result, what you ran, and
   any TODOs or open questions. Don't claim verification you didn't do.
