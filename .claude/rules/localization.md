---
paths:
  - "app/lib/presentation/**/*.dart"
  - "app/lib/main/**/*.dart"
  - "app/lib/presentation/resources/locale/**"
  - "app/l10n.yaml"
  - "modules/domain/lib/models/app_lang.dart"
---

# Localization rules

Translations are **generated**. The sources are `.arb` files; Flutter's built-in generator (`flutter gen-l10n`,
configured in `app/l10n.yaml`) writes the Dart code, and the `intl` package formats messages at runtime.
`intl_utils` (the old IDE plugin generator) is no longer used.

## Files

| File | Role | Edit it? |
|---|---|---|
| `app/lib/presentation/resources/locale/intl_en.arb` | English strings, the **template** locale (`template-arb-file`) | Yes |
| `app/lib/presentation/resources/locale/intl_es.arb` | Spanish strings | Yes |
| `app/l10n.yaml` | Generator config: output class `S`, output `generated/l10n.dart`, `nullable-getter: false`, `format: true` | Rarely |
| `app/lib/presentation/resources/locale/generated/` (`l10n.dart`, `l10n_en.dart`, `l10n_es.dart`) | Generated code | **Never by hand.** Regenerate and commit |
| `app/lib/presentation/utils/lang_extensions.dart` | `supportedLang`, `appLocalizationDelegates`, the `AppLang` ↔ `Locale` map | When adding a language |
| `modules/domain/lib/models/app_lang.dart` | `AppLang` enum, the persisted language | When adding a language |

## Adding or changing a string

1. Add the key to **every** `.arb` file (`intl_en.arb` and `intl_es.arb`). camelCase keys, prefixed by kind
   where the existing keys are: `title…`, `label…`, `cta…`, `error…`, `hint…`.
2. Placeholders use ICU syntax: `"onboardingPageIndicator": "Page {currentPage} of {totalPages}"`. Add an
   `"@key"` entry with `placeholders` types when a placeholder is not a `String` (numbers, dates) or needs a
   format. Plurals and selects use ICU `{count, plural, =0{...} =1{...} other{...}}`.
3. Regenerate: `melos run gen:l10n` (runs `flutter gen-l10n` in every package with an `l10n.yaml`).
   `flutter pub get` also regenerates, because `app/pubspec.yaml` sets `generate: true`.
4. Commit the `.arb` changes **and** the generated files. CI analyzes them.
5. Use it: `S.of(context).keyName`, or `S.of(context).keyName(arg1, arg2)` for placeholders. Import
   `package:app/presentation/resources/locale/generated/l10n.dart`.

## Rules

- Every user-facing string in `app` comes from `S`. No literals in widgets (the `"OR"` in `login_form.dart` is
  existing debt, don't copy it).
- Only `app` localizes. `domain` and `data` return data and `Failure`s; the widget turns them into text.
- Don't rename the output class `S` or `generated/l10n.dart`: every call site and the project initializer
  (`tool/project_init/lib/src/plan.dart`, which patches `appName`) depend on them.
- Material/Cupertino labels need `GlobalMaterialLocalizations` (from `material_ui`) and
  `GlobalCupertinoLocalizations` (from `cupertino_ui`) in the delegates; use `LangExtensions.appLocalizationDelegates`.

## Adding a language

1. Create `intl_<code>.arb` with every key of `intl_en.arb`.
2. Add the value to `AppLang` (domain), and the `Locale` to `LangExtensions.supportedLang` and `langLocale`.
3. `melos run gen:l10n`, then extend `app/test/presentation/utils/lang_extensions_test.dart`, which checks that
   every `AppLang` has a supported locale.
4. iOS: `app/ios/Runner/Info.plist` declares no `CFBundleLocalizations` today. Add the key with every language
   code if iOS must list the app's languages (for example, for system dialogs and the App Store language list).
