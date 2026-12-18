# Spec: issue #81 — Endless and timed sprint modes

> Source: https://github.com/sky2464/mitoosa/issues/81 · Drafted 2026-12-17 · Status: ✅ Shipped in #96 (endless with 3 lives, 60s sprint with combo)



**Problem.** Players who finish tracks have nothing else to do, and there is no score suitable for ranking.

**Approach.** `GameMode` enum (`track`, `endless`, `sprint`) and `lib/core/engine/game_mode_engine.dart` beside `gameplay_engine.dart`. Endless: puzzles continue with rising difficulty until hearts run out. Sprint: a fixed 60 or 90 second clock reusing `run_timer_overlay.dart`, score is correct answers. Both reuse `puzzle_generator.dart`. Results go through BL-41's atomic commit; best scores stored in `PlayerProgress`. Entry cards on the tracks screen. Sprint score may use `leaderboard_score_validator.dart`.

**Files.** New engine and enum, `gameplay_view_model.dart`, `gameplay_screen*.dart`, `lib/features/navigation/world_map_screen.dart`, `lib/data/player_progress.dart`, `leaderboard_score_validator.dart`.

**Acceptance criteria.**
- Endless ends on the heart limit and records longest run.
- Sprint ends exactly at zero and the final answer in flight does not count after expiry.
- Rewards and best scores are written once per run, atomically.
- Each mode costs one free game (decision below) and cannot run when none remain.

**Open questions.** Free-game cost per run, or free to play? Recommendation: one free game per run to keep the economy consistent. Difficulty curve shape for endless: needs a design pass. Master-Plan lists extra modes as a non-goal until retention evidence exists, so do not start before launch data.

**Size.** L.

## Tasks

- [x] Endless mode with rising difficulty and lives
- [x] 60-second sprint with combo scoring
- [x] Entry cards on the Game modes screen; best scores stored
- [ ] Decide the free-game cost per run (spec recommends one free game per run) and document it
- [ ] Add BL-43 analytics events for run start and end
- [ ] Tune the endless difficulty curve after playtest data
