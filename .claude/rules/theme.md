---
paths:
  - "app/lib/presentation/**/*.dart"
  - "app/fonts/**"
---

# Theme rules

Material 3 with tonal palettes. The theme is defined **only** in `app/lib/presentation/themes/`.

## Where things are defined

| What | File |
|---|---|
| Light / dark palettes (tones 0–100 of primary, secondary, tertiary, error, neutral, neutralVariant) | `themes/resources/light_theme_colors.dart`, `themes/resources/dark_theme_colors.dart` (both implement `ThemeColors`) |
| Tone → Material color role mapping (`primary` = tone 40, `onPrimary` = 100, `primaryContainer` = 90, ...), border radius | `themes/resources/app_theme_data.dart` (`AppThemeData.colorScheme`) |
| `ThemeData`, the text styles (`titleXL` … `labelS`) and their mapping to `TextTheme`, component themes (`ElevatedButton`, `Card`, `Dialog`), `CupertinoThemeData` | `themes/local_theme.dart` (`LocalTheme`) |
| `LightTheme` / `DarkTheme`, `AppThemes.getAppTheme(ThemeType)`, the `context.colors` / `context.theme` / `context.localTheme` extension | `themes/app_themes.dart` |
| Fonts (Roboto Regular, Medium, Light, Black, Heavy) | `app/fonts/`, declared in `app/pubspec.yaml` |
| Which theme is active, persisted | `AppCubit.updateTheme(ThemeType)` (domain), stored through `CommonRepository` |

`App` builds `MaterialApp.router(theme: AppThemes.getAppTheme(state.themeType).data)` from `AppCubit`'s state.

## Changing the design

- Brand colors: edit the tones in `light_theme_colors.dart` and `dark_theme_colors.dart`. Keep all 13 tones of each
  palette (0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 95, 99, 100); `ColorShadow.variant` reads them.
- A role mapping (which tone is `surface`, ...): `AppThemeData.colorScheme`.
- Typography: the font sizes, heights and styles in `LocalTheme`, and their `TextTheme` mapping in `LocalTheme.data`.
- Component look (buttons, cards, dialogs, inputs): add or change the component theme in `LocalTheme.data`'s
  `copyWith(...)`. Style a component there once instead of styling each instance.
- Corner radius: the third argument of `AppThemeData` in `LightTheme` / `DarkTheme` (8.0 today).

## Using the theme in widgets

- Material roles: `Theme.of(context).colorScheme.primary`, `context.theme.colorScheme.error`.
- Text: `Theme.of(context).textTheme.titleMedium`, adjusted with `copyWith(color: ...)` when needed.
- A tone outside the Material roles: `context.colors.primary.v40`, `context.colors.neutral.v95`.
- Opacity: `color.shadow(0.2)` (`ColorShadow` extension), not the deprecated `withOpacity`.
- Never hardcode `Color(0x...)`, `Colors.*` or font families in feature widgets. If a color is missing, add a role
  or tone to the theme.
- `context.localTheme` and `context.colors` call `context.select` on `AppCubit`, so use them only inside `build`.

## Dark mode

`ThemeType` (`light`, `dark`) lives in `domain/models/theme_type.dart`; `AppThemeSwitch` toggles it. There is no
"follow the system" mode. Adding one means a new `ThemeType` value plus `darkTheme`/`themeMode` in `App`.
