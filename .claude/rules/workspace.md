---
paths:
  - "pubspec.yaml"
  - "**/pubspec.yaml"
  - "**/analysis_options.yaml"
  - ".fvmrc"
  - "tool/**"
  - "app/android/**"
  - "app/ios/**"
  - "app/web/**"
  - "app/env/**"
  - ".github/workflows/**"
  - "sonar-project.properties"
---

# Workspace, toolchain and platform rules

## Toolchain

- Flutter is pinned in `.fvmrc` (FVM). Run `fvm flutter …` / `fvm dart …` (or `.fvm/flutter_sdk/bin/…`), never a
  global SDK. CI reads the same `.fvmrc`.
- Melos 8 scripts live under `melos:` in the root `pubspec.yaml`. Use `melos run verify`, `melos run gen:l10n`,
  `melos run test`, `melos bootstrap`. Don't make a script named `analyze`/`format`/`test` call the built-in
  command of the same name: it recurses.
- Upgrading Flutter: follow README § Upgrading Flutter (constraints in every pubspec, `.fvmrc`, Android/iOS
  templates, initializer tests).

## Pub workspace

- Members are listed under `workspace:` in the root `pubspec.yaml`; each member sets `resolution: workspace`.
  One `pubspec.lock` at the root (git-ignored).
- All members share the same `environment` constraints (`sdk`, `flutter`). Change them together.
- Add a dependency to the package that uses it, at the layer allowed to use it ([architecture.md](architecture.md)).
  A new workspace `path:` dependency is an architecture change.
- Prefer packages already in use. Replace discontinued packages instead of pinning them.
- After adding or upgrading a dependency, run `cd tool/project_init && dart test`: it fails when a new transitive
  package is missing from `lib/src/resolved_packages.dart`. Add the names it reports.

## Template identity and the initializer

- `flutter_base.json` says whether this is the template or an initialized project. Only `melos run init` writes it.
- Identity lives in `flutter_base.json`, `app/android/build.properties` (`flutter.applicationId`, `flutter.namespace`,
  `flutter.appName`), `app/ios/Flutter/AppIdentity.xcconfig`, `app/web/index.html`, `app/web/manifest.json`,
  the `appName` in the `.arb` files and generated l10n, and `sonar-project.properties`. Don't edit them by hand.
- If you change one of the files `tool/project_init/lib/src/plan.dart` edits, update `plan.dart` in the same change;
  its tests fail on drift.

## Platforms

- **Android**: no product flavors; pick the environment with `-t <entrypoint>`. SDK levels and identity are in
  `android/build.properties`. Gradle/AGP/Kotlin versions follow the current Flutter template.
- **iOS**: schemes `Dev`, `QA`, `Runner`; flavor xcconfigs `ios/dev.xcconfig`, `ios/qa.xcconfig`. Swift Package
  Manager only (no CocoaPods), UIScene lifecycle. CI doesn't build iOS: build it locally when you touch iOS or
  shared native config.
- **Web**: `web/index.html` uses the `flutter_bootstrap.js` loader.
- Never edit `generated_plugin_registrant.*`, `ios/Flutter/Generated.xcconfig` or `app/linux/flutter/generated_*`.

## Environments

- Entrypoints: `lib/main.dart` (prod), `lib/main/env/main_dev.dart`, `lib/main/env/main_qa.dart`.
- dotenv files in `app/env/` are bundled into the app and readable by anyone with the binary: no secrets there.
- Read [overview.md § Environments](../../docs/architecture/overview.md#environments-and-flavors) and known-issues #2
  before changing env handling; the two mechanisms don't fully agree.
