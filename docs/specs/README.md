# Issue specs (drafts)

Drafted 2026-12-17 from open issues; task breakdowns and shipped status added 2026-12-18. See cross-cutting rules in the overview below.

## Recommended order

Everything except #46 and #93 is post-launch per `docs/Master-Plan.md` (extra modes wait for retention evidence). Suggested sequence:

1. **Now (launch support):** #46 TestFlight QA, then #93 developer mode (speeds up #46 and journey tests).
2. **First post-launch wave (low risk, no backend, no money):** #82 practice mode, #94 fun mode, #80 daily challenge, #86 adaptive difficulty (BL-44).
3. **Second wave (engagement loops):** #81 endless and sprint, #83 missions, #91 reminders, #92 themed worlds, #85 new puzzle rules (a few at a time).
4. **Needs a platform decision first:** #87 platform leaderboards, #88 leagues, then monetization items #84, #90, #89 (all blocked on BL-05).

Cross-cutting rules that apply to every spec below:
- Basic play is never gated behind payment (`PRODUCT-WEDGE.md`, economy rule 6).
- Rewards go through the atomic result commit (BL-41), never from UI code.
- Any new `PlayerProgress` field means a Hive adapter version bump and a migration test (`player_progress_adapter.dart`, `player_progress_integrity.dart`).
- Files stay inside the 500-line budget (BL-38); new logic goes in new files.
- New user-visible features need an analytics event (BL-43) and, if they collect or notify, a consent update (BL-32).

## Combined AgToosa specs

The per-issue drafts below are consolidated into four AgToosa specs in `docs/archived/`, with Master-Plan rows BL-56 to BL-59:

- [BL-56](../archived/spec-BL-56.md): game modes completion (#80 #81 #82 #83 #84 #86 #94)
- [BL-57](../archived/spec-BL-57.md): content and tooling (#85 #92 #93)
- [BL-58](../archived/spec-BL-58.md): retention and monetization expansion (#87 #88 #89 #90)
- [BL-59](../archived/spec-BL-59.md): launch verification and polish (#46 #91 #100)

## Status at a glance

PRs #96–#99 shipped much of the post-launch wave. Each spec now ends with a `## Tasks` checklist (`[x]` shipped, `[ ]` open).

| Status | Issues |
|--------|--------|
| ✅ Shipped | #80, #81, #82, #85, #91, #93, #94 (follow-up checks remain in each spec) |
| 🟨 Partly shipped | #83, #84, #86, #89, #90, #92 |
| ⬜ Not started | #87, #88 |
| 🟦 Owner task | #46 |
| 🟨 In review | #100 |

## Index

- [#100 Redesign the Start session button](spec-issue-100.md)
- [#94 Fun mode without a timer](spec-issue-94.md)
- [#93 Developer mode that unlocks every level for QA](spec-issue-93.md)
- [#92 Hand-authored themed worlds with linear unlock](spec-issue-92.md)
- [#91 Local reminder notifications](spec-issue-91.md)
- [#90 Cosmetics and store catalogue](spec-issue-90.md)
- [#89 Season pass with free and premium tracks](spec-issue-89.md)
- [#88 Weekly leagues with promotion tiers](spec-issue-88.md)
- [#87 Game Center and Google Play Games leaderboards](spec-issue-87.md)
- [#86 Per-rule adaptive difficulty using answer time](spec-issue-86.md)
- [#85 New puzzle types (rotation, rule discovery, analogy, trajectory, wave, pendulum)](spec-issue-85.md)
- [#84 Power-ups (shape hint, 50/50, time freeze, second chance)](spec-issue-84.md)
- [#83 Daily and weekly missions](spec-issue-83.md)
- [#82 Practice mode for one puzzle rule](spec-issue-82.md)
- [#81 Endless and timed sprint modes](spec-issue-81.md)
- [#80 Daily challenge](spec-issue-80.md)
- [#46 BL-25: Physical iPhone TestFlight QA pass](spec-issue-46.md)
