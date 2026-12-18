# Spec: issue #94 — Fun mode without a timer

> Source: https://github.com/sky2464/mitoosa/issues/94 · Drafted 2026-12-17 · Status: ✅ Shipped in #96 as practice mode (no timer)



**Problem.** The run timer applies to every level, adding time pressure that some players (and accessibility needs) do not want.

**Approach.** Add a persisted setting `playMode` (`fun` | `challenge`, default `challenge`) to `PlayerProgress` or the preferences repository, with a toggle in `settings_screen.dart` and a chooser at first run. In `gameplay_screen.dart` and `gameplay_screen_timers.dart`, skip starting the run timer and do not render `lib/widgets/run_timer_overlay.dart` when fun is selected. The timed diamond bonus is only computed in challenge mode.

**Files.** `lib/data/player_progress.dart` (field and adapter bump) or `audio_preferences_repository.dart`-style prefs repo, `lib/features/settings/settings_screen.dart`, `lib/features/gameplay/gameplay_screen.dart`, `gameplay_screen_timers.dart`, `lib/widgets/run_timer_overlay.dart`.

**Acceptance criteria.**
- Fun mode shows no timer and no timer-expiry failure on any level.
- A fun-mode run cannot earn the timed bonus (unit test on the reward calculation).
- Switching modes takes effect on the next puzzle session, not mid-session.
- Stats and leaderboard submissions record which mode produced them (BL-45); fun-mode scores are not ranked against challenge scores.

**Open questions.** Is fun mode lower reward in general, or only without the time bonus? Recommendation: only the bonus differs. Does the choice live per player or per track? Recommendation: per player.

**Size.** S.

## Tasks

- [x] Practice mode has no run timer or timed bonus
- [ ] Decide whether a global fun/challenge setting is still wanted for the campaign (spec's `playMode`); if not, close #94 as covered by practice
