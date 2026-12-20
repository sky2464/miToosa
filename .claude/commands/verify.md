---
description: Run the full PR gate (format, analyze, test, guards)
---

Run `bash scripts/verify-pr.sh $ARGUMENTS` and report each failing step with its output. Fix only what the failures point to, then re-run only the failed step. Do not skip or quarantine tests.
