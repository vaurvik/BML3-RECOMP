# TASK-008: Select first subsystem for investigation

## Status
Complete.

## Objective
Select first subsystem for investigation.

## Context
Phase 3; see the roadmap and initial analysis. Unknowns must remain explicit.

## Dependencies
TASK-007.

## Scope
Select one evidence-backed subsystem and define a bounded analysis task.

## Out of scope
Do not assume a subsystem exists or implement it.

## Implementation plan
1. Review the dependency evidence and available tools.
2. Document candidate evidence and create a small follow-up task.
3. Update status and create focused follow-up tasks for newly discovered work.

## Expected files
docs/GAME_ANALYSIS.md; docs/tasks/

## Validation
Check that all claims have references and dependencies.

## Acceptance criteria
- [x] A scoped, verifiable subsystem task is defined.
- [x] Evidence, uncertainty, tool versions and follow-up work are recorded.
- [x] Original files remain unchanged and proprietary outputs are not staged.

## Findings
Selected boot initialization as the bounded subsystem; TASK-018 addresses a memory-map discrepancy before deeper interpretation. See [startup analysis](../STARTUP_ANALYSIS.md).

## Blockers
Memory-only ELF ranges are missing from the current Ghidra memory listing; TASK-018 investigates.

## Commits
See Git history for the commit containing this task.
