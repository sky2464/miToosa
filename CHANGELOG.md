# Changelog

All notable changes to miToosa will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Lighter home** — daily XP goal, seven-day activity strip, "Continue" shortcut to the next track, and quick mode tiles, a level and XP card, and a per-skill breakdown with strongest and focus-on on the Tracks tab

### Changed
- **Calmer look** — flat cards (no backdrop blur), solid bottom bar and header, animated star field removed from the shell; the placeholder accuracy and reaction-time card is gone

### Added (earlier)
- **Header menus** — profile and credits bottom sheets wired from app header (S2-05)
- **Interactive tutorials** — per-track how-to content with interactive demo panel; first visit to a track opens the tutorial, gameplay keeps objective strip and help reopen (BL-24, #47)
- **Daily rewards & engagement** — daily rewards, streak calendar, and achievements reachable from Progress and idle-shell prompts (BL-35, #35)
- **Crashlytics** — privacy-bounded Firebase Crashlytics with global error boundaries; collection follows Settings anonymous-analytics opt-out (BL-37, #37)
- **Five-puzzle sessions** — a session is five puzzles; the active session is persisted so a force-quit resumes without re-charging, and the session summary offers another game as a new charged session (BL-42, #74)
- **Progress recovery** — when a save fails integrity checks, progress is quarantined and a non-dismissible dialog offers recover or start fresh (BL-40)

- **Game-mode hardening** — missions pay once per id even if the clock moves back, endless and sprint cost one free game, spoiler-free daily share text, pure adaptive-difficulty engine, BL-43 mode and mission events (BL-56)
- **Content checks** — independent solvability validator for the seven iToosa rules over 1,000 seeds, `realms.json` validator, dev unlock ignored in release and never saved or rewarded (BL-57)
- **Launch checks** — reminder opt-in tests, privacy docs and in-app copy for local notifications, Start session button tests (BL-59)

### Fixed
- **Start session overflow** — the button no longer overflows at 320pt with 2x text (BL-59)
- **Tracks light mode** — theme-aware `GlassCard`, hero typography, and progress dots via `APTheme` (S2-05)
- **Start session CTA** — removed harsh horizontal line on primary button; hero uses `glow: false` (S2-05)
- **Missing Piece & Number Grid** — puzzles are solvable from visible clues; repeating-pattern generation for Missing Piece and valid positive row-sum answers for Number Grid (BL-39)
- **Corrupted saves** — quarantine invalid progress instead of silently deleting it (BL-40)
- **Settings toggles** — Sound FX, Music, and Haptics preferences persist across cold restart (#48)
- **Level results** — stars, XP, bests, achievements, and heart refuel commit atomically so first-level and concurrent writes are not lost (BL-41)

### Changed
- **Non-color cues** — color-dependent puzzles draw a unique two-letter color code on shapes and describe options and target to screen readers (BL-47, #76)
- **Truthful progress** — removed the fabricated per-skill radar and estimated weekly XP in favour of recorded-results stats, and dropped IQ/neuro claims from copy (BL-45, #75)
- **Modularization** — gameplay screen and player progress split under the 500-line budget, enforced by a test (BL-38, #73, #77)
- **Engagement navigation** — semantic labels and 44pt minimum tap targets on new Progress navigation rows (partial BL-36)
- **Core accessibility** — onboarding, navigation, gameplay, and Settings honor VoiceOver labels, 44pt targets, large text, and reduced motion (BL-36). Physical-device smoke stays a manual gate.

## [1.5.0] — 2026-04-22

### Added
- **Aetheric Pulse Dark design system** — new `AethericPulseDark` token class: Inter font, blue `#3b82f6` + purple `#a855f7` palette, `#0a0d17` surface, 24px glass blur/radius
- **KineticChip** — pill chip widget for stat labels (XP, streak, energy); purple 20% fill with 1px border
- **KineticProgressBar** — 4px gradient progress bar with cyan glow; safe in unbounded contexts via `FractionallySizedBox`
- **GlassCard neonGlow mode** — optional `blueGlow` shadow path for top-3 leaderboard rows and avatar rings
- **AudioService.enabled** — runtime toggle gates all SFX playback; wired to Settings Sound FX toggle

### Changed
- **All screens redesigned** — LoginScreen, WorldMapScreen, ProgressScreen, LeaderboardScreen, SettingsScreen, MainAppShell updated to Aetheric Pulse Dark tokens
- **KineticBackground** — surface updated to `#0a0d17`, single top-center blue radial glow replaces multi-gradient
- **GlassCard** — 24px blur and radius, uniform 1px border, `cardOuter + cardInner` shadow pair
- **MainAppShell nav bar** — 2px top-edge `gradPrimary` active indicator replaces bottom dot
- **`AethericPulse` renamed** to `AethericPulseLight`; `MiToosaTheme.darkTheme` now returns `AethericPulseDark.themeData`
- **`cardInner` shadow** alpha bumped `0x05` → `0x18` (2% → 9.4%, now perceptible)
- **CTA button** in LoginScreen dims to 40% opacity when auth not yet ready

### Fixed
- Settings Sound FX toggle previously repainted `Switch` only; now calls `AudioService().enabled = v`
- `_soundEffectsEnabled` moved from file-level global to `_SettingsBodyState` instance field
- `Switch` in SettingsScreen wrapped in `Material(transparency)` to fix "No Material ancestor" error


### Added
- **Difficulty tiers** — easy, medium, hard, challenge modes with puzzle timers and XP multipliers
- **Session-based gameplay** — 5-puzzle sessions with cumulative XP tracking and session-complete overlay
- **Game over overlay** — shows puzzles solved and XP earned when hearts run out mid-session
- **XP progression gate** — tracks lock until player earns enough per-level XP (7 XP threshold)
- **Difficulty selection sheet** — bottom sheet for choosing difficulty tier before starting a level
- **Run timer overlay** — gradient progress bar with time-label during timed puzzle runs
- **Per-level tracking** — levelXP, levelBestTime, levelBestDifficulty stored per level
- **Daily XP tracking** — dailyXP counter resets each calendar day
- **XP chip** — real-time XP badge in gameplay header during sessions

### Changed
- **Hive schema v6** — added dailyXP, dailyXPDate, levelXP, levelBestTime, levelBestDifficulty fields with backward-compatible migration
- **Integrity hash** — HMAC payload now covers all v6 fields (dailyXP, dailyXPDate, levelXP, levelBestTime, levelBestDifficulty)
- **Hash payload refactored** — list-based assembly for auditability
- **gameplay_screen.dart simplified** — extracted GameOverOverlay, SessionCompleteOverlay, SessionStat, and ShapeRenderer into dedicated files (1298 → 960 lines)
- **_saveProgress race fix** — save now awaited before navigation transition

### Fixed
- `recordLevelDifficulty` now asserts on unknown tier names in debug mode

## [1.3.0] — 2025-07-24

### Added
- **Streak engine** — daily login streak tracking with freeze support and milestone rewards (7, 14, 30, 60, 90, 120, 180, 365 days)
- **Achievement system** — 9 achievements across 5 categories with progress tracking and coin rewards
- **Daily rewards** — 7-day reward cycle (10–100 coins) with claim validation
- **Streak calendar** — visual calendar showing play history, streak count, best streak, and freeze inventory
- **Settings screen** — toggles for haptic feedback, background music, and sound effects
- **Haptics integration** — tactile feedback on correct/wrong answers during gameplay
- **Music lifecycle** — background music pause/resume with app lifecycle and proper cleanup
- **Coin rewards** — earn coins on first-clear of levels via ProgressionEngine
- **Level expansion** — 17 tracks expanded from 10 to 15 levels each
- **Analytics events** — telemetry factories for level_complete, streak_update, achievement_unlocked, daily_reward_claimed
- **Navigation integration** — achievements, daily rewards, and streak calendar accessible from progress screen; streak card tap navigates to calendar from world map

### Changed
- **Hive schema v4** — added streakFreezeCount, streakMilestones, achievementProgress, dailyRewardDay, lastDailyRewardClaim, playHistory fields with backward-compatible defaults
- **Integrity hash** — HMAC payload now covers all v4 fields (unlockedAchievements, achievementProgress, lastDailyRewardClaim, playHistory)
- **Streak logic** — `recordLogin()` now delegates to StreakEngine for consistent freeze handling

### Fixed
- Coin exploit where `isFirstClear` was always true due to save-before-load ordering

## [1.2.0] — 2026-04-17

### Added
- **Onboarding flow** — 3-page guided introduction for new players
- **Progress tracking** — XP, hearts, diamonds, streaks, and levels completed
- **Track selection** — browse levels by category before playing
- **Bottom navigation** — quick access to Tracks, Progress, and Leaderboard tabs
- **Training mode** — easier levels 0–2 for new players
- **Meaningful hints** — tailored to each puzzle rule
- **Hint elimination** — grey out one wrong option per hint
- **Adaptive difficulty** — adjusts to player performance over recent levels
- **Engagement loop** — hearts, diamonds, streak bonuses, and share-to-refuel
- **Local telemetry** — privacy-safe on-device session start/end logging via Hive
- **Encrypted persistence** — AES-256 encrypted Hive box with HMAC integrity

### Fixed
- 5-star rating footer display
- XP display alignment in header
- Timer display in gameplay overlay
- Debug yellow artifact removed

### Changed
- Color palette updated with dopamine-driven aesthetics
- Level bounds validation prevents out-of-range access
- Categories added to `worlds.json` for track grouping

### Technical
- 264 unit and widget tests passing
- Dart analysis: zero errors
- Flutter 3.5.0+, Dart ≥3.5
- iOS 12.0+ · Android 5.0+ · Web (Chrome, Edge, Safari)

### Known Limitations
- Leaderboard is a placeholder (planned for v1.3)
- App Store share URL uses a placeholder until store approval
- Telemetry is local-only; cloud analytics deferred to v1.3

## [1.0.0] — 2026-03-01

### Added
- Initial release of miToosa IQ puzzle game
- Core gameplay engine with multiple puzzle rules
- World and level content system (JSON-driven)
- Basic player progress persistence
