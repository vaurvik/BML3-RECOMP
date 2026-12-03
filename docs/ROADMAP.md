# Roadmap

Current phase: **Phase 0 initialization**. Documentation and checksum baseline are established; REA connection is pending its separately approved setup. Next investigation requires user approval.

| Phase | Objective and tasks | Dependencies | Completion criteria |
| --- | --- | --- | --- |
| 0 Initialization | Preserve originals, record hashes, environment and docs; [TASK-016](tasks/TASK-016.md) connects REA | Setup approval for REA | Documentation validated, ignore rules verified, original hashes recorded; REA verified or blocker documented |
| 1 Disc analysis | [TASK-001](tasks/TASK-001.md) descriptor, [002](tasks/TASK-002.md) filesystem, [003](tasks/TASK-003.md) extraction, [004](tasks/TASK-004.md) candidates | Initialization, then sequential dependencies | Reproducible validated inventory and evidence-backed candidates |
| 2 Executable | [005](tasks/TASK-005.md) format, [006](tasks/TASK-006.md) tooling, [007](tasks/TASK-007.md) entry flow | Phase 1 candidates | Supported architecture and initial flow documented |
| 3 Systems | [008](tasks/TASK-008.md) select one subsystem | Entry flow | Bounded evidence-backed follow-up tasks |
| 4 Resources | [009](tasks/TASK-009.md) investigate one container | Filesystem inventory | Reproducible observations and follow-ups |
| 5 Strategy | [010](tasks/TASK-010.md) compare approaches | Executable and subsystem evidence | Reviewable decision |
| 6 Runtime | [011](tasks/TASK-011.md) plan first slice | Strategy | Testable implementation tasks |
| 7 Playable | [012](tasks/TASK-012.md) define milestone | Runtime slice | Observable milestone and dependencies |
| 8 Gameplay | [013](tasks/TASK-013.md) plan compatibility slice | First playable | Differential validation plan |
| 9 Localization | [014](tasks/TASK-014.md) examine text | Resource evidence | Evidence-backed text and localization plan |
| 10 Handheld | [015](tasks/TASK-015.md) plan measurements | First playable | Target-specific measurable plan |

Later-phase tasks are provisional planning gates; split them as evidence permits. Blockers: REA unavailable in this session; appropriate disc and binary tools not found on PATH. Format, architecture and engine unknown. **Highest-priority next investigation:** TASK-001, after user approval. REA setup (TASK-016) is separately pending review and approval.
