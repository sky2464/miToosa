# miToosa — Claude Code guide

Flutter/Dart cognitive puzzle game (iOS, Android, macOS, Web). State: Riverpod 3 with codegen. Storage: Hive + secure storage. Firebase Analytics/Crashlytics. Design system: Aetheric Pulse.

## Rules
- Docs live in lowercase `docs/` (case-sensitive CI). `docs/Master-Plan.md` is the only PM source of truth.
- Spec before build, TDD with captured RED/GREEN evidence, one lifecycle phase per command (see `docs/AgToosa_Quickref.md`).
- Never commit secrets: keystores, `android/key.properties`, `GoogleService-Info.plist`, `google-services.json`.
- No `path:`/`git:` dependencies in `pubspec.yaml`.
- Run `bash scripts/verify-pr.sh` before opening a PR. It mirrors `.github/workflows/pr-validation.yml`.
- After editing providers or `@riverpod` code, run `/codegen`.

## Slash commands (`.claude/commands/`)
Dev: `/verify`, `/test`, `/analyze`, `/format`, `/codegen`, `/run-web`, `/deploy-staging`, `/release-check`, `/deps-health`.
AgToosa lifecycle: `/agtoosa-init`, `/agtoosa-next`, `/agtoosa-spec`, `/agtoosa-build`, `/agtoosa-qa`, `/agtoosa-review`, `/agtoosa-ship`, `/agtoosa-status`, `/agtoosa-debug`, `/agtoosa-revert`, `/agtoosa-handoff`.

## Skills (`.claude/skills/`)
`mitoosa-verify`, `mitoosa-release`, `agtoosa-lifecycle`, `mitoosa-quality-review` (uses `.github/references/*`).
