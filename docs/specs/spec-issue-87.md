# Spec: issue #87 — Game Center and Google Play Games leaderboards

> Source: https://github.com/sky2464/mitoosa/issues/87 · Drafted 2026-12-17 · Status: 🟦 Todo (draft, not reviewed)



**Problem.** The leaderboard backend (BL-04) is large. Platform leaderboards give ranks without a server.

**Approach.** `LeaderboardService` interface in `lib/data/` with a local implementation (today's `leaderboard_entry.dart` and prefs) and a platform implementation using a plugin such as `games_services`, selected by `defaultTargetPlatform`. Scores still pass `leaderboard_score_validator.dart` before submit. Sign-in is optional and never blocks play. Needs App Store Connect leaderboard IDs (BL-22), the Game Center entitlement, Play Games project setup, and consent copy (BL-32).

**Files.** New service files in `lib/data/`, `lib/features/main_app/leaderboard_screen.dart`, `pubspec.yaml`, iOS entitlements, Android config, privacy docs.

**Acceptance criteria.**
- Without sign-in the app works fully and shows a local-only board.
- Signed-in iOS and Android users see platform ranks; failures degrade to local with no crash.
- Only validated scores are submitted; no second identity system is introduced.
- Analytics and privacy disclosures updated before release.

**Open questions.** Does this replace or only precede BL-04 (`docs/archived/spec-BL-04.md` is the existing design)? Which score is ranked, weekly XP or best sprint? Android Play Games setup is a manual owner task. iToosa has no StoreKit or Game Center config to copy, so this is design only.

**Size.** L. Blocked on BL-22 and BL-32.
