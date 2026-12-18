# Spec: issue #83 — Daily and weekly missions

> Source: https://github.com/sky2464/mitoosa/issues/83 · Drafted 2026-12-17 · Status: 🟨 Shipped in #97/#98; follow-ups open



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

## Tasks

- [x] 3 daily missions plus 1 weekly, deterministic per day
- [x] Progress from finished game-mode runs; coin rewards paid once (20 daily, 100 weekly) in #98
- [ ] Extend mission progress to campaign levels (currently game-mode runs only), inside the atomic result commit
- [ ] Get the owner's daily reward cap and compare with the 20/100 coin values
- [ ] Move mission templates to `assets/content/missions.json` if they are still hard-coded
- [ ] Add BL-43 analytics event for mission completion
