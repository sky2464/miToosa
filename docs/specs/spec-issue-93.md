# Spec: issue #93 — Developer mode that unlocks every level for QA

> Source: https://github.com/sky2464/mitoosa/issues/93 · Drafted 2026-12-17 · Status: ✅ Shipped in #98 (debug-only Settings toggle)



**Problem.** Testers must earn XP to reach later levels (`progression_engine.dart` gates level N+1 on XP earned on level N), which makes QA and journey tests slow.

**Approach.** Five taps on the version label in `settings_screen.dart` flip an in-memory `devUnlockAll` flag. Expose it as a Riverpod provider read by the unlock check in `progression_engine.dart`. The whole path sits behind `!kReleaseMode` (or `kDebugMode || kProfileMode`), so release builds compile it out. The flag is never written to `PlayerProgress`, analytics or backups, and resets on app restart.

**Files.** `lib/features/settings/settings_screen.dart`, `lib/core/engine/progression_engine.dart`, one small new provider file, tests in `test/`.

**Acceptance criteria.**
- In debug and profile builds, five taps within 3 seconds shows a "Developer mode on" toast and all tracks and levels open.
- In a release build the five-tap handler does nothing and a test or build check confirms the symbol is absent.
- The flag is not persisted; after restart levels are locked per real progress.
- Rewards earned in dev mode are not written to leaderboard or telemetry as real progress (decision below).

**Open questions.** Should dev mode also be usable in the TestFlight build (a release build), since that is where #46 happens? Recommendation: no; use a profile or debug build via a flavor, to keep the "never in release" rule simple. Should dev-mode runs be excluded from XP and coins? Recommendation: yes, to keep stats truthful (BL-45).

**Size.** S.

## Tasks

- [x] Debug-build toggle that unlocks all levels; ignored in release
- [ ] Confirm the flag is not persisted and dev-mode rewards are excluded from stats (BL-45)
- [ ] Add a test that the release path ignores the flag
- [ ] Decide whether TestFlight QA needs a profile build with the flag (spec recommends yes, via flavor)
