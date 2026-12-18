# Spec: issue #92 — Hand-authored themed worlds with linear unlock

> Source: https://github.com/sky2464/mitoosa/issues/92 · Drafted 2026-12-17 · Status: 🟨 Shipped in #96 as 7 realms over 30 tracks; authored levels open



**Problem.** `assets/content/levels.json` has three authored levels, the rest are generated, and all tracks are open. There is no story arc or sense of progress.

**Approach.** Extend `TrackDefinition` in `lib/core/content_provider.dart` with `worldId`, `themeColor`, `unlockAfter`. Add a `worlds.json` schema (the repo already has `assets/content/worlds.json`; confirm how it is used today) and validate in `lib/core/content/catalog_validator.dart`. Eight worlds, fifteen levels each; authored level data goes through the BL-53 content review. World map UI in `world_map_screen.dart` and `world_map_path_screen.dart` shows locked worlds. The unlock rule is based on progress (stars or XP) only, never payment.

**Files.** `lib/core/content_provider.dart`, `lib/core/content/catalog_validator.dart`, `assets/content/{worlds,levels}.json`, `lib/core/engine/progression_engine.dart`, `lib/features/navigation/world_map*.dart`, theme tokens in `lib/theme/design_tokens.dart`.

**Acceptance criteria.**
- Validator fails the build on missing worlds, circular unlocks, unknown rules or unsolvable authored levels.
- World N+1 is locked until the rule is met, and #93 dev mode bypasses it.
- Existing saves migrate: players with progress keep access to what they had.
- Every authored level passes the solvability validators (BL-39).

**Open questions.** Do existing track icons (`track_*.png`) map to worlds or stay as categories? Who authors 120 levels, and what is the review step? Needs BL-53 and BL-46 first.

**Size.** XL; split into schema and validation, one pilot world, then remaining worlds.

## Tasks

- [x] `assets/content/realms.json`, realm sections on the tracks screen, linear unlock after 3 levels in each previous track
- [x] Existing players are never locked out; realm-complete dialog (#97)
- [ ] Validate `realms.json` in `catalog_validator.dart` if not covered
- [ ] Decide whether to author the originally proposed 8 worlds × 15 levels (needs BL-53 review)
- [ ] Per-realm theme colors in the world map UI
