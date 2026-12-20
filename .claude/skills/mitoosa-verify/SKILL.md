---
name: mitoosa-verify
description: Use before opening or updating a PR, or when CI pr-validation fails, to run and fix the miToosa PR gates locally.
---

# miToosa PR verification

1. `flutter pub get`
2. `dart format --output=none --set-exit-if-changed .`
3. `dart analyze`
4. `flutter test`
5. If `lib/` or `pubspec.yaml` changed: `dart run build_runner build --delete-conflicting-outputs`
6. If `docs/*.md` changed: `bash scripts/verify_docs_archival.sh`; for design docs `bash scripts/check_prompt_injection.sh`.

Shortcut: `bash scripts/verify-pr.sh [base-ref]`. Re-run only failing steps while fixing. Never skip or delete tests to get green.
