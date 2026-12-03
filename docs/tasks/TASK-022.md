# TASK-022: Investigate startup stored values

## Status
Pending

## Objective
Investigate references to `0x002b1390` and `0x002b1394`, where startup stores the results of two calls to the syscall wrapper at `0x001090a0`.

## Context
See [startup analysis](../STARTUP_ANALYSIS.md). Ghidra labels the wrapper CreateSema through an extension pattern; the name and syscall semantics are not independently established.

## Dependencies
TASK-020 and TASK-021.

## Scope
Identify direct references to these two addresses and examine a small, reproducible subset of uses with evidence.

## Out of scope
No implementation, runtime execution, assumptions about semaphore semantics, or broad subsystem analysis.

## Implementation plan
1. Verify source identity and inventory direct references, including analysis limitations.
2. Examine bounded uses and independently corroborate relevant instruction words.
3. Record evidence, competing interpretations, and next tasks.

## Expected files
`docs/STARTUP_ANALYSIS.md`.

## Validation
Cross-check references against instructions and verify original file hashes.

## Acceptance criteria
- [ ] Direct-reference coverage and representative uses are documented.
- [ ] Uncertainty and memory-map limitations are explicit.
- [ ] Original files remain unchanged and proprietary data is not staged.

## Findings
Not started.

## Blockers
None beyond dependencies; missing or indirect references are not proof of absence.

## Commits
None yet.
