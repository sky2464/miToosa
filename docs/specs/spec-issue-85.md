# Spec: issue #85 — New puzzle types (rotation, rule discovery, analogy, trajectory, wave, pendulum)

> Source: https://github.com/sky2464/mitoosa/issues/85 · Drafted 2026-12-17 · Status: ✅ Shipped in #96 as tracks 24–30



**Problem.** The 23 rules in `PuzzleRule` (`lib/core/models/puzzle.dart`) have no rotation, inference, analogy or motion puzzles.

**Approach.** One rule at a time. For each: add an enum value, a generator file in `lib/core/engine/generators/` (under 500 lines), an independent solvability validator, a 1,000-seed test, a how-to-play tutorial entry in `assets/content/tutorials.json`, and a non-color cue (BL-47). Rotation needs a new case in `shape_renderer.dart`. Suggested first batch: rotation match and analogy completion (static, easiest to validate); defer trajectory, wave and pendulum (animated, hardest to make accessible and verify).

**Files.** `lib/core/models/puzzle.dart`, `lib/core/engine/puzzle_generator.dart`, new generator files, the shape renderer, `tutorials.json`, `catalog_validator.dart`, tests.

**Acceptance criteria (per rule).**
- 1,000 seeds produce valid, uniquely solvable puzzles with no duplicate options.
- Accessible without color alone; screen-reader label describes the puzzle.
- Tutorial exists and the rule appears in the adaptive and catalog systems.
- Content passes the BL-53 review checklist.

**Open questions.** Which rule first? Do animated rules honor reduced-motion settings (`mitoosa_accessibility.dart`)? Recommendation: ship rotation and analogy first.

**Size.** L overall, M per rule. Gated by BL-39 and BL-53.

## Tasks

- [x] Seven generators: rotationMatch, ruleDiscovery, analogyComplete, numberSequence, trajectoryPredict, wavePattern, pendulumSwing
- [x] Tutorial entries and fingerprint fixture
- [ ] Run an independent solvability validator and 1,000-seed test for each new rule (BL-39 standard)
- [ ] Verify non-color cues (BL-47) and reduced-motion handling for the animated rules
- [ ] Put the new levels through the BL-53 content review
