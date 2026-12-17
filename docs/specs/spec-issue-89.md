# Spec: issue #89 — Season pass with free and premium tracks

> Source: https://github.com/sky2464/mitoosa/issues/89 · Drafted 2026-12-17 · Status: 🟦 Todo (draft, not reviewed)



**Problem.** No long-run, optional progression system.

**Approach.** Season state (id, start, end, XP, claimed tiers) in `PlayerProgress`. A 30-tier table in `assets/content/season_pass.json`. Free track always claimable; premium track unlocks through the VIP/IAP work. Rewards: coins, hints, streak freezes, XP boosts, cosmetics (#90). Screen under `lib/features/season_pass/`. Season rollover must be date-based with an offline-safe catch-up.

**Files.** New engine, JSON, feature folder, `player_progress.dart` and adapter, hooks into the atomic result commit.

**Acceptance criteria.**
- Free tiers claimable by everyone; premium rewards locked without entitlement and granted retroactively when it is bought.
- Claiming is idempotent; season end leaves unclaimed free rewards claimable for a grace period (owner decision).
- XP source is the atomic commit only.
- Basic play is never gated (PRODUCT-WEDGE).

**Open questions.** Season length, price, grace period, and whether to run one at all before BL-05. Do not start before #90 and BL-05.

**Size.** XL. Post-validation only.
