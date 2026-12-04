# Project initialization

The Flutter Base is committed in a **template state**. A team turns a copy of it into a real project with one
command, `melos run init`. This page describes that lifecycle, what the command changes, and what stays manual.

```mermaid
flowchart TD
  A[Clone or "Use this template"] --> B[Template state<br/>flutter_base.json: state = template]
  B --> C[melos run init]
  C --> D[Provide identity<br/>name, package name, bundle ID]
  D --> E[Validate everything, plan every edit]
  E -->|any error| B
  E --> F[Write Dart + Android + iOS + web + l10n + Sonar config<br/>state = initialized]
  F --> G[Project-only automation enabled<br/>SonarQube workflow]
  G --> H[melos bootstrap]
  H --> I[melos run verify + builds]
  I --> J[Ready for development]
```

## Template state vs initialized state

`flutter_base.json` at the repository root is the single source of truth:

```json
{
  "state": "template",
  "identity": {
    "displayName": "RS Base",
    "packageName": "app",
    "androidApplicationId": "com.rs.base",
    "androidNamespace": "com.rootstrap.base.flutter_base_rootstrap",
    "iosBundleId": "com.rs.base"
  }
}
```

- `state` is `template` in the Flutter Base repository and `initialized` in every project created from it.
- `identity` records the values currently written into the repository. The initializer reads it to know what to
  replace, so the template's own identifiers are never hardcoded in the tool.
- The app has no runtime knowledge of the state. It is repository metadata for tooling and CI only.

Scripts and CI read it with `jq -r '.state' flutter_base.json`. The SonarQube workflow does exactly that in its
`gate` job and skips the scan unless the state is `initialized`. Dart tooling can use
`ProjectState.read(root)` from `tool/project_init`.

The template state is a real, buildable app: it analyzes, tests and builds on Android and iOS, and `ci.yml` runs in
both states. Only project-specific automation is off.

## Initialize a project

The quickest way is `setup.sh` at the repository root. It installs the toolchain, runs the initializer with the
values you pass, then resolves the workspace and runs the CI checks:

```bash
./setup.sh --name "My App" --bundle-id com.company.myapp \
  --board https://company.atlassian.net/jira/software/projects/ABC/boards/1
```

In order, it:

1. Reads the Flutter version from `.fvmrc` and runs `fvm install` and `fvm use` for it. If FVM or Melos is missing, it
   installs them with `dart pub global activate`, reusing the pinned SDK when FVM already downloaded it, so no global
   Dart is needed then. `fvm use` rewrites `.vscode/settings.json`; the script keeps the committed version.
2. Derives `--package-name` from `--name` when it isn't given (`"My App"` → `my_app`), the same suggestion the
   interactive init makes, and calls `dart tool/project_init/bin/init.dart` with every option it received. Without
   `--name` and `--bundle-id`, init prompts for them in a terminal; without a terminal the script fails.
3. Stops there with `--dry-run`. Otherwise it runs `melos bootstrap` and `melos run verify` (skip the last one with
   `--skip-verify`) and prints the manual steps.

In an initialized project, `./setup.sh` with no options skips step 2: it is how a teammate sets up a new clone.
Identity options are refused there, because init runs only once. The script needs bash (macOS ships bash 3.2, which
works) and runs on macOS and Linux; on Windows, run the steps below by hand.

The same steps by hand:

```bash
git clone <your new repository> && cd <your new repository>
dart pub global activate fvm && fvm install      # Flutter 3.50.1 from .fvmrc
dart pub global activate melos                   # Melos 8.10
melos run init                                   # prompts for the values below
melos bootstrap
melos run verify
```

`melos run init` prompts for each value, suggests a package name derived from the app name, re-asks on invalid
input, shows the full list of changes, and asks for confirmation. To run it non-interactively (scripts, CI, agents),
call the script directly:

```bash
dart tool/project_init/bin/init.dart \
  --name "My App" \
  --package-name my_app \
  --bundle-id com.company.myapp \
  --board https://company.atlassian.net/jira/software/projects/ABC/boards/1
```

Use the direct `dart` form whenever a value contains spaces: `melos run init -- --name "My App"` does **not** work,
because Melos re-splits forwarded arguments on spaces. The initializer uses only `dart:` libraries, so it runs before
`melos bootstrap`.

### Parameters

