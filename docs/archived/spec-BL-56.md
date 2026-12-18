# Spec: BL-56 — Game modes completion: daily, endless, sprint, practice, missions, power-ups, adaptive difficulty

> **Story ID:** BL-56  
> **Epic:** EP-06 Premium Quality Roadmap  
> **Status:** 🟦 Todo (spec draft, awaiting approval)  
> **Estimate:** L  
> **Spec created:** 2026-12-18  
> **Mode:** `/agtoosa-spec` combined draft; interview skipped, assumptions documented. Consolidates issues #80, #81, #82, #83, #84, #86, #94. Per-issue detail: `docs/specs/spec-issue-N.md`.

## 1. Requirements

### 1.1 Goal Contract

| Field | Value |
|-------|-------|
| Goal | Finish the game-modes layer that PRs #96, #97 and #98 started so it is measured, fair and consistent with the free-first wedge |
| User outcome | Players get a daily goal, endless, sprint and practice runs, missions and power-ups that feel fair and that adapt to their level |
| Success condition | Every AC below passes; all shipped mode behaviour has tests and analytics events; no mode gates basic play behind payment |
| Proof / evidence | `flutter test` green incl. new engine tests; BL-43 events visible in DebugView; reviewed economy numbers |
| Non-goals | Real-money purchases (BL-05), leagues (BL-58), new puzzle rules (BL-57) |
| Assumptions | Shipped state is as described in the PR bodies of #96–#98; modes keep best scores in SharedPreferences unless a rule below needs `PlayerProgress` |
| Risks | Missions and coins out-earning the 25 free games; clock changes re-granting rewards; adaptive difficulty breaking BL-39 seeded tests |
| Unresolved questions | Daily reward cap (owner number); free-game cost per endless or sprint run; whether campaign levels get power-ups (hearts rule in `PRODUCT-WEDGE.md`) |

### 1.2 User Stories

**As a** player, **I want** a daily challenge, endless, sprint and practice runs **so that** I have reasons to return beyond the campaign.

**As a** player, **I want** missions and power-ups that reward effort **so that** hard puzzles feel winnable, not paywalled.

**As a** player, **I want** difficulty that adapts to my accuracy and speed **so that** puzzles stay challenging without frustration.

### 1.3 Acceptance Criteria (EARS)

| ID | EARS | Priority |
|----|------|----------|
| AC-001 | WHEN two devices open the daily challenge on the same local date THE SYSTEM SHALL generate the same five puzzles | Must |
| AC-002 | WHEN a daily challenge is completed twice on one date, or the device clock is moved back THE SYSTEM SHALL grant its reward once | Must |
| AC-003 | WHEN a daily result is shared THE SYSTEM SHALL produce a spoiler-free string | Should |
| AC-004 | WHEN an endless or sprint run starts THE SYSTEM SHALL apply the documented free-game cost (default: one free game per run) | Must |
| AC-005 | WHEN a practice run is played THE SYSTEM SHALL NOT change campaign progress, XP, streak or free games | Must |
| AC-006 | WHEN a mission completes THE SYSTEM SHALL pay its coins once, inside the atomic result commit, within the owner's daily cap | Must |
| AC-007 | WHEN a campaign level finishes THE SYSTEM SHALL update mission progress as well as game-mode runs | Should |
| AC-008 | WHEN a power-up is used THE SYSTEM SHALL spend it atomically with the result and never take real money before BL-05 | Must |
| AC-009 | WHEN a run has time and accuracy history THE SYSTEM SHALL step difficulty down below 60% first-try accuracy, up above 95%, and nudge by answer time (under ~40% of limit up, over ~85% down), from named constants with no clock or global RNG | Must |
| AC-010 | WHEN a mode starts, ends or a mission completes THE SYSTEM SHALL emit the matching BL-43 analytics event | Must |
| AC-011 | WHEN the player chooses a no-timer experience THE SYSTEM SHALL offer practice mode (no timer) and, if decided, a persisted fun/challenge setting | Could |

### 1.4 Out of Scope

