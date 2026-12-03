# TASK-017: Investigate MGFD candidate structure

## Status
Pending

## Objective
Determine whether the selected MGFD-prefixed candidate contains identifiable entries and validate any inferred boundaries.

## Context
TASK-009 recorded a prefix and unclassified values in `MENU/BT_STSLN.MRG`; see [resource analysis](../RESOURCE_ANALYSIS.md). Their meanings remain unknown.

## Dependencies
TASK-009 and verified extracted inventory.

## Scope
Read the single candidate, inspect plausible table structure and compare offsets and bounds against source bytes.

## Out of scope
No bulk extraction, format assumptions, or proprietary asset publication.

## Implementation plan
1. Verify candidate digest and establish bounds.
2. Test competing interpretations against complete source bytes and document counterexamples.
3. Record only corroborated fields; split further tasks if necessary.

## Expected files
`docs/RESOURCE_ANALYSIS.md`; project-owned analysis utilities only if justified.

## Validation
Cross-check proposed offsets and lengths against bytes and file size; verify the original hashes.

## Acceptance criteria
- [ ] Supported structure or a concrete blocker is recorded with offsets.
- [ ] Alternative interpretations and uncertainty are explicit.
- [ ] Original files remain unchanged and proprietary data is not staged.

## Findings
Not started.

## Blockers
None beyond dependencies.

## Commits
None yet.
