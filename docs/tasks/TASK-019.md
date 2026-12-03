# TASK-019: Examine first startup callee

## Status
Complete.

## Objective
Inspect the direct call from `0x00100198` to `0x00111f68` and identify only evidence-backed behavior.

## Context
See [startup analysis](../STARTUP_ANALYSIS.md) and [executable analysis](../EXECUTABLE_ANALYSIS.md). Memory-only segment mapping is unresolved; the primary and experimental projects differ.

## Dependencies
TASK-007 and TASK-018.

## Scope
A bounded investigation of this callee, its immediate references and direct calls; compare relevant observations between the two projects when possible.

## Out of scope
No implementation, invented names, broad subsystem analysis, or assumptions about runtime overlays.

## Implementation plan
1. Verify the target digest, processor language, incoming call and range.
2. Inspect assembly and references; distinguish raw encoded facts from Ghidra interpretations.
3. Record evidence, confidence, map-dependent differences and follow-up questions.

## Expected files
`docs/STARTUP_ANALYSIS.md` and project-owned scripts if warranted.

## Validation
Cross-check key direct targets with raw instruction words; preserve source hashes and compare relevant map-dependent results.

## Acceptance criteria
- [x] Bounded evidence-backed function notes and uncertainties exist.
- [x] Map limitations and tool warnings are reported.
- [x] Original files remain unchanged and proprietary data is not staged.

## Findings
Recorded five JAL targets and a J target, verified from source words; compared the same 60 code bytes in both projects. See [startup analysis](../STARTUP_ANALYSIS.md).

## Blockers
Semantics and map-dependent decompilation remain unverified; experimental project has no autoanalysis.

## Commits
See Git history for the commit containing this task.
