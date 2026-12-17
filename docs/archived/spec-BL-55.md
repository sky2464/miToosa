# Spec: BL-55 — Playable-game readiness (umbrella)

> **Story ID:** BL-55
> **Epic:** EP-01 (umbrella over EP-01/02/04/06 backlog)
> **Status:** 🟦 Todo (draft — awaiting owner approval; no code changed)
> **Estimate:** XL (umbrella; delivered through the child stories below)
> **Clarity:** `needs-interview` (all decisions answered; awaiting approval)
> **Spec created:** 2026-12-14

## Context

Navid reported that the QR code on the multiplayer host screen is stuck on a spinner, and asked for a plan covering everything that must be fixed or built before the game is fully playable. This spec answers both. It does not change code. Finding evidence is from reading the repo at `main` (509f316). `flutter` is not installed in the authoring container, so **no test run was done**; the Master-Plan's green-test claim is unverified (WP-0 re-establishes it).

### Plan-Mode Spec Interview (findings)

#### Inferred (≥80% — no question asked)

| Checklist area | Finding |
|----------------|---------|
| QR spinner cause | `qr_host_screen.dart:130` shows the spinner while `state.qrUrl == null`. `_LocalSessionNotifier.startHosting()` (`local_session_provider.dart`, ~L113-139) only creates a session id, player map and expiry. It never creates `LocalNetworkServer`, starts it, or sets `hostIp`, `hostPort` or `qrUrl`. The spinner can never clear. |
| Second QR defect | The QR embeds `assets/images/app_icon.png` (`qr_host_screen.dart:135`). That file does not exist in `assets/images/`, and `pubspec.yaml` does not list the directory. Once `qrUrl` is set, the host screen would error. |
| Web | `local_network_server.dart` imports `dart:io`; hosting cannot work on web. |
| Scope intent | `docs/Context/product.md` non-goal: "No real-time multiplayer". `LP-01` is formally deferred (`docs/archived/deferral-LP-01.md`), which says local play is "gated from primary navigation". In fact `settings_screen.dart:305-322` still shows an "Experimental → Local play (POC)" row that opens the screen. The deferral is not enforced. |
| Already shipped | BL-39, 40, 41, 42 (five-puzzle session), 45 (truthful stats), 47 (non-color cues) are merged. Remaining backlog is listed in WP-2 to WP-6. |

#### Asked & confirmed

| Q# | Question | Answer |
|----|----------|--------|
| Q1 | Multiplayer for v1.5.1: hide, build, or "coming soon"? | **Hide it** (Navid, 2026-12-14). WP-1 uses the hide path. |
| Q2 | Is web a supported target or dev preview only? | **Dev preview now; supported target later** (Navid, 2026-12-15) |
| Q3 | Does TestFlight QA (BL-25) wait for the five-puzzle work and the stage-2 polish? | **Wait** (Navid, 2026-12-15): BL-25 TestFlight QA runs after WP-1 to WP-4; step 3.3 reworded for five puzzles. |

#### Documented assumptions

- iPhone App Store launch (v1.5.1) is the definition of "fully playable"; Android, macOS and web are best-effort. Assumed from `Master-Plan.md` charter.
- Findings that need a device (performance, VoiceOver, simulator build) are marked "verify"; they are not confirmed defects.

## Goal Contract

**Goal:** A player on a physical iPhone can install, complete onboarding, play full five-puzzle sessions across all tracks, see correct rewards and statistics, with working sound and no dead-end screens, and the build can be submitted to the App Store.

**Done when:** every Must criterion below is met and evidence is recorded in `docs/release/` or the BL-25 evidence file.

## Findings

| # | Finding | Evidence | Severity | Status |
|---|---------|----------|----------|--------|
| F1 | Multiplayer host screen spins forever | see Context | P0 (dead end) | Confirmed in code |
| F2 | Missing QR embed asset `app_icon.png` | `qr_host_screen.dart:135` | P0 if F1 is built; moot if hidden | Confirmed in code |
| F3 | Settings exposes the deferred LP-01 screen | `settings_screen.dart:305-322` vs deferral doc | P0 | Confirmed in code |
| F4 | Test baseline unverified | no Flutter SDK in authoring container | P0 | Needs run |
| F5 | iOS simulator build fails an architecture check | reported by prior session | P1 | **Verify** (not reproduced here) |
| F6 | macOS deployment target 10.15 | `macos/Runner.xcodeproj/project.pbxproj` L570, 652, 702 | P2 | Confirmed; check against plugin minimums |
| F7 | Web release build fails on icon font | reported by prior session | P2 (web is not launch scope) | **Verify** |
| F8 | SFX are sine-wave test tones; no production audio | `assets/audio/README.md:14-15` | P1 | Confirmed (BL-34) |
| F9 | Difficulty is not adaptive; no content review | Master-Plan BL-44, BL-53 | P1/P2 | Open |
| F10 | No real product analytics or device-performance data | BL-43, BL-49 | P1 | Open |

