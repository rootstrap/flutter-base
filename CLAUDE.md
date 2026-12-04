# CLAUDE.md

The project instructions are shared by every agent and live in AGENTS.md, imported here:

@AGENTS.md

## Claude Code specifics

- **Rules:** `.claude/rules/*.md` load automatically when you read or edit files that match their `paths:`.
  They are part of the project instructions, so follow them like the rules above. Change them there, not here.
- **New features:** use the `/new-feature` skill (`.claude/skills/new-feature/SKILL.md`). It walks through
  placement, the files to create in each layer, registration, l10n, tests and verification.
- **Toolchain:** run Flutter and Dart through the pinned SDK (`fvm flutter …`, or `.fvm/flutter_sdk/bin/flutter`
  when `fvm` is not on the PATH), never a global `flutter`.
- **Local settings:** personal permissions go in `.claude/settings.local.json`, which is git-ignored. Don't commit it.
