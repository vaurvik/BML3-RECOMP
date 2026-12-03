# TASK-025: Validate native-recomp prototype

## Status
Complete for the bounded experiment; independent comparison continues in TASK-029.

## Objective
Validate native-recomp prototype.

## Context
See [framework evaluation](../RECOMPILER_EVALUATION.md) and [REA diagnosis](../REA_DIAGNOSTICS.md).

## Dependencies
Priority framework evaluation; TASK-024 remains pending.

## Scope
Reproduce the five-frame prototype from a pinned checkout in persistent ignored storage, then extend and compare it with an independent reference.

## Out of scope
No gameplay or accuracy claims without observed evidence; no large-scale port.

## Implementation plan
1. Review recorded observations and input identities.
2. Pin the source revision and dependencies, reproduce the baseline, capture bounded traces, then select a reference comparison.
3. Record results, uncertainty and follow-up.

## Expected files
docs/RECOMPILER_EVALUATION.md; ignored experiment logs

## Validation
Verify source and target hashes, deterministic configuration, exit status and reference comparison.

## Acceptance criteria
- [x] A reproducible bounded prototype and specific earliest divergence or documented blocker exist.
- [x] Evidence and limitations are documented.
- [x] Originals remain unchanged and proprietary outputs are not staged.

## Findings
The pinned build reproduced five frames, produced visible sampled captures at 120 frames and reached 600 using the framework's existing live translator. The default run halted on missing translated code at frame 359 despite exit 0. See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md).

## Blockers
Independent reference comparison has not been performed; no first behavioral divergence from real PS2 execution is established. Follow-up: [TASK-029](TASK-029.md).

## Commits
See Git history.
