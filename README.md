# Flutter Base Template

Flutter Base is Rootstrap's starting point for new Flutter apps. It gives a new project a working architecture,
tooling and CI from day one, so the team can start on features right away.

This repository is a **template**, not a product. You don't develop in it directly: you create a repository from it
and run one command (`melos run init`) that turns the copy into your project. The example features (auth,
onboarding, home, splash) are there to show the patterns. Replace them with your own.

## What's included

- **Architecture:** a Dart pub workspace with one app and three packages (`domain`, `data`, `common`) and enforced
  dependency direction. See [modules.md](docs/architecture/modules.md).
- **State management:** `flutter_bloc` Cubits, with `BaseCubit<T>` and a `Resource<T>` loading/success/error state.
- **Dependency injection:** GetIt, registered per package.
- **Networking:** a Dio client with an auth-token interceptor and failure mapping.
- **Navigation:** go_router, with auth redirects and deep links (app_links).
- **Environments:** `dev` / `qa` / `prod` entrypoints and flutter_dotenv files.
- **Localization:** Flutter's `gen-l10n` + intl (English and Spanish).
- **Theming:** Material 3 light and dark themes, built on the `material_ui` / `cupertino_ui` packages.
- **Tooling:** Melos 8 scripts, the project initializer, FVM-pinned Flutter, and GitHub Actions CI with an optional
  SonarQube scan.

## Requirements

| Tool | Version | Install |
|---|---|---|
| Flutter / Dart | 3.50.1 / 3.14.0, pinned in `.fvmrc` | `dart pub global activate fvm`, then `fvm install` in the repo |
| Melos | 8.10+ | `dart pub global activate melos` |
| JDK | 17 | For Android builds |
| Android SDK | platform 37 | `sdkmanager "platforms;android-37.0"` |
| Xcode | with the iOS 15.0+ SDK | For iOS builds. CocoaPods is **not** needed: iOS plugins use Swift Package Manager |

