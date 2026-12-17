# Spec: issue #83 — Daily and weekly missions

> Source: https://github.com/sky2464/mitoosa/issues/83 · Drafted 2026-12-17 · Status: 🟦 Todo (draft, not reviewed)



**Problem.** Retention beyond the daily reward and streak is thin.

**Approach.** `lib/core/engine/mission_engine.dart` with a template list in an asset JSON (`assets/content/missions.json`, register in `pubspec.yaml`) such as "solve N puzzles of category X" or "earn 3 stars on N levels". `PlayerProgress` holds active missions, progress and last reset (daily and weekly, local date). Progress updates inside the atomic result commit, never from the UI. A missions card on `progress_screen.dart`. Rewards reuse coins and the free-games allowance within the `PRODUCT-WEDGE.md` economy limits.

**Files.** New engine, asset JSON, `lib/data/player_progress.dart` and adapter, `lib/features/main_app/progress_screen.dart`, atomic commit code from BL-41, analytics.

**Acceptance criteria.**
- Mission selection for a day is deterministic from the date and player, with no duplicates in one day.
- Progress counts only real, scored puzzles (not practice, not dev mode).
- Reset happens once at the day or week boundary and survives restart.
- Reward claim is idempotent.

**Open questions.** Maximum reward per day so missions cannot out-earn the allowance? Needs the owner's number. Does a reset use the local midnight, like the streak engine? Recommendation: yes.

**Size.** M. Needs BL-41, BL-43; post-launch.
