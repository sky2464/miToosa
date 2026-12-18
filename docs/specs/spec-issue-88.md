# Spec: issue #88 — Weekly leagues with promotion tiers

> Source: https://github.com/sky2464/mitoosa/issues/88 · Drafted 2026-12-17 · Status: ⬜ Not started — decision needed on simulated competitors



**Problem.** There is no multi-week reason to keep playing.

**Approach.** `lib/core/engine/league_engine.dart`: six tiers (Bronze to Master), weekly XP threshold or rank rule, promotion and demotion computed at week end (ISO week, local date). V1 is local only: compare against a deterministic bot ladder seeded by week and tier, using the weekly XP ceiling already in `lib/data/leaderboard_entry.dart`. Later, real cohorts come from BL-04 or #87. Store tier and week results in `PlayerProgress`.

**Files.** New engine, `lib/data/leaderboard_entry.dart`, `lib/features/main_app/leaderboard_screen.dart`, `player_progress.dart` and adapter.

**Acceptance criteria.**
- Week rollover promotes, holds or demotes exactly once, even if the app was closed for several weeks (catch-up logic tested).
- Bot ladder is deterministic and clearly labelled, not presented as real players.
- Tier never drops below Bronze or rises above Master.
- Weekly XP cannot exceed the cap in `leaderboard_entry.dart`.

**Open questions.** Whether showing simulated competitors is acceptable. Recommendation: either label them honestly or wait for real cohorts; do not imply real people. Depends on BL-04; post-validation (EP-03).

**Size.** M for local v1, L with a backend.

## Tasks

- [ ] Decide: label a bot ladder honestly, or wait for real cohorts (BL-04 or #87)
- [ ] Write `lib/core/engine/league_engine.dart`: six tiers, ISO-week rollover, promotion and demotion
- [ ] Deterministic bot ladder seeded by week and tier, capped by the weekly XP ceiling
- [ ] Persist tier and weekly results in `PlayerProgress` (adapter bump and migration test)
- [ ] League screen and week-end result dialog
- [ ] Engine tests: boundaries, missed weeks, clock changes
