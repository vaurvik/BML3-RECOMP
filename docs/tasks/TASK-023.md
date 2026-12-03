# TASK-023: Investigate startup value consumers

## Status
Complete.

## Objective
Investigate the wrappers at `0x001090e0` and `0x001090c0` reached by the two identified users of `0x002b1390`.

## Context
See [startup analysis](../STARTUP_ANALYSIS.md), especially TASK-021 and TASK-022. Any synchronization interpretation remains a hypothesis.

## Dependencies
TASK-022.

## Scope
Inspect wrapper bytes, direct targets and label provenance; seek independent evidence for their semantics.

## Out of scope
No runtime execution, implementation or unverified subsystem claims.

## Implementation plan
1. Verify source digest, language and instruction boundaries.
2. Inspect each wrapper and compare raw bytes and any extension labels.
3. Document confidence and any missing evidence.

## Expected files
`docs/STARTUP_ANALYSIS.md`.

## Validation
Cross-check words and original hashes; distinguish original symbols from tool labels.

## Acceptance criteria
- [x] Both wrappers and relevant evidence are documented.
- [x] Hypotheses and analysis limitations are explicit.
- [x] Original files remain unchanged and proprietary data is not staged.

## Findings
Verified the syscall stubs, independent PS2SDK service identities, bounded caller/callee edges and memory-map comparison; see [startup analysis](../STARTUP_ANALYSIS.md).

## Blockers
Kernel execution, the exact guarded subsystem, and runtime mapping and overlay semantics remain unverified.

## Commits
See Git history for the commit containing this task.
