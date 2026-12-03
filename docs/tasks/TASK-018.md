# TASK-018: Investigate executable memory-map discrepancy

## Status
Complete.

## Objective
Determine how the ELF's memory-only LOAD ranges and overlapping segment declarations relate to the current Ghidra project and its warning.

## Context
See [startup analysis](../STARTUP_ANALYSIS.md) and [executable analysis](../EXECUTABLE_ANALYSIS.md). The import omits declared memory-only ranges from the observed block list and reports a separate rom0 conflict.

## Dependencies
TASK-006 and TASK-007; TASK-008 selects the investigation.

## Scope
Inspect program headers, sections, Ghidra memory blocks and relevant importer behavior; test any changes in a separate disposable project or copy.

## Out of scope
No claims about runtime loading without evidence; no original file modification or broad subsystem analysis.

## Implementation plan
1. Cross-check declared segment ranges, overlaps, and relevant section metadata with independent readers.
2. Identify which addresses are missing or conflicting in the current project; evaluate a reversible isolated mapping experiment only if justified.
3. Record evidence, uncertainty and follow-up before applying changes to the primary analysis project.

## Expected files
`docs/STARTUP_ANALYSIS.md` and `docs/EXECUTABLE_ANALYSIS.md`; project-owned utilities if necessary.

## Validation
Compare program headers with Ghidra block ranges and check source and original SHA-256 hashes.

## Acceptance criteria
- [x] Declared and observed ranges, warning implications, and unresolved overlap semantics are recorded.
- [x] Any mapping experiment is isolated, reversible and validated.
- [x] Original files remain unchanged and proprietary data is not staged.

## Findings
Identified missing memory-only LOAD union and tool-generated rom0 overlap; tested an uninitialized union in a separate project. See [startup analysis](../STARTUP_ANALYSIS.md).

## Blockers
Runtime overlap/loading semantics, permissions and the decompiler warning remain unverified; the isolated experiment is not an accepted primary-project fix.

## Commits
See Git history for the commit containing this task.