## Work packages

Each criterion is Must (blocks launch), Should (launch-quality), or Could.

### WP-0 — Build health (first)
- **Must:** `flutter pub get`, `dart analyze lib test` and `flutter test` run clean on `main`; record the real test count in Master-Plan.
- **Must:** iOS simulator and device builds succeed (resolve F5).
- **Should:** macOS target raised to what plugins require (F6).
- **Could:** web release build fixed (F7); web is dev preview only for v1.5.1 and becomes a supported target later.

### WP-1 — Remove the multiplayer dead end (decided: hide)
- **If hide (recommended):** **Must** remove the Settings row (F3); keep `lib/features/local_play/` parked per LP-01; add a widget test that Settings has no Local-play entry; update `deferral-LP-01.md` to say the entry is removed.
- **If coming soon:** **Must** replace host/scan screens with a static page; no spinner, no network code reachable.
- **If build:** new epic. **Must** start the server in `startHosting` and set `hostIp`, `hostPort`, `qrUrl`; show an error state with retry instead of an endless spinner; add the QR asset (F2); iOS `NSLocalNetworkUsageDescription` and camera usage strings; host/guest tests per `spec-LP-01.md`; web guarded by `kIsWeb`. Estimate L-XL; moves v1.5.1 launch.
- **Must in every option:** no screen in the app shows an unbounded spinner (add a timeout and error state to the host screen if it stays reachable).

### WP-2 — Core gameplay completeness
- **Must:** BL-24 interactive how-to demos so every rule is learnable.
- **Must:** BL-34 production SFX and persisted sound/haptic preferences; remove the dead Music control.
- **Should:** BL-44 working adaptive difficulty; BL-53 reviewed content and replay variety.
- **Should:** a full regression pass of the five-puzzle session (BL-42) across all 23 rules: start, resume after force-quit, finish, "another game", daily limit of 25, +40 share bonus once.

### WP-3 — Truthful stats and analytics
- **Should:** BL-43 real analytics instrumentation (opt-out respected); BL-45 already shipped, verify on device.

### WP-4 — Visuals and assets
- **Should:** BL-46 cohesive Aetheric Pulse visual system; BL-48 coordinated animation, SFX and haptics; BL-52 production asset inventory.

### WP-5 — Device QA and performance
- **Must:** BL-25 TestFlight QA (reword step 3.3 from three rounds to the five-puzzle session); close the deferred manual smokes listed in Master-Plan "Manual / Deferred Tasks".
- **Should:** BL-49 performance baselines on a physical iPhone; BL-50 native journey tests; BL-36 device accessibility smoke (VoiceOver, Dynamic Type, Reduce Motion).

### WP-6 — App Store submission
- **Must:** BL-26 privacy and support URLs published, screenshots captured, listing completed; BL-22 App ID, Firebase project, Archive to TestFlight to submit; BL-51 release and support operations.
- **Could:** BL-54 localization readiness, BL-04 leaderboard and BL-05 VIP stay post-launch.

## Suggested order

1. WP-0 (know the baseline) and WP-1 (remove the dead end) in parallel; both are small if multiplayer is hidden.
2. WP-2 Must items, then WP-3 and WP-4.
3. WP-5 TestFlight QA once WP-1 to WP-4 Musts land, so QA runs once against the real build.
4. WP-6 submission.

## Risks

- Choosing "build" for multiplayer roughly doubles remaining scope and adds iOS privacy review.
- F5 and F7 come from the prior session and are not reproduced; they could be larger or smaller than stated.
- Device-only findings (performance, accessibility) cannot be closed without a physical iPhone.
- Manual steps (Apple Developer, ASC, TestFlight) are owner-executed and set the calendar.

## Open decisions

1. ~~Multiplayer for v1.5.1~~ — decided: hide.
2. ~~Web~~ — decided: dev preview now, supported target later.
3. ~~TestFlight QA timing~~ — decided: waits for WP-1 to WP-4.

## Approval gate

Not approved. `/agtoosa-ship check` must not pass until the owner approves this spec and answers the open decisions. Child stories get their own specs where none exist.
