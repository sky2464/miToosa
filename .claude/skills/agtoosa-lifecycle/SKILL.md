---
name: agtoosa-lifecycle
description: Use when the user asks to plan, spec, build, QA, review, or ship a story/backlog item (BL-xx) in miToosa.
---

# AgToosa lifecycle

Read `docs/AgToosa_Quickref.md` first. Order: spec -> build -> review -> ship. `/agtoosa-next` advances one phase.

- Source of truth: `docs/Master-Plan.md`; context in `docs/Context/`.
- No build without an approved spec; TDD with captured RED/GREEN output.
- Stay inside the spec build scope; new ideas go to the Master-Plan Backlog.
- Stop at each phase boundary and report.
- Verify state with `bash docs/agtoosa-verify.sh`.