`./setup.sh` installs FVM, the pinned Flutter and Melos for you (see [Start a new project](#start-a-new-project)).

If your shell can't find `fvm` or `melos`, add `export PATH="$PATH":"$HOME/.pub-cache/bin"` to `~/.zshrc` or
`~/.bashrc`.

Always run Flutter through FVM (`fvm flutter <command>`), or add `alias flutter='fvm flutter'`, so everyone uses
the pinned SDK. Melos scripts already use it.

## Start a new project

1. **Create your repository** from this template on GitHub ("Use this template"), and clone it.

   ![template](app/template.png)

2. **Run the setup script** from the repository root, with the app name, the bundle ID and, optionally, your
   project board (Jira, Linear, GitHub Projects...):

   ```bash
   ./setup.sh --name "My App" --bundle-id com.company.myapp \
     --board https://company.atlassian.net/jira/software/projects/ABC/boards/1
   ```

   The script:
   - installs the Flutter version pinned in `.fvmrc` with FVM (and FVM and Melos, if they're missing);
   - initializes the project: app name, Dart package name (`my_app`, derived from the name), Android application ID and
     namespace, iOS bundle ID, the Kotlin package, the web manifest, the localized app name and the dev/qa/prod variants
     built from them. The board is linked from the pull request template;
   - runs `melos bootstrap` and `melos run verify` (format, analyze and test, as CI does).

   Add `--dry-run` to see every file it would change without writing anything. Other options: `--package-name`,
   `--android-application-id` and `--ios-bundle-id` when they must differ from the defaults, and `--skip-verify`
   (`./setup.sh --help` lists them). Without `--name` and `--bundle-id` it prompts for them in a terminal.

   Init validates everything before writing, and it runs **only once**; after that, change identifiers by hand. In an
   initialized project, `./setup.sh` with no options only installs the toolchain and dependencies, which is how a new
   teammate sets up a clone. The parameters, rules and every file init edits are in
   [project-initialization.md](docs/development/project-initialization.md).

   <details>
   <summary>Step by step, without the script (Windows, or to run each part yourself)</summary>

   ```bash
   fvm install                 # the Flutter version pinned in .fvmrc
   melos run init              # prompts for the name, package name, bundle ID and board
   # or, without prompts (use this form when a value contains spaces):
   dart tool/project_init/bin/init.dart --name "My App" --package-name my_app --bundle-id com.company.myapp \
     --board https://company.atlassian.net/jira/software/projects/ABC/boards/1
   melos bootstrap
   melos run verify
   ```

   </details>

3. **Commit the result** of the initialization as the first commit of your project.

4. **Check the toolchain** for the platforms you build: `melos doctor` (Android SDK, Xcode).

5. **Set up the environments** (see [Environments](#environments)).

6. **Run the app** (see [Run the app](#run-the-app)).

7. **Finish the manual steps.** Init can't know these values:
   - **Android release signing:** create a keystore and `app/android/key.properties`:

     ```bash
     keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
     ```

     ```properties
     storePassword=<store password>
     keyPassword=<key password>
     keyAlias=upload
     storeFile=<absolute path to the .jks file>
     ```

     Don't commit this file or the keystore. Without `key.properties`, a release **app bundle** fails to build
     (the file Play Store uploads use), unless `CI=true` is set; release APKs fall back to the debug key so
     `flutter run --release` still works.
   - **iOS signing:** open `app/ios/Runner.xcworkspace` in Xcode and set your team and provisioning for the
     `Runner` target.
   - **Firebase** (optional): add the platform config files and uncomment `Firebase.initializeApp` in the
     entrypoints.
   - **SonarQube** (optional): add the `SONAR_TOKEN` and `SONAR_URL` repository secrets (see [CI](#ci)).
   - **Branding:** app icons, launch screens, colors and fonts. See
     [bootstrap-customization.md](docs/development/bootstrap-customization.md).
   - **This README and a LICENSE** that fit your project.

## Environments

Each environment has an entrypoint and an env file in `app/env/`:

| Environment | Entrypoint (`-t`) | Env file |
|---|---|---|
| dev | `lib/main/env/main_dev.dart` | `env/.dev` (committed, as an example) |
| qa | `lib/main/env/main_qa.dart` | `env/.qa` (create it) |
| prod | `lib/main.dart` | `env/.prod` (create it) |

An env file looks like this:

```properties
API_URL=https://your-api.example.com
ENV=dev
```

Pass it with `--dart-define-from-file=env/.<env>`. Its `ENV` value also selects which file flutter_dotenv loads, so
`ENV` must match the file name (`ENV=prod` in `env/.prod`).

> **Everything in `app/env/` is bundled into the app** and can be read by anyone who has the binary. Never put real
> secrets there. Details and known inconsistencies:
> [overview.md § Environments](docs/architecture/overview.md#environments-and-flavors).

## Run the app

From `app/`:

```bash
# dev (the default flavor)
fvm flutter run -t lib/main/env/main_dev.dart --dart-define-from-file=env/.dev

# qa
fvm flutter run --flavor qa -t lib/main/env/main_qa.dart --dart-define-from-file=env/.qa

# prod
fvm flutter run --flavor prod -t lib/main.dart --dart-define-from-file=env/.prod
```

- **Flavors:** `dev`, `qa` and `prod` exist on both Android (`productFlavors`) and iOS (`Dev`/`QA`/`Prod` schemes).
  Each installs with its own ID (`<id>.debug.dev`, `<id>.debug.qa`, `<id>.debug` in debug builds), so the
  environments can sit side by side on one device. `default-flavor: dev` in `app/pubspec.yaml` applies when you
  omit `--flavor`.
- **Entrypoint:** always pass `-t` with the flavor's entrypoint. iOS picks it from the scheme, but Android can't.
- **Web:** `melos run run:web` runs the dev environment in Chrome.

**VS Code:** create a `.vscode/launch.json` (it is git-ignored) with one configuration per environment:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "dev",
      "request": "launch",
      "type": "dart",
      "cwd": "app",
      "program": "lib/main/env/main_dev.dart",
      "toolArgs": ["--flavor", "dev", "--dart-define-from-file=env/.dev"]
    }
  ]
}
```

`.vscode/settings.json` already points the Dart extension at the FVM SDK.

**Android Studio:** set the Flutter SDK path to `<repo>/.fvm/flutter_sdk` (Settings → Languages & Frameworks →
Flutter). Then add a Flutter run configuration per environment, with the entrypoint as "Dart entrypoint", the flavor
(`dev`, `qa`, `prod`) as "Build flavor", and `--dart-define-from-file=env/.dev` as "Additional run args".

## Everyday commands

Run these from the repository root:

| Task | Command |
|---|---|
| Install dependencies (whole workspace) | `melos bootstrap` |
| Everything CI checks: format, analyze, test | `melos run verify` |
| Static analysis (infos are fatal) | `melos run analyze` |
| Format check | `melos run format` (fix with `dart format .` in the package) |
| Tests | `melos run test` |
| Regenerate localization after editing `.arb` files | `melos run gen:l10n` |
| Check the toolchain | `melos run doctor` |

A change is done when `melos run verify` passes and the app launches. The full checklist is in
[CLAUDE.md § Definition of done](CLAUDE.md#definition-of-done).

**Before you add code**, read these:
- [Feature guide](docs/development/feature-guide.md): add a feature end to end (repository → service → cubit → page).
- [Module guide](docs/architecture/modules.md): what goes in which package, and which imports are allowed.
- [Testing](docs/development/testing.md): what to test and how.
- [Known issues](docs/architecture/known-issues.md): verified defects. Read it before "fixing" something that looks
  wrong.

Key conventions:
- Put user-facing strings in `app/lib/presentation/resources/locale/intl_*.arb` (all locales), then regenerate
  (`melos run gen:l10n`; `flutter pub get` also regenerates). Never edit `locale/generated/`.
- Import `package:material_ui/material_ui.dart` and `package:cupertino_ui/cupertino_ui.dart`. Flutter 3.50 deprecated
  `package:flutter/material.dart` and `cupertino.dart`, and analysis fails on the deprecation.
- Take spacing from `Dimen` and colors from the theme; don't hardcode them.
- Keep repository interfaces in `domain` and their implementations in `data`. Pages talk to cubits, not to
  repositories.

## Build for release

Run these from `app/`, after creating `env/.prod` (with `ENV=prod`) and setting up signing:

```bash
fvm flutter build appbundle --flavor prod -t lib/main.dart --dart-define-from-file=env/.prod
fvm flutter build ipa --release --flavor prod -t lib/main.dart --dart-define-from-file=env/.prod
```

Always pass `--flavor prod`: without it the default flavor (`dev`) is built. Android release builds are shrunk with
R8; if a plugin breaks in release only, add a keep rule in `app/android/app/proguard-rules.pro` and reference it
from `app/build.gradle.kts`.

The version comes from `version:` in `app/pubspec.yaml`, for both platforms.

## CI

GitHub Actions runs on every pull request and every push to `main`:

- **`ci.yml`:** format, analyze and tests, plus an Android debug build of the `dev` flavor. It runs in the template and in every project.
- **`sonar-qube-scann.yml`:** coverage and a SonarQube scan. It runs **only in initialized projects**: its `gate` job
  reads `flutter_base.json` and skips the scan in the template. To enable it, add the repository secrets `SONAR_TOKEN`
  and `SONAR_URL`, and review `sonar-project.properties`. `SSH_PRIVATE_KEY` is only needed if you add private git
  dependencies.

CI reads the Flutter version from `.fvmrc`.

## Upgrading Flutter

When the team agrees on a new version:

1. Run `fvm use <version>` at the repository root, and update the `sdk`/`flutter` constraints in every pubspec.
2. Read the [release notes](https://docs.flutter.dev/release/release-notes) and the
   [breaking changes](https://docs.flutter.dev/release/breaking-changes) for every version in between.
3. Upgrade dependencies (`fvm flutter pub upgrade`, and `--major-versions` when the changelogs allow it), and add the
   package names the initializer tests report to `tool/project_init/lib/src/resolved_packages.dart`.
4. Match the Android build tools (Gradle, AGP, Kotlin plugin) to the versions the new Flutter template uses. They are
   listed in `packages/flutter_tools/lib/src/android/gradle_utils.dart` in the SDK.
5. Compare the platform folders with a clean project from the new SDK and port what changed, keeping the project's
   customizations (identity from `build.properties` / `AppIdentity.xcconfig`, signing, flavors and schemes, permissions):
   `fvm flutter create --org com.rootstrap.base --project-name flutter_base_rootstrap --platforms android,ios,web <tmp dir>`,
   then diff its `android/`, `ios/` and `web/` against `app/`. Don't copy the generated `DEVELOPMENT_TEAM` or app names.
6. Check `melos run verify`, the Android, iOS and web builds, and that the app launches, then commit `.fvmrc` with
   the rest.

### Latest upgrade: Flutter 3.50.1 / Dart 3.14.0

Upgraded from Flutter 3.47.5 / Dart 3.13.4:

- **Design libraries:** Flutter 3.50 deprecated `package:flutter/material.dart` and `cupertino.dart`. The code now
  imports `material_ui` and `cupertino_ui`, and takes the Material/Cupertino localization delegates from them.
- **Localization:** `intl_utils` was discontinued and is replaced by Flutter's `gen-l10n` (`app/l10n.yaml`). The
  class (`S`), the `.arb` files and `S.of(context)` calls are unchanged.
- **Melos on Dart 3.14:** the workspace requires `cli_launcher` 0.3.4+1 or later, which Melos needs to run its
  nested commands on Dart 3.14.
- **Android:** Gradle 9.5.0, Android Gradle Plugin 9.3.1 and Kotlin 2.4.20, as the Flutter 3.50 template uses
  (3.50 refuses AGP below 9.1.1).
- **Dependencies:** `firebase_core` 5 (Firebase Android SDK 35, iOS SDK 13) and `cupertino_icons` 2, plus the latest
  minor versions.
- **Web:** `web/index.html` uses the `flutter_bootstrap.js` loader instead of the deprecated `loadEntrypoint`.
- **Initializer:** app names can't contain `{` or `}`, which are placeholder syntax in `.arb` files.
- **Platform folders** (compared with a clean 3.50.1 project): Android Gradle scripts moved to the Kotlin DSL
  (`*.gradle.kts`), the manifest gained `taskAffinity=""` and the `PROCESS_TEXT` query, iOS uses a `SceneDelegate.swift`
  subclass and the template's new project settings, and the `Dev`/`QA` schemes match the `Runner` scheme (their
  Profile action now uses the `Profile dev`/`Profile qa` configurations). `web/` already matched the template.
- **Platform configuration review:**
  - Android `dev`/`qa`/`prod` product flavors with the same IDs and names as the iOS configurations, a new iOS
    `Prod` scheme, and `default-flavor: dev`.
  - Android declares the photo and notification permissions `PermissionManager` requests (they always failed on
    Android 13+), and marks the camera as optional so Google Play doesn't hide the app from devices without one.
  - Release app bundles need `key.properties` outside CI, and Android release builds use R8.
  - iOS permission texts are clearer and translated (`InfoPlist.strings`, en/es), `CFBundleLocalizations` is
    declared, debug app names no longer include the version, the deprecated
    `UIViewControllerBasedStatusBarAppearance` key is gone, and the flavor xcconfig files no longer ship inside
    the app.
- **DEV bar:** the debug banner keeps its controls below the status bar (inside the safe area) on both platforms.

**What changes for you:**
- Release builds must pass `--flavor prod` (`flutter build appbundle --flavor prod ...`, `flutter build ipa --flavor
  prod ...`). Without it, the default `dev` flavor is built.
- Plain `flutter run` installs the dev app (`<id>.debug.dev`, "<name> Dev") on both platforms. An app installed
  before this change (`<id>.debug`) stays on the device as a separate app; delete it.
- Building a release app bundle locally needs `app/android/key.properties` (see step 7 of
  [Start a new project](#start-a-new-project)).
- Update your IDE run configurations to pass the flavor (see [Run the app](#run-the-app)).

## Contributing to the template

These apply only when you change **this** repository, not a project created from it:

- Keep it committed in the template state. `flutter_base.json` must say `"state": "template"`. Never commit the
  result of running `melos run init`.
- Every change is inherited by future projects. Keep the base modules generic and free of product-specific names,
  endpoints or rules.
- If you change a file the initializer edits, update `tool/project_init/lib/src/plan.dart` in the same change. If you
  add or upgrade a dependency, the initializer tests may ask you to add package names to
  `tool/project_init/lib/src/resolved_packages.dart`. See
  [project-initialization.md § Maintaining the initializer](docs/development/project-initialization.md#maintaining-the-initializer).
- Follow the pull request template in `.github/pull_request_template.md`.

## Documentation

- [CLAUDE.md](CLAUDE.md): quick reference for developers and AI agents (architecture, commands, rules, definition of
  done).
- Architecture: [overview](docs/architecture/overview.md) · [modules](docs/architecture/modules.md) ·
  [known issues](docs/architecture/known-issues.md)
- Development: [project initialization](docs/development/project-initialization.md) ·
  [feature guide](docs/development/feature-guide.md) · [testing](docs/development/testing.md) ·
  [bootstrap customization](docs/development/bootstrap-customization.md)

## Credits

**Flutter Base** is maintained by [Rootstrap](https://www.rootstrap.com) with the help of
our [contributors](https://github.com/rootstrap/flutter-base/contributors).

[<img src="https://s3-us-west-1.amazonaws.com/rootstrap.com/img/rs.png" width="100"/>](https://www.rootstrap.com)
