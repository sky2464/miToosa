# Spec: issue #100 — Redesign the Start session button

> Source: https://github.com/sky2464/mitoosa/issues/100 · Drafted 2026-12-18 · Status: 🟨 In review (PR #100, stacked on #99; the issue number is the PR itself)

**Problem.** The primary button drew an extra line from its white highlight and inner shadow, and the Start session button looked plain.

**Approach.** Remove the highlight and inner shadow from `PrimaryButton`, which changes every primary button. Cap Start session at 360 wide, centre it, add a play icon and a soft glow. Design options are in the linked artifact on the PR.

**Acceptance criteria.**
- No extra line on any `PrimaryButton`.
- Start session is at most 360 wide, centred, with a play icon and glow.
- Tap target stays at least 44pt (BL-18) and it keeps a VoiceOver label.
- Widget and feature tests pass; web build succeeds.

**Open questions.** Is the glow acceptable with reduced-motion and high-contrast settings? Recommendation: static glow, so yes.

**Size.** XS.

## Tasks

- [x] Remove the highlight and inner shadow in `PrimaryButton`
- [x] Cap width at 360, centre, add play icon and glow
- [ ] Retarget PR #100 to `main` after #99 lands (it is already merged, so check the base)
- [ ] Check every screen that uses `PrimaryButton` for visual regressions
- [ ] Confirm tap target and VoiceOver label in a test
