# Spec: issue #46 — BL-25: Physical iPhone TestFlight QA pass

> Source: https://github.com/sky2464/mitoosa/issues/46 · Drafted 2026-12-17 · Status: 🟦 Todo — owner-run, blocked on a TestFlight build



**Problem.** All automated work is done. Twelve owner-run steps on a real iPhone are still open, so the launch gate is not closed.

**Approach.** No code. Follow `docs/qa/iphone-testflight-qa-checklist.md`, fill `docs/qa/iphone-testflight-evidence-template.md` as `docs/qa/iphone-testflight-evidence-<date>.md`, log the gate in `docs/RELEASE-GATES.md`, then mark complete in launch docs and Master-Plan. Existing full spec: `docs/archived/spec-BL-25.md` (AC-001 to AC-014).

**Files.** `docs/qa/*`, `docs/RELEASE-GATES.md`, `docs/Master-Plan.md`, `docs/IPHONE-LAUNCH-READINESS.md`. Guard test: `flutter test test/release/iphone_launch_readiness_test.dart`.

**Acceptance criteria.**
- Steps 3.1 to 3.9, 4.1, 5.1, 5.2 each recorded pass or fail with a screenshot slot filled.
- First game reachable within 60 seconds of cold launch; share bonus +40 granted once per day; offline play works; progress survives force quit.
- Firebase DebugView shows at least one miToosa event within 60 seconds with `FIREBASE_ENABLED=true`.
- Any failure becomes its own issue; gate is closed or explicitly deferred with a blocker.

**Open questions.** Is a TestFlight build available yet (BL-22 task 6.4)? Fresh install only, or also an upgrade-path run? Default: fresh install only.

**Size.** M, owner-executed. Blocked on a TestFlight build.

## Tasks

- [ ] Confirm a TestFlight build exists (BL-22 task 6.4); if not, record the blocker in `docs/RELEASE-GATES.md`
- [ ] Copy `docs/qa/iphone-testflight-evidence-template.md` to `iphone-testflight-evidence-<date>.md`
- [ ] Run steps 3.1–3.9 on a real iPhone, recording pass/fail and a screenshot for each
- [ ] Run steps 4.1, 5.1 and 5.2 (Firebase DebugView with `FIREBASE_ENABLED=true`, offline play, force-quit persistence)
- [ ] File one GitHub issue per failure
- [ ] Close or explicitly defer the gate in `docs/RELEASE-GATES.md`, `docs/IPHONE-LAUNCH-READINESS.md` and `docs/Master-Plan.md`
- [ ] Run `flutter test test/release/iphone_launch_readiness_test.dart`
