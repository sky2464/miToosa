# Spec: issue #86 — Per-rule adaptive difficulty using answer time

> Source: https://github.com/sky2464/mitoosa/issues/86 · Drafted 2026-12-17 · Status: 🟨 Partly shipped in #97 (game modes only, accuracy only)



**Problem.** Difficulty does not adapt per rule (BL-44 still backlog).

**Approach.** New pure file `lib/core/engine/adaptive_difficulty_engine.dart`. Input: a bounded list (last 10 to 20) of attempts per rule: `{correctFirstTry, answerMs, timeLimitMs}`. Output: difficulty delta per rule. Rules: first-try success below 60% steps down; above 95% steps up; average time under about 40% of the limit nudges up, over about 85% eases off. Store the windowed history in `PlayerProgress` (adapter bump) and append from the atomic result commit (BL-41). Thresholds are named constants, deterministic, no clock or global RNG, so BL-39 seeded tests still hold.

**Files.** New engine file, `lib/core/engine/progression_engine.dart` (consumer), `lib/data/player_progress.dart`, adapter, tests.

**Acceptance criteria.**
- Table-driven unit tests for each threshold boundary and for the empty and short-window cases.
- Difficulty changes at most one step per session and stays within the rule's allowed range.
- History is capped, and reset-progress clears it.
- Practice (#82) and dev mode (#93) attempts are excluded.

**Open questions.** Window size and exact time ratios need playtest data; ship with the issue's numbers and tune later. Fun mode (#94) has no time limit: use accuracy only.

**Size.** M. Feeds BL-44; depends on BL-39, BL-40.

## Tasks

- [x] Practice mode steps down below 60% and up above 95% over a 5-answer window
- [ ] Extract to `lib/core/engine/adaptive_difficulty_engine.dart` with named constants
- [ ] Add answer-time input (average under ~40% of limit nudges up, over ~85% eases off)
- [ ] Persist a 10–20 attempt window per rule in `PlayerProgress` (adapter bump and migration test)
- [ ] Apply to campaign levels (BL-44)
