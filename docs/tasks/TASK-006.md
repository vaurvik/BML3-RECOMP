# TASK-006: Configure executable analysis environment

## Status
Complete: R5900-aware standalone Ghidra import and project reopen verified; instruction coverage and memory-map conflict remain follow-up limitations.

## Objective
Configure executable analysis environment.

## Context
Phase 2; see the roadmap and initial analysis. Unknowns must remain explicit.

## Dependencies
TASK-005.

## Scope
Choose and configure analysis tools for the observed architecture.

## Out of scope
Do not begin broad system analysis.

## Implementation plan
1. Review the dependency evidence and available tools.
2. Verify processor support and document reproducible project configuration; keep generated projects ignored.
3. Update status and create focused follow-up tasks for newly discovered work.

## Expected files
docs/EXECUTABLE_ANALYSIS.md

## Validation
Reopen a local project and confirm architecture and input hash.

## Acceptance criteria
- [x] Tool versions, configuration and limitations are documented.
- [x] Evidence, uncertainty, tool versions and follow-up work are recorded.
- [x] Original files remain unchanged and proprietary outputs are not staged.

## Findings
Standalone Ghidra 12.2 and Corretto 25 successfully imported and reopened the ELF with Emotion Engine Reloaded v2.1.39 and r5900:LE:32:default; hash and entry matched. See [analysis](../EXECUTABLE_ANALYSIS.md).

## Blockers
REA Windows adapter still rejects this ELF. Standalone Ghidra import reported a rom0 memory-block conflict; investigate its impact before relying on hardware references.

## Commits
See Git history for the commit containing this task.
