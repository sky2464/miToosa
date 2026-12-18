# Spec: issue #84 — Power-ups (shape hint, 50/50, time freeze, second chance)

> Source: https://github.com/sky2464/mitoosa/issues/84 · Drafted 2026-12-17 · Status: 🟨 Partly shipped in #97/#98; hint and time-freeze polish open



**Problem.** Only a heart-cost hint exists, and coins have no gameplay use.

**Approach.** `PowerUp` enum and `lib/core/engine/power_up_engine.dart`. Inventory map in `PlayerProgress`. 50/50 removes wrong `PuzzleOption`s while keeping the answer; Time Freeze pauses the timer via `run_timer_overlay.dart`; Second Chance forgives one mistake; shape hint extends `hint_button.dart`. Spending is atomic with the result (BL-41) and uses coins only.

**Files.** New model and engine, `lib/widgets/hint_button.dart`, `lib/features/gameplay/gameplay_screen_options.dart`, `lib/data/player_progress.dart`, `run_timer_overlay.dart`.

**Acceptance criteria.**
- Each power-up works once per use, is deducted once, and cannot go negative on rapid taps.
- 50/50 never removes the correct option; time freeze never runs past the puzzle.
- Disabled in practice (#82) and leaderboard-ranked modes (#81 sprint), as the owner decides.
- A player who never buys any can still complete every level.

**Open questions.** How does this fit the PRODUCT-WEDGE rule that hearts stay session-level? Are coins earnable only in play, or also purchasable (BL-05)? Do not ship the purchase path before BL-05.

**Size.** L. Depends on BL-41; monetization tie-in on BL-05.

## Tasks

- [x] 50/50, second chance and (sprint) time freeze, one free of each per run
- [x] Extra power-ups buyable with coins
- [ ] Shape hint power-up (extend `hint_button.dart`)
- [ ] Offer power-ups in campaign levels (currently game modes only) once the PRODUCT-WEDGE hearts question is answered
- [ ] Keep real-money power-up purchase out until BL-05
