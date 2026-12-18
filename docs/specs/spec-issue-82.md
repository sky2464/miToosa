# Spec: issue #82 — Practice mode for one puzzle rule

> Source: https://github.com/sky2464/mitoosa/issues/82 · Drafted 2026-12-17 · Status: ✅ Shipped in #96 (practice mode for one puzzle type)



**Problem.** Players cannot drill a single rule. The tutorials (BL-24) teach a rule but offer no follow-up.

**Approach.** Add a route from `how_to_play_modal.dart` and `progress_screen.dart` to a gameplay session locked to one `PuzzleRule`. Pass a `PracticeConfig(rule)` into the gameplay view model (`gameplay_view_model.dart`) so that: puzzles come from the existing generator for that rule only, hearts are disabled, no XP, coins or streak are awarded, and nothing is written to progress or leaderboard. Difficulty uses the player's current level for that rule, with a simple picker (easy, medium, hard) if needed.

**Files.** `lib/features/gameplay/gameplay_view_model.dart`, `gameplay_screen.dart`, `lib/widgets/how_to_play_modal.dart`, `lib/features/main_app/progress_screen.dart`, `lib/core/engine/puzzle_generator.dart` (read-only reuse).

**Acceptance criteria.**
- From any rule's how-to-play sheet, "Practice" starts a session with only that rule.
- No heart loss, no game-over on mistakes, no free-game allowance consumed (decision below).
- After practice, `PlayerProgress` is byte-identical (test asserts no mutation).
- Session ends on user exit or after a fixed count with a results summary showing accuracy only.

**Open questions.** Does practice consume one of the 25 free games? Recommendation: no, since it earns nothing. Should accuracy history feed #86 adaptive difficulty later? Recommendation: out of scope for v1.

**Size.** S to M. Low risk.

## Tasks

- [x] Practice session locked to one rule; no hearts, XP or free-game cost
- [x] Nothing written to campaign progress or leaderboard
- [ ] Add entry points from `how_to_play_modal.dart` and `progress_screen.dart` if not already present
- [ ] Add an easy/medium/hard picker if playtesters ask for it