| Option | Required | Meaning | Rules |
|---|---|---|---|
| `--name` | yes | Display name: Android launcher label, iOS display name, web title, `appName` string | 1–50 characters, one line, no leading/trailing spaces. Must not contain `$`, `//` or `\`, or start with `@` or `?`, because those break xcconfig, `.properties` or Android resources. |
| `--package-name` | yes | Dart package name of `app/`, and the workspace root name (`<name>_workspace`) | Lowercase letters, digits and `_`, starting with a letter. Not a Dart reserved word, not a workspace package (`common`, `data`, `domain`, `project_init`), and not the name of any package in the dependency graph, direct or indirect (for example `bloc`, which `flutter_bloc` pulls in). |
| `--bundle-id` | yes, unless both platform IDs are given | Android `applicationId` + namespace and iOS bundle ID | At least two dot-separated segments. It must also satisfy the Android rules unless `--android-application-id` is given. |
| `--android-application-id` | no | Android ID when it must differ (for example, iOS uses `-`) | Segments start with a letter, contain only letters, digits and `_`, and aren't Java/Kotlin keywords. It is also the namespace and the Kotlin package. |
| `--ios-bundle-id` | no | iOS ID when it must differ | Segments contain only letters, digits and `-`. |
| `--board` | no | Project board (issue tracker) URL: Jira, Linear, GitHub Projects... Linked from the pull request template's "Issue" section and recorded in `flutter_base.json` | An `http` or `https` URL with a host, at most 500 characters, with no spaces, `<` or `>`. The interactive flow asks for it after the required values; Enter skips it. |
| `--dry-run` | no | Validate and list the changes without writing | |

Exit codes: `0` success, `1` invalid input or error, `2` usage error, `3` already initialized.

### Safety

- Every value is validated before anything is planned, and every edit is computed in memory first. Each one is an
  exact replacement of the value recorded in `flutter_base.json`. If any expected value is missing (the template
  drifted), the run stops and **no file is written**.
- The files are then written together. If a write fails, every file is restored, and moved files are put back.
- **Running it again is refused** (exit code 3) with a message naming the current identity. Nothing is re-applied.
  After initialization, change identifiers by hand, or start again from a fresh copy of the base.

## What `init` changes

| Area | File(s) | Change |
|---|---|---|
| State | `flutter_base.json` | `state` → `initialized`, `identity` → the new values, and `board` when `--board` is given |
| Workspace | `pubspec.yaml` | `name: <package>_workspace` |
| Dart package | `app/pubspec.yaml`, `app/lib/**`, `app/test/**` | `name: <package>`, and every `package:app/` import |
| Android | `app/android/build.properties` | `flutter.applicationId`, `flutter.namespace`, `flutter.appName` (the launcher label, via a manifest placeholder) |
| Android sources | `app/android/app/src/main/kotlin/<package path>/` | `MainActivity.kt` moves to the new package directory, its `package` line is updated, and empty old directories are removed |
| iOS | `app/ios/Flutter/AppIdentity.xcconfig` | `APP_BUNDLE_ID` and `APP_DISPLAY_NAME`. Every build configuration derives from them (see below) |
| Web | `app/web/index.html`, `app/web/manifest.json` | Title and app names |
| Localization | `intl_*.arb`, `locale/generated/**` | `appName` in the .arb files and in the gen-l10n output (`l10n.dart`, `l10n_<locale>.dart`), written with gen-l10n's escaping |
| SonarQube | `sonar-project.properties` | `sonar.projectKey=<package>`, `sonar.projectName=<name>` |
| Pull requests | `.github/pull_request_template.md` | Only with `--board`: the "Issue" placeholder becomes `[LINK TO THE TICKET] (board: <url>)` |

Every flavor derives its ID and name from the identity, the same way on both platforms (iOS from
`AppIdentity.xcconfig`, Android from `build.properties` in `app/build.gradle.kts`):

| Flavor | Release / Profile | Debug | App name |
|---|---|---|---|
| `prod` (iOS `Prod` and `Runner` schemes) | `<id>` | `<id>.debug` | `<name>`, `<name> Debug` in debug builds |
| `dev` (default) | `<id>.dev` | `<id>.debug.dev` | `<name> Dev` |
| `qa` | `<id>.qa` | `<id>.debug.qa` | `<name> QA` |

What the initializer deliberately does **not** rename: the shared modules (`common`, `data`, `domain`), their
package names and imports, the `Runner` target and schemes, folder names (`app/`, `modules/`), and the
documentation, which describes the template.

## What remains manual

These need values the initializer cannot know, and it never invents them:

- **Environments:** real API URLs and secrets in `app/env/` (one file per flavor; `ENV=<flavor>` selects
  `env/.<flavor>`). Everything in `app/env/` is bundled into the app. See
  [overview.md § Environments](../architecture/overview.md#environments-and-flavors).
- **Android release signing:** `app/android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`).
  Without it, release app bundles fail to build outside CI, and release APKs are signed with the debug key.
- **iOS signing:** the development team and provisioning, in Xcode.
- **Firebase** (optional): uncomment `Firebase.initializeApp` in the entrypoints and add the platform config files.
- **SonarQube:** the repository secrets `SONAR_TOKEN` and `SONAR_URL`. `SSH_PRIVATE_KEY` is only needed for git
  dependencies.
- **Branding:** icons, launch screens, colors and fonts. See [bootstrap-customization.md](bootstrap-customization.md).
- **LICENSE and README** for the new project.

## Verify an initialization

```bash
jq -r .state flutter_base.json                    # initialized
melos bootstrap && melos run verify               # format, analyze, test
cd app
flutter build apk --debug -t lib/main/env/main_dev.dart --dart-define-from-file=env/.dev
"$ANDROID_HOME"/build-tools/<version>/aapt2 dump badging build/app/outputs/flutter-apk/app-dev-debug.apk | head -3
flutter build ios --simulator --debug -t lib/main/env/main_dev.dart --dart-define-from-file=env/.dev
/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' build/ios/iphonesimulator/Runner.app/Info.plist
```

Both builds use the default `dev` flavor: the APK should report `<android id>.debug.dev` and `<name> Dev`, and
the simulator build `<ios id>.debug.dev`.

## Toolchain requirements

| Tool | Version | Notes |
|---|---|---|
| Flutter / Dart | 3.50.1 / 3.14.0 | Pinned in `.fvmrc`. Packages require `sdk: ^3.14.0`, `flutter: >=3.50.0`. Update with `fvm use <version>` |
| Melos | 8.10 | `dart pub global activate melos`. The workspace pins `melos: ^8.10.2` and `cli_launcher: ^0.3.4+1` (older versions can't run Melos's nested commands on Dart 3.14), and the global CLI delegates to it |
| JDK | 17 | Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20 (the Flutter 3.50 template versions; 3.50 refuses AGP < 9.1.1 and Gradle < 9.3.1) |
| Android SDK | platform 37 (compileSdk), target 36, min 24 | `sdkmanager "platforms;android-37.0"`. compileSdk 37 is required by `permission_handler` 13. NDK 28.2 is installed by Gradle on first build |
| Xcode | with the iOS 15.0+ SDK (validated with Xcode 27) | Deployment target iOS 15.0 |
| CocoaPods | not needed | iOS uses Swift Package Manager, Flutter's default. If you add a plugin without SPM support, Flutter recreates a Podfile; see the note below |

If a future plugin needs CocoaPods, Flutter adds `#include?` lines for the Pods xcconfigs to `ios/Flutter/Debug.xcconfig`
and `Release.xcconfig`. The flavor files `ios/dev.xcconfig` and `ios/qa.xcconfig` serve three configurations each,
so they would need one xcconfig per configuration to include the matching `Pods-Runner.<config>.xcconfig`.

## Maintaining the initializer

The initializer lives in `tool/project_init/`. It is a pure-Dart workspace member, so `melos run verify` analyzes and
tests it. Its tests copy this repository (the files git tracks) into a temporary directory, initialize it, and check
every location above, including re-runs, invalid input and drift.

When you change a template file the initializer edits (or add a new place that holds project identity), update
`lib/src/plan.dart` and the tests in the same change. If you don't, `melos run test` fails with a
`TemplateDriftException` naming the file.

The initializer runs before `melos bootstrap`, when there is no `pubspec.lock`, so the names the app package can't
take are listed in `lib/src/resolved_packages.dart` (every package in the resolved dependency graph). When you add or
upgrade a dependency that brings in a new package, `melos run test` fails and lists the names to add to that file.
