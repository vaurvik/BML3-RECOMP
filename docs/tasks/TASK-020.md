# TASK-020: Examine first startup child call

## Status
Complete.

## Objective
Investigate the direct target `0x00111d40` called from `0x00111f70`, without assuming its purpose.

## Context
See [startup analysis](../STARTUP_ANALYSIS.md), including unresolved memory-map and decompiler limitations.

## Dependencies
TASK-019.

## Scope
Inspect this one function, its callers, direct callees and relevant data references.

## Out of scope
No implementation, broad subsystem analysis or unsupported semantic naming.

## Implementation plan
1. Verify executable identity, function boundaries and the incoming instruction.
2. Examine instructions and bounded references; corroborate key interpretations with bytes and any relevant mapping.
3. Record evidence, confidence, unknowns and any further small tasks.

## Expected files
`docs/STARTUP_ANALYSIS.md` and project-owned utilities only when useful.

## Validation
Cross-check addresses and raw instruction words; confirm original hashes and report tool warnings.

## Acceptance criteria
- [x] Function observations and evidence are recorded with confidence.
- [x] Memory-map limitations and uncertainties are explicit.
- [x] Original files remain unchanged and proprietary data is not staged.

## Findings
Mapped the function and its two calls to 0x001090a0; independently checked call/store words. See [startup analysis](../STARTUP_ANALYSIS.md).

## Blockers
Shared callee semantics and runtime behavior remain unknown; TASK-021 investigates.

## Commits
See Git history for the commit containing this task.
