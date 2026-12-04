---
paths:
  - "app/lib/**/*.dart"
  - "modules/*/lib/**/*.dart"
---

# Architecture rules

Layered architecture with dependency inversion, split into Dart packages of one pub workspace.
Background: [docs/architecture/overview.md](../../docs/architecture/overview.md),
[docs/architecture/modules.md](../../docs/architecture/modules.md).

## Layers

| Package | Owns | Never contains |
|---|---|---|
| `app` | Pages, widgets, routes, theme, l10n, flavor entrypoints, DI bootstrap (`lib/main/init.dart`) | business rules, Dio, `SharedPreferences` |
| `modules/domain` | Cubits + states, services, repository **interfaces**, models, `EnvConfig` | Dio, `SharedPreferences`, widgets, imports of `data` or `app` |
| `modules/data` | Repository **implementations**, Dio setup + interceptors, `Preferences`, DTOs, data sources | widgets, cubits, imports of `app` |
| `modules/common` | `ResultType`, `Resource`, `Failure`, `CancelableCubitMixin`, platform/permission abstractions, analytics interface, `FormValidator`, `ResponsiveBuilder` | feature or product knowledge, imports of any workspace package |

This is not textbook Clean Architecture: there are no use-case classes (**services** play that role), and
**cubits live in `domain`**, not in `app`. Folders are organized by layer, so one feature spans several packages.

## Dependency direction (protected)

```
app ──► domain ──► common
app ──► data ──► domain, common
app ──► common
```

- `common` imports no workspace package. `domain` imports only `common`. `data` imports `domain` and `common`.
- In `app`, import `package:data/...` **only** in `lib/main/init.dart`. Everything else reaches data through
  domain interfaces resolved from GetIt.
- Nothing enforces this except review: the analyzer accepts any import of a declared path dependency. Check
  every new import against the arrows above. Adding a workspace dependency to a pubspec is an architecture
  change and needs an explicit decision.
- Known exceptions, don't copy them: `ui/custom/cookies.dart` reads `CommonRepository` directly; `domain`
  depends on `flutter_dotenv`; `common` depends on `dio` and `flutter_bloc`.

## Runtime flow

```
Widget ─► Cubit (domain) ─► Service (domain) ─► Repository interface (domain) ─► RepositoryImpl (data) ─► Dio / Preferences
Widget ◄─ Resource<T> ◄──── ResultType<T> ◄────────────────────────────────────── TSuccess / TError(Failure)
```

- Repositories and services return `Future<ResultType<T>>` (`TSuccess` / `TError`).
- Cubits turn results into `Resource<T>` state (`RLoading` / `RSuccess` / `RError`).
- Cubits never call each other. Coordinate through a service, or let a widget observe a global cubit.

## Dependency injection (GetIt)

- One container: `getIt = GetIt.instance`, declared in `app/lib/main/init.dart`.
- Each package exposes `XInit.initialize(GetIt getIt)` in its `lib/init.dart`. The startup order is fixed:
  `dotenv.load` → `CommonInit` → `DataInit` → `DomainInit` → `runApp(App())`. Domain registers eager
  singletons that resolve data repositories, so Data must come first.
- Register against the interface type: `getIt.registerLazySingleton<FooRepository>(() => FooRepositoryImpl(getIt()));`
- Register an object in the package that owns its implementation: repositories, `Dio`, `Preferences` in
  `DataInit`; services and **global** cubits in `DomainInit`; platform helpers in `CommonInit`.
- Screen cubits are **not** registered. The page creates them with `BlocProvider(create: (_) => FooCubit(getIt()))`.
- In widgets, use `context.read<T>()` / `BlocBuilder` for cubits in the tree. Use `getIt<T>()` only for global
  objects (routers do this for `AuthCubit`).

## Module public API

- No barrel files, no `src/`: import files directly (`package:domain/bloc/auth/auth_cubit.dart`).
- A leading underscore in a file name (`_app_platform_impl.dart`) marks an implementation to reach through
  its `abstract/` interface and GetIt, not by import.
- Most features belong in the existing layers. Create a new module under `modules/` only for a large, reusable
  capability; follow [modules.md § Creating a new module](../../docs/architecture/modules.md#creating-a-new-module).

## Keep the base generic

This repository is a template (`flutter_base.json` → `"state": "template"`). No product names, real endpoints,
secrets or business rules in `common`, `domain/bloc/base_cubit.dart`, `data/network/` or the theme
scaffolding. The auth, onboarding and home features are examples. Don't add a second pattern for state, HTTP,
DI or serialization (Riverpod, Provider-only state, `http`, `injectable`, freezed/json_serializable) without
an explicit architecture decision.