- In-app purchases and coin packs (BL-05).
- Leagues, platform leaderboards, season pass (BL-58).
- New puzzle rules (BL-57).

## 2. Design

### 2.1 Architecture Blueprint

```
Files to create:
  - lib/core/engine/adaptive_difficulty_engine.dart  — pure engine, named constants (#86)
  - lib/core/engine/daily_share_text.dart            — spoiler-free result string (#80)

Files to change:
  - lib/core/engine/game_mode_engine.dart            — free-game cost, reward-once guard, analytics hooks
  - lib/features/modes/**                            — power-up, mission and share UI
  - lib/data/player_progress.dart + adapter          — attempt window (adapter bump + migration test)
  - lib/features/gameplay/gameplay_view_model.dart   — campaign mission progress, power-ups in levels (if approved)

Key interfaces:
  - AdaptiveDifficultyEngine.delta(List<Attempt>): int
  - MissionEngine.applyResult(result): MissionProgress
```

### 2.2 Data Flow

1. A run or level finishes and the result enters the atomic commit (BL-41).
2. The commit updates best score, mission progress, coins and the attempt window together.
3. The adaptive engine reads the window and returns the next difficulty delta.
4. Analytics events fire after the commit succeeds.

### 2.3 Threat Model (STRIDE)

| Threat | Category | Mitigation |
|--------|----------|------------|
| Clock change re-grants daily or mission reward | Tampering | Compare to stored date; integrity checks in `player_progress_integrity.dart` |
| Reward granted from UI code | Tampering | Rewards only inside the atomic commit |
| Coins out-earn free allowance | Elevation of privilege | Daily reward cap from owner |

## 3. Tasks

### 3.1 Task Tree

- [x] **1.** Shipped baseline (#96–#98): daily, endless, sprint, practice, 3+1 missions, power-ups, practice adaptive difficulty
- [ ] **2.** Daily challenge hardening
  - [x] 2.1 Reward-once guard and clock-change test — _Requirements: AC-001, AC-002_
  - [x] 2.2 Spoiler-free share string (`daily_share_text.dart`; share button not yet wired) — _Requirements: AC-003_
- [ ] **3.** Economy and missions
  - [ ] 3.1 Owner supplies daily reward cap and free-game cost per run `[manual]` — _Requirements: AC-004, AC-006_
  - [x] 3.2 Apply free-game cost to endless and sprint — _Requirements: AC-004_
  - [x] 3.3 Confirm practice writes nothing to progress (test) — _Requirements: AC-005_
  - [ ] 3.4 Mission progress from campaign levels, paid in the atomic commit — _Requirements: AC-006, AC-007_
- [ ] **4.** Power-ups
  - [ ] 4.1 Shape hint power-up via `hint_button.dart` — _Requirements: AC-008_
  - [ ] 4.2 Decide power-ups in campaign levels against the hearts rule — _Requirements: AC-008_ `[manual]`
- [ ] **5.** Adaptive difficulty
  - [x] 5.1 Extract `adaptive_difficulty_engine.dart` with constants — _Requirements: AC-009_
  - [ ] 5.2 Persist 10–20 attempt window, adapter bump, migration test — _Requirements: AC-009_ (campaign already keeps a 20-entry `adaptiveHistory`; no adapter change needed, attempt-window type for answer time still open)
  - [ ] 5.3 Add answer-time input and apply to campaign (BL-44) — _Requirements: AC-009_
- [ ] **6.** Analytics and no-timer decision
  - [x] 6.1 BL-43 events for modes and missions — _Requirements: AC-010_
  - [ ] 6.2 Decide whether practice replaces the fun/challenge setting `[manual]` — _Requirements: AC-011_

### 3.2 Wave Plan

**Wave 1 (parallel):** 2.1, 2.2, 3.3, 5.1, 4.1
**Wave 2 (after Wave 1):** 3.2, 3.4, 5.2, 6.1
**Wave 3 (after Wave 2):** 5.3, 4.2

### 3.3 Test Plan

Test plan to be generated by `/agtoosa-spec` Part 4: `docs/AgToosa_TestPlan-BL-56.md`.

## Capability Delta

None yet; fill when approved.
