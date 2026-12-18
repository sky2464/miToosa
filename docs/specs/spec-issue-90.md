# Spec: issue #90 — Cosmetics and store catalogue

> Source: https://github.com/sky2464/mitoosa/issues/90 · Drafted 2026-12-17 · Status: 🟨 Small version shipped in #98 (confetti palettes for coins); catalogue open



**Problem.** Coins have no spending outlet that leaves gameplay fair.

**Approach.** Cosmetics as data (`assets/content/cosmetics.json`: id, type, rarity, price, asset or token set). Ownership and equipped items in `PlayerProgress`. Apply through the existing theme tokens (`lib/theme/design_tokens.dart`, the three themes). A store screen under `lib/features/store/`. Coin purchases of cosmetics need no billing. Real-money packs wait on BL-05's billing plugin choice.

**Files.** New asset JSON and store feature folder, `lib/theme/*`, `lib/data/player_progress.dart`, settings or profile entry point.

**Acceptance criteria.**
- Owned items persist and apply after restart; unowned items cannot be equipped.
- No cosmetic changes puzzle difficulty, timing or rewards.
- Coin spend is atomic and cannot go negative.
- Real-money items stay hidden until BL-05 ships.

**Open questions.** Four rarities and which categories ship first? Recommendation: themes and profile icons first (assets exist: avatars, themes). Do after the wedge is validated.

**Size.** L. Blocked on BL-05 for paid items only.

## Tasks

- [x] Confetti palettes bought with coins
- [ ] Move to `assets/content/cosmetics.json` (id, type, rarity, price)
- [ ] Add themes and profile icons first, applied through `design_tokens.dart`
- [ ] Ownership and equipped items persisted (adapter bump if it moves into `PlayerProgress`)
- [ ] Full store screen under `lib/features/store/`
- [ ] Real-money packs wait for BL-05
