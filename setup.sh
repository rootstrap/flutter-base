#!/usr/bin/env bash
# One-command setup for the Flutter Base and the projects created from it.
#
#   ./setup.sh --name "My App" --bundle-id com.company.myapp \
#     [--board https://company.atlassian.net/jira/software/projects/ABC/boards/1]
#
# In the template it installs the pinned toolchain, initializes the project
# (tool/project_init: app name, package name, bundle IDs, board), resolves the
# workspace and runs the checks CI runs. In an already initialized project it
# only sets up the toolchain, so a new teammate can run ./setup.sh with no
# options. Run ./setup.sh --help for every option.
set -euo pipefail

usage() {
  cat <<'EOF'
Set up a Flutter Base project.

Usage:
  ./setup.sh --name "My App" --bundle-id com.company.myapp [options]
  ./setup.sh                       In an initialized project: toolchain only.

Project identity (template only; prompted when missing in a terminal):
  --name NAME                   App display name, e.g. "My App".
  --bundle-id ID                Android application ID and iOS bundle ID,
                                e.g. com.company.myapp.
  --package-name NAME           Dart package name. Default: derived from
                                --name ("My App" -> my_app).
  --board URL                   Optional project board (issue tracker) URL,
                                linked from the pull request template.
  --android-application-id ID   Android ID, when it must differ from --bundle-id.
  --ios-bundle-id ID            iOS bundle ID, when it must differ.

Options:
  --dry-run                     Show the changes init would make; write nothing.
  --skip-verify                 Don't run `melos run verify` at the end.
  -h, --help                    Show this help.

Requirements: git, and either FVM or a Dart/Flutter SDK on the PATH (used once
to install FVM). Android and iOS builds also need the Android SDK and Xcode;
see the README. macOS and Linux only; on Windows run the steps in the README.
EOF
}

step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
fail() { printf '\033[31mError:\033[0m %s\n' "$*" >&2; exit 1; }

# --- Arguments ---------------------------------------------------------------

init_args=()
identity_given=false
derive_package=true
name=""
dry_run=false
skip_verify=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h | --help) usage; exit 0 ;;
    --dry-run) dry_run=true; shift ;;
    --skip-verify) skip_verify=true; shift ;;
    --name | --bundle-id | --package-name | --board | --android-application-id | --ios-bundle-id)
      [[ $# -ge 2 && -n "$2" ]] || fail "$1 needs a value."
      [[ "$1" == "--name" ]] && name="$2"
      [[ "$1" == "--package-name" ]] && derive_package=false
      [[ "$1" != "--board" ]] && identity_given=true
      init_args+=("$1" "$2")
      shift 2
      ;;
    --*=*) fail "Use \"${1%%=*} VALUE\" (with a space) instead of \"$1\"." ;;
    *) usage >&2; echo >&2; fail "Unknown argument \"$1\"." ;;
  esac
done

cd "$(dirname "$0")"
[[ -f flutter_base.json && -f .fvmrc ]] || fail "Run this from a Flutter Base checkout."

