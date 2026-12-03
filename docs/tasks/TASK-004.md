# TASK-004: Identify executable candidates

## Status
Complete.

## Objective
Identify executable candidates.

## Context
Phase 1; see the roadmap and initial analysis. Unknowns must remain explicit.

## Dependencies
TASK-003.

## Scope
Inventory candidate executables based on extracted metadata and evidence.

## Out of scope
Do not assume which candidate is main.

## Implementation plan
1. Review the dependency evidence and available tools.
2. Document names, relevant evidence and uncertainty without including binaries.
3. Update status and create focused follow-up tasks for newly discovered work.

## Expected files
docs/EXECUTABLE_ANALYSIS.md

## Validation
Cross-check candidate metadata with filesystem inventory.

## Acceptance criteria
- [x] Candidate list includes selection criteria and unresolved questions.
- [x] Evidence, uncertainty, tool versions and follow-up work are recorded.
- [x] Original files remain unchanged and proprietary outputs are not staged.

## Findings
SYSTEM.CNF names SLPM_626.43 as BOOT2; BATTLES.ELF and 18 IRX files are additional candidates. See [candidate inventory](../EXECUTABLE_ANALYSIS.md).

## Blockers
None for inventory. Candidate formats and roles remain unknown.

## Commits
See Git history for the commit containing this completed task.
