# TASK-016: Connect and verify REA MCP

## Status
In progress: registration installed; reconnect and verify Codex discovery.

## Objective
Connect and verify REA MCP.

## Context
Phase 0; see the roadmap and initial analysis. Unknowns must remain explicit.

## Dependencies
Concrete setup plan approved by user on 2026-12-03.

## Scope
Obtain and review setup dry run, configure Codex, restart or reconnect, and inspect exposed tools.

## Out of scope
Do not claim REA capabilities before observing them.

## Implementation plan
1. Review the dependency evidence and available tools.
2. Run setup only after approval, then document actual exposed tools and versions.
3. Update status and create focused follow-up tasks for newly discovered work.

## Expected files
docs/INITIAL_ANALYSIS.md; docs/STATUS.md

## Validation
Verify registration and invoke an appropriate non-destructive capability if available.

## Acceptance criteria
- [ ] REA connection and observed capabilities are verified, or exact blocker is recorded.
- [ ] Evidence, uncertainty, tool versions and follow-up work are recorded.
- [ ] Original files remain unchanged and proprietary outputs are not staged.

## Findings
REA 7.0.0 setup reported configured_codex and installed_skill. A direct MCP initialize and tools/list returned 274 advertised tools; actual Codex session discovery and an analysis operation remain unverified. Setup reports no configured Ghidra, IDA, JADX, or Kuna provider. A subsequent doctor check reports Codex registration aligned and live server state unknown; the current session still exposes no REA tools.

## Blockers
Current session has not exposed REA; restart/reconnect Codex. Configure an appropriate analysis provider before provider-dependent work.

## Commits
None yet.
