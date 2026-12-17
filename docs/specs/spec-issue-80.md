# Spec: issue #80 — Daily challenge

> Source: https://github.com/sky2464/mitoosa/issues/80 · Drafted 2026-12-17 · Status: 🟦 Todo (draft, not reviewed)



**Problem.** There is no shared once-a-day goal. The share bonus has little to share.

**Approach.** `lib/core/engine/daily_challenge_scheduler.dart`: a pure function from a calendar date (local day, as `daily_reward_engine.dart` does) to a list of five (rule, difficulty) picks using a date-seeded `Random`. Pass a second seeded `Random` into the existing `PuzzleGenerator([Random?])` so every player gets identical puzzles. Run it as a five-puzzle session (BL-42). Store `lastDailyChallengeDate` and result in `PlayerProgress` (adapter bump). Surface it from `daily_reward_prompt.dart` and the main shell. Reward: reuse existing coin or XP rules with a fixed bonus, once per day.

**Files.** New scheduler file, `lib/core/engine/puzzle_generator.dart`, `lib/data/player_progress.dart` and adapter, `lib/features/engagement/daily_reward_prompt.dart`, `lib/features/gameplay/gameplay_view_model.dart`, analytics event (BL-43).

**Acceptance criteria.**
- The same date always produces the same five rules, difficulties and puzzles across devices (golden test over several dates).
- Completing it twice in one day grants the reward once.
- A device-clock change cannot re-grant it (compare against stored date; see integrity checks in `player_progress_integrity.dart`).
- The share sheet offers a spoiler-free result string.

**Open questions.** Which timezone defines "the day"? Recommendation: device local date, accepting small cross-timezone mismatch since there is no server. Does it count against the 25 free games? Recommendation: no, it is a separate daily entry.

**Size.** M. Needs BL-42 (done) and BL-43.
