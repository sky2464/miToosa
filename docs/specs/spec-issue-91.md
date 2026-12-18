# Spec: issue #91 — Local reminder notifications

> Source: https://github.com/sky2464/mitoosa/issues/91 · Drafted 2026-12-17 · Status: ✅ Shipped in #99 (daily 6 pm reminder); follow-ups open



**Problem.** No way to bring players back for the daily reward or to protect a streak, and no server for push.

**Approach.** Add `flutter_local_notifications` and a small `NotificationService` in `lib/core/`. Off by default. Two opt-in kinds: daily reward ready, streak at risk (scheduled for a chosen evening time, cancelled when the player plays that day). Toggle in `settings_screen.dart`. iOS permission is requested only when the player turns it on, with explanatory copy first. The choice is recorded in the consent flow (`analytics_consent_service.dart` and `privacy_preferences_repository.dart`); update the privacy copy (`privacy_disclosure_copy.dart`, `docs/PRIVACY-POLICY.md`, App Privacy answers).

**Files.** `pubspec.yaml`, new service, `lib/features/settings/settings_screen.dart`, `lib/core/engine/streak_engine.dart` and `daily_reward_engine.dart` (read), iOS and Android manifests, privacy docs.

**Acceptance criteria.**
- Fresh install sends no notification and requests no permission.
- Enabling schedules reminders; playing that day cancels the same day's streak reminder.
- Denied permission leaves the toggle off with a path to system settings.
- Notification text contains no pressure language that conflicts with the wedge copy.

**Open questions.** Default reminder time and quiet hours. Android 13+ and exact-alarm permission choice (inexact is enough). Needs BL-32 consent work first.

**Size.** M.

## Tasks

- [x] Settings toggle, off by default; permission asked only on enabling; hidden on web
- [ ] Verify a notification actually arrives on an iPhone and an Android device (not checked in #99)
- [ ] Check an Android build
- [ ] Update `docs/PRIVACY-POLICY.md`, `privacy_disclosure_copy.dart` and App Store privacy answers for local notifications
- [ ] Add the streak-at-risk reminder and a chosen time, if wanted
- [ ] Investigate the `flutter build ios --simulator` Xcode status 255 from #99
