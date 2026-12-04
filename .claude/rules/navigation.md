---
paths:
  - "app/lib/presentation/**/*.dart"
  - "app/lib/main/**/*.dart"
---

# Navigation rules (go_router)

Everything is in `app/lib/presentation/navigation/routers.dart`.

## Pieces

- **`Routes` enum**: the only list of route names. `path` = `/<name>` for top-level routes, `subPath` = `<name>` for
  nested ones, `go(context, extra:)` navigates by name.
- **Tree**: `/` renders `SplashPage` inside a `BlocListener<AuthCubit>` that sends the user to `/app` or
  `/onboarding` when the session changes. Under it, two `ShellRoute`s (each wraps its children in
  `DebugBanner` in debug builds):
  - **Public shell**: `/onboarding`, `/auth` (login) → `/auth/signup`.
  - **Authenticated shell**: `/app` (home) → `/app/placeholder`.
- **Guards**: a route-level `redirect` reads `getIt<AuthCubit>().isLoggedIn()`. `/auth` sends logged-in users to
  `/app`; `/app` sends logged-out users to `/auth`. Child routes inherit their parent's guard.
- **Deep links**: `App._initRouter` reads the initial location from `Uri.base` on web and from
  `AppLinks().getInitialLink()` on mobile. Web uses path URLs (`usePathUrlStrategy()` in `init.dart`).

## Adding a screen

1. Add a value to `Routes` (camelCase; it becomes the URL segment).
2. Add a `GoRoute(name: Routes.x.name, path: ..., builder: ...)`:
   - Behind login: as a child of the `/app` route, with `path: Routes.x.subPath` (URL `/app/x`).
   - Public: in the first shell, with `path: Routes.x.path`, or as a child of an existing public route.
3. Navigate with `Routes.x.go(context)`. Pass data with `extra:`, or with path/query parameters when the screen must
   survive a reload on web or be deep-linkable (prefer an id in the path and load the rest in the cubit).
4. Build the page with its `BlocProvider` in the route's `builder`, or inside the page widget.

## Rules

- Never navigate with `Navigator.push`/`pushNamed` or hardcoded path strings. Use the `Routes` enum.
- Navigation reacts to state in widgets (`BlocListener`), never inside a cubit.
- Guards check state through `AuthCubit`; don't read `Preferences` or tokens in routes.
- A new guard condition goes in a `redirect`, not in the page's `build`.
