# TASK-003: Extract and inventory filesystem

## Status
Complete.

## Objective
Extract and inventory filesystem.

## Context
Phase 1; see the roadmap and initial analysis. Unknowns must remain explicit.

## Dependencies
TASK-002.

## Scope
Select a reproducible extraction method and create an ignored local file inventory.

## Out of scope
Do not commit proprietary data.

## Implementation plan
1. Review the dependency evidence and available tools.
2. Extract into ignored extracted/filesystem and summarize candidates without copying content into Git.
3. Update status and create focused follow-up tasks for newly discovered work.

## Expected files
docs/DISC_ANALYSIS.md; project-owned extraction scripts if needed

## Validation
Verify extraction against independent listings and original checksums; test Git ignore.

## Acceptance criteria
- [x] Reproducible inventory and extraction validation are documented.
- [x] Evidence, uncertainty, tool versions and follow-up work are recorded.
- [x] Original files remain unchanged and proprietary outputs are not staged.

## Findings
Converted 290720 checked Form 1 sectors to a local ISO view; bsdtar and pycdlib agreed on 136 paths; all 127 extracted files matched independent pycdlib SHA-256 and size. See [disc analysis](../DISC_ANALYSIS.md).

## Blockers
None for this task. Raw sector EDC/ECC and full original disc fidelity were not checked.

## Commits
See Git history for the commit containing this completed task.
