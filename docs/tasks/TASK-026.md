# TASK-026: Compare Zmbor with Ghidra function map

## Status
Pending.

## Objective
Compare Zmbor with Ghidra function map.

## Context
See [framework evaluation](../RECOMPILER_EVALUATION.md) and [REA diagnosis](../REA_DIAGNOSTICS.md).

## Dependencies
TASK-006 and priority framework evaluation.

## Scope
Export a reviewed function map and rerun an isolated Zmbor translation against the same ELF.

## Out of scope
No blind patches or real game execution.

## Implementation plan
1. Review recorded observations and input identities.
2. Pin upstream and dependencies, compare discovered ranges with Ghidra, classify unhandled events as code, data or unknown.
3. Record results, uncertainty and follow-up.

## Expected files
docs/RECOMPILER_EVALUATION.md; ignored generated files

## Validation
Check raw source offsets, preserve hashes and inspect recompiler diagnostic counts.

## Acceptance criteria
- [ ] The diagnostic causes and limitations are supported by evidence or explicit unknowns.
- [ ] Evidence and limitations are documented.
- [ ] Originals remain unchanged and proprietary outputs are not staged.

## Findings
Not started.

## Blockers
No additional blockers identified; prior evaluation limitations still apply.

## Commits
See Git history.
