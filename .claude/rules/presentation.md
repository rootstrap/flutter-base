---
paths:
  - "app/lib/presentation/**/*.dart"
---

# Presentation rules (`app/lib/presentation`)

## Folders

| Folder | Holds |
|---|---|
| `ui/pages/<area>/<feature>/` | One folder per screen: `<feature>_page.dart` plus its parts (`<feature>_view.dart`, `<feature>_form.dart`, ...). Areas today: `auth`, `onboarding`, `main`, `splash`. |
| `ui/components/` | Reusable design-system widgets used by several features (`PrimaryButton`) |
| `ui/custom/` | App-wide widgets with app knowledge (`FailureWidget`, `LoadingScreen`, `DebugBanner`, `AppThemeSwitch`, `EnvironmentSelector`, `TermsServicesCheck`) |
| `ui/base/` | `TrackedPage` + `routeObserver` (analytics scaffolding, not wired yet) |
| `navigation/` | `routers.dart`: `Routes` enum + GoRouter tree ([navigation.md](navigation.md)) |
| `themes/` | Theme definition ([theme.md](theme.md)) |
| `resources/` | `Dimen`, `Images` (part files of `resources.dart`), `locale/` ([localization.md](localization.md)) |
| `utils/` | Extensions (`LangExtensions`) |

## Pages and widgets

- The page provides the screen cubit and contains little else; a sibling view/form renders the state:

```dart
class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProductsCubit(getIt())..load(),
    child: const ProductsView(),
  );
}
```

- Widgets talk to cubits only (`BlocBuilder`, `context.read`). Never to repositories, services from `data`, Dio or
  `Preferences`. Never import `package:data/...`.
- Prefer `StatelessWidget`. Use `StatefulWidget` for controllers, focus nodes and form keys, and dispose them.
- Split a widget into its own class (not a helper method) once it is reused or has its own state. Use `const`
  constructors wherever possible.
- Responsive layouts: `ResponsiveBuilder` from `common/lib/ui/responsive.dart`; constrain forms on web with
  `Dimen.authFormMaxWidth` as `LoginPage` does.

## Design widgets import (Flutter 3.50)

- Import `package:material_ui/material_ui.dart` and `package:cupertino_ui/cupertino_ui.dart`.
  `package:flutter/material.dart` and `cupertino.dart` are deprecated, and analysis runs with `--fatal-infos`.
- Plain widgets without Material can import `package:flutter/widgets.dart`.
- `GlobalMaterialLocalizations` comes from `material_ui` and `GlobalCupertinoLocalizations` from `cupertino_ui`.
  Import `flutter_localizations` only with `show GlobalWidgetsLocalizations`, or the import is ambiguous.

## Reuse before adding

| Need | Use |
|---|---|
| Main call to action, with loading/disabled states | `PrimaryButton(label:, onPressed:, isLoading:, isEnabled:, leadingIcon:/trailingIcon:)` |
| Error with retry | `FailureWidget(failure:, onRetry:)` |
| Full-screen loading | `LoadingScreen` |
| Spacing between children | `Gap(Dimen.spacingM)` (package `gap`) |
| Spacing, sizes | `Dimen.*` (`resources/dim.dart`). Add new constants there, never inline numbers |
| Images and icons | Add a value to the `Images` enum and its path to `_imagesValues` (`resources/images.dart`), then `Images.x.get()` / `.svg()` |
| Input validation | `FormValidator.isEmail`, `FormValidator.isStrongPassword` (`common/lib/validators/`) |
| Text | `S.of(context).key` ([localization.md](localization.md)) |
| Colors, text styles | the theme ([theme.md](theme.md)) |

## Don't

- Hardcode user-facing strings, colors, font sizes, or spacing numbers.
- Put business rules or formatting rules that belong to the domain in widgets.
- Navigate with `Navigator.push` or raw path strings. Use `Routes.x.go(context)`.
- Copy `ui/custom/cookies.dart`: it reads `CommonRepository` directly, which is a known boundary violation.
