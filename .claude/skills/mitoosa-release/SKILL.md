---
name: mitoosa-release
description: Use when preparing iOS/macOS/Android store builds, TestFlight, Play internal, or web staging deploys for miToosa.
---

# miToosa release

- Checklist and step docs: `docs/release/BL-01-02-README.md` (signing, keystore, App Store Connect, Play Console, e2e TestFlight/Play internal).
- Android signing uses `android/key.properties` (template: `android/key.properties.template`). Never commit it.
- Web staging: `bash scripts/deploy-staging.sh` (Firebase `hosting:mitoosa-2121b`); needs user confirmation.
- Firebase iOS plist sync: `scripts/sync-firebase-ios-plist.sh`.
- Update `CHANGELOG.md` and run `/verify` before tagging.