state="$(sed -n 's/.*"state": *"\([a-z]*\)".*/\1/p' flutter_base.json)"
flutter_version="$(sed -n 's/.*"flutter": *"\([^"]*\)".*/\1/p' .fvmrc)"
[[ -n "$flutter_version" ]] || fail "Could not read the Flutter version from .fvmrc."

if [[ "$state" == "initialized" ]] && { $identity_given || [[ ${#init_args[@]} -gt 0 ]]; }; then
  fail "This project is already initialized; identity options apply only to the template. Run ./setup.sh without them to set up the toolchain."
fi

# The package name is derived the same way the interactive init suggests it.
if [[ "$state" == "template" && -n "$name" && "$derive_package" == true ]]; then
  package="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/_/g; s/^_+//; s/_+$//')"
  [[ "$package" =~ ^[a-z] ]] || fail "Could not derive a package name from \"$name\". Pass --package-name."
  init_args+=(--package-name "$package")
fi

# --- Toolchain -----------------------------------------------------------------

export PATH="$HOME/.pub-cache/bin:$PATH"
fvm_versions="${FVM_CACHE_PATH:-$HOME/fvm}/versions"

step "Flutter $flutter_version (pinned in .fvmrc)"
# FVM installed with `dart pub global activate` needs a `dart` on the PATH, so
# reuse the pinned SDK when FVM has already downloaded it.
if [[ -x "$fvm_versions/$flutter_version/bin/dart" ]]; then
  export PATH="$fvm_versions/$flutter_version/bin:$PATH"
fi
if ! fvm --version > /dev/null 2>&1; then
  command -v dart > /dev/null 2>&1 \
    || fail "FVM is not installed and there is no Dart SDK to install it with. Install FVM (https://fvm.app/documentation/getting-started/installation) or Flutter, then run ./setup.sh again."
  echo "Installing FVM..."
  dart pub global activate fvm > /dev/null
fi
fvm install "$flutter_version" --skip-pub-get
# .fvm/flutter_sdk is the project's link to the SDK; Melos and the IDE use it.
if [[ "$(readlink .fvm/flutter_sdk 2> /dev/null || true)" != "$fvm_versions/$flutter_version" ]]; then
  # `fvm use` also rewrites .vscode/settings.json, which is versioned and
  # already points at .fvm/flutter_sdk, so keep the committed copy.
  vscode_settings=""
  [[ -f .vscode/settings.json ]] && vscode_settings="$(cat .vscode/settings.json; echo x)"
  fvm use "$flutter_version" --force --skip-pub-get --skip-setup > /dev/null
  [[ -n "$vscode_settings" ]] && printf '%s' "${vscode_settings%x}" > .vscode/settings.json
fi
[[ -x .fvm/flutter_sdk/bin/flutter ]] || fail "FVM did not create .fvm/flutter_sdk. Run \`fvm use $flutter_version\` and try again."
export PATH="$PWD/.fvm/flutter_sdk/bin:$PATH"

if ! melos --version > /dev/null 2>&1; then
  echo "Installing Melos..."
  dart pub global activate melos > /dev/null
fi
echo "Flutter $(flutter --version 2> /dev/null | head -1 | awk '{print $2}'), Melos $(melos --version)"

# --- Project initialization ----------------------------------------------------

if [[ "$state" == "template" ]]; then
  step "Initialize the project"
  if [[ ${#init_args[@]} -eq 0 && ! -t 0 ]]; then
    fail "Pass --name and --bundle-id (and optionally --board), or run in a terminal to be prompted."
  fi
  $dry_run && init_args+=(--dry-run)
  # Values with spaces can't go through `melos run init`, so call the script.
  dart tool/project_init/bin/init.dart ${init_args[@]+"${init_args[@]}"}
  if $dry_run; then
    echo "The toolchain is ready. Run again without --dry-run to apply."
    exit 0
  fi
elif $dry_run; then
  echo "The project is already initialized; --dry-run has nothing to preview."
  exit 0
fi

# --- Workspace -------------------------------------------------------------------

step "Resolve the workspace (melos bootstrap)"
melos bootstrap

if ! $skip_verify; then
  step "Format, analyze and test (melos run verify)"
  melos run verify
fi

app_name="$(sed -n 's/.*"displayName": *"\(.*\)",*$/\1/p' flutter_base.json)"
step "Done: \"$app_name\" is ready"
cat <<'EOF'
Run the app (dev flavor) from app/:
  fvm flutter run -t lib/main/env/main_dev.dart --dart-define-from-file=env/.dev

Still to do by hand (see the README, "Start a new project"):
  - API URLs and secrets in app/env/ (one file per flavor)
  - Android release signing: app/android/key.properties
  - iOS signing team and provisioning in Xcode
  - Firebase configuration, if you use it
EOF
