# Spec: BL-58 — Retention and monetization expansion: season pass, store, leagues, platform leaderboards

> **Story ID:** BL-58  
> **Epic:** EP-03 Retention & Monetization Expansion  
> **Status:** ⬜ Backlog (parked by owner 2026-12-18)  
> **Estimate:** XL  
> **Spec created:** 2026-12-18  
> **Mode:** `/agtoosa-spec` combined draft; interview skipped, assumptions documented. Consolidates issues #87, #88, #89, #90. Per-issue detail: `docs/specs/spec-issue-N.md`.

## Owner decisions (2026-12-18)

- Season pass: **yes**, in scope.
- Leagues: **yes**, in scope.
- Both stay in the backlog for now; do not start until the owner schedules them.
- Not yet decided: season length, price and grace period; whether league competitors may be simulated (if so, labelled per AC-006).

## 1. Requirements

### 1.1 Goal Contract

| Field | Value |
|-------|-------|
| Goal | Grow the shipped coin-based season track and confetti store into a full catalogue, and add leagues and platform leaderboards, in an order the wedge allows |
| User outcome | Players have long-term goals, cosmetics to buy and friendly competition, without basic play ever being gated |
| Success condition | Every Must AC passes; paid items wait for BL-05; competitors are never faked as real people |
| Proof / evidence | Engine tests, rollover tests, store and consent copy review |
| Non-goals | Real-money billing (BL-05 owns it), a backend (BL-04) unless chosen below |
| Assumptions | Shipped: 10-tier free season track and coin-bought confetti palettes (#98) |
| Risks | Monetization before wedge validation; simulated competitors read as deceptive; platform setup is owner-only |
| Unresolved questions | Season length, price, grace period; whether #87 replaces or precedes BL-04 and which score is ranked; whether labelled bot ladders are acceptable for leagues |

### 1.2 User Stories

**As a** player, **I want** a season track and cosmetics **so that** I have things to earn.

**As a** competitive player, **I want** weekly leagues and platform leaderboards **so that** I can compare myself with others.

### 1.3 Acceptance Criteria (EARS)

| ID | EARS | Priority |
|----|------|----------|
| AC-001 | WHEN a season ends or the app was closed across seasons THE SYSTEM SHALL roll over by date and catch up offline without losing unclaimed free tiers | Must |
| AC-002 | WHEN a cosmetic is bought with coins THE SYSTEM SHALL record ownership once, persist it and apply it through design tokens | Must |
| AC-003 | WHEN the store lists items THE SYSTEM SHALL read `assets/content/cosmetics.json` (id, type, rarity, price) | Should |
| AC-004 | WHEN a premium season track or real-money pack is requested before BL-05 THE SYSTEM SHALL NOT offer it | Must |
| AC-005 | WHEN a league week ends THE SYSTEM SHALL compute promotion or demotion from a deterministic ladder seeded by week and tier | Must |
| AC-006 | IF simulated competitors are used THEN THE SYSTEM SHALL label them as such | Must |
| AC-007 | WHEN a score is submitted to Game Center or Play Games THE SYSTEM SHALL pass `leaderboard_score_validator.dart` first and SHALL NOT block play on sign-in | Must |
| AC-008 | WHEN platform leaderboards are enabled THE SYSTEM SHALL reflect them in consent and privacy copy (BL-32) | Must |

### 1.4 Out of Scope

- Billing implementation (BL-05), a custom backend (BL-04).
- Launching any of this before the wedge is validated (`docs/Master-Plan.md`).

## 2. Design

### 2.1 Architecture Blueprint

```
Files to create:
  - assets/content/cosmetics.json, assets/content/season_pass.json
  - lib/features/store/**                 — store screen
  - lib/core/engine/league_engine.dart    — six tiers, ISO-week rollover
  - lib/data/leaderboard_service.dart     — interface, local and platform implementations

Files to change:
  - lib/data/player_progress.dart + adapter  — ownership, equipped, tier, week results (one bump)
  - lib/theme/design_tokens.dart             — cosmetic application
  - docs/PRIVACY-POLICY.md, privacy_disclosure_copy.dart
```

### 2.2 Data Flow

1. Coins or points reach the atomic commit (BL-41); season, store and league state update in it.
2. Store applies ownership to design tokens at startup.
3. Leaderboard service submits validated scores to the platform implementation selected by `defaultTargetPlatform`.

### 2.3 Threat Model (STRIDE)

| Threat | Category | Mitigation |
|--------|----------|------------|
| Forged score submission | Tampering | Score validator before submit |
| Duplicate purchase or tier claim | Tampering | Atomic commit, claimed-set check |
| Deceptive bot competitors | Repudiation | Honest labelling or real cohorts only |

## 3. Tasks

### 3.1 Task Tree

- [x] **1.** Shipped baseline (#98): 10-tier free season track, coin-bought confetti palettes
- [ ] **2.** Decisions `[manual]`
  - [ ] 2.1 Season length, price, grace period — _Requirements: AC-001, AC-004_ `[manual]`
  - [ ] 2.2 #87 vs BL-04, ranked score, bot-ladder policy — _Requirements: AC-006, AC-007_ `[manual]`
- [ ] **3.** Store
  - [ ] 3.1 `cosmetics.json` and ownership persistence — _Requirements: AC-002, AC-003_
  - [ ] 3.2 Themes and profile icons applied through design tokens — _Requirements: AC-002_
  - [ ] 3.3 Store screen — _Requirements: AC-002, AC-004_
- [ ] **4.** Season pass
  - [ ] 4.1 30-tier table and non-coin rewards — _Requirements: AC-001_
  - [ ] 4.2 Offline-safe rollover and skipped-season tests — _Requirements: AC-001_
  - [ ] 4.3 Premium track after BL-05 — _Requirements: AC-004_ `[manual-deferred: BL-05]`
- [ ] **5.** Leagues
  - [ ] 5.1 `league_engine.dart` with bot ladder and tests — _Requirements: AC-005, AC-006_
  - [ ] 5.2 League screen and week-end dialog — _Requirements: AC-005_
- [ ] **6.** Platform leaderboards
  - [ ] 6.1 App Store Connect and Play Games setup (owner) — _Requirements: AC-007_ `[manual]`
  - [ ] 6.2 `LeaderboardService` with local and platform implementations — _Requirements: AC-007_
  - [ ] 6.3 Consent and privacy copy — _Requirements: AC-008_

### 3.2 Wave Plan

**Wave 1:** 2.1, 2.2
**Wave 2 (parallel):** 3.1, 4.1, 5.1, 6.1
**Wave 3:** 3.2, 3.3, 4.2, 5.2, 6.2
**Wave 4:** 6.3, 4.3

### 3.3 Test Plan

Test plan to be generated by `/agtoosa-spec` Part 4: `docs/AgToosa_TestPlan-BL-58.md`.
