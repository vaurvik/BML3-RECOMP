# Roadmap

Current phase: **Phase 2 executable analysis**. Documentation and checksum baseline are established; REA is connected; native provider configuration remains pending. TASK-001 through TASK-008 and TASK-018 through TASK-023 are complete; TASK-024 is next.

| Phase | Objective and tasks | Dependencies | Completion criteria |
| --- | --- | --- | --- |
| 0 Initialization | Preserve originals, record hashes, environment and docs; [TASK-016](tasks/TASK-016.md) connects REA | REA connection verified | Documentation validated, ignore rules verified, original hashes recorded; REA verified or blocker documented |
| 1 Disc analysis | [TASK-001](tasks/TASK-001.md) descriptor, [002](tasks/TASK-002.md) filesystem, [003](tasks/TASK-003.md) extraction, [004](tasks/TASK-004.md) candidates | Initialization, then sequential dependencies | Reproducible validated inventory and evidence-backed candidates |
| 2 Executable | [005](tasks/TASK-005.md) format, [006](tasks/TASK-006.md) tooling, [007](tasks/TASK-007.md) entry flow | Phase 1 candidates | Supported architecture and initial flow documented |
| 3 Systems | [008](tasks/TASK-008.md) select startup; [018](tasks/TASK-018.md) investigate its memory map; [019](tasks/TASK-019.md) inspect one startup callee; [020](tasks/TASK-020.md) inspect one child call; [021](tasks/TASK-021.md) investigate its shared callee; [022](tasks/TASK-022.md) inspect stored values; [023](tasks/TASK-023.md) inspect consumer wrappers; [024](tasks/TASK-024.md) identify the guarded operation | Entry flow | Bounded evidence-backed follow-up tasks |
| 4 Resources | [009](tasks/TASK-009.md) investigate one candidate; [017](tasks/TASK-017.md) examine its structure (complete) | Filesystem inventory | Reproducible observations and follow-ups |
| 5 Strategy | [010](tasks/TASK-010.md) compare approaches | Executable and subsystem evidence | Reviewable decision |
| 6 Runtime | [011](tasks/TASK-011.md) plan first slice | Strategy | Testable implementation tasks |
| 7 Playable | [012](tasks/TASK-012.md) define milestone | Runtime slice | Observable milestone and dependencies |
| 8 Gameplay | [013](tasks/TASK-013.md) plan compatibility slice | First playable | Differential validation plan |
| 9 Localization | [014](tasks/TASK-014.md) examine text | Resource evidence | Evidence-backed text and localization plan |
| 10 Handheld | [015](tasks/TASK-015.md) plan measurements | First playable | Target-specific measurable plan |

Later-phase tasks are provisional planning gates; split them as evidence permits. Blockers: REA Windows Ghidra does not admit ELF; standalone R5900 Ghidra is configured, but its rom0 import conflict and instruction coverage require assessment. ISO 9660 and 32-bit little-endian MIPS ELF are identified; CPU extensions and engine remain unknown. TASK-009 was undertaken ahead of phase 3 because it depends only on the completed filesystem inventory and executable tooling is blocked. TASK-017 completed a bounded analysis of that candidate. **Highest-priority next task:** TASK-024.
