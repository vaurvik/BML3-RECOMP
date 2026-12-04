# Roadmap

Current phase: **Phase 2 executable analysis**, with a user-prioritized bounded native boot experiment ahead of further startup tracing. Documentation and checksum baseline are established; REA is connected; native provider configuration remains pending. TASK-001 through TASK-008 and TASK-018 through TASK-023 are complete; TASK-024 remains pending.

| Phase | Objective and tasks | Dependencies | Completion criteria |
| --- | --- | --- | --- |
| 0 Initialization | Preserve originals, record hashes, environment and docs; [TASK-016](tasks/TASK-016.md) connects REA | REA connection verified | Documentation validated, ignore rules verified, original hashes recorded; REA verified or blocker documented |
| 1 Disc analysis | [TASK-001](tasks/TASK-001.md) descriptor, [002](tasks/TASK-002.md) filesystem, [003](tasks/TASK-003.md) extraction, [004](tasks/TASK-004.md) candidates | Initialization, then sequential dependencies | Reproducible validated inventory and evidence-backed candidates |
| 2 Executable | [005](tasks/TASK-005.md) format, [006](tasks/TASK-006.md) tooling, [007](tasks/TASK-007.md) entry flow | Phase 1 candidates | Supported architecture and initial flow documented |
| 3 Systems | [008](tasks/TASK-008.md) select startup; [018](tasks/TASK-018.md) investigate its memory map; [019](tasks/TASK-019.md) inspect one startup callee; [020](tasks/TASK-020.md) inspect one child call; [021](tasks/TASK-021.md) investigate its shared callee; [022](tasks/TASK-022.md) inspect stored values; [023](tasks/TASK-023.md) inspect consumer wrappers; [024](tasks/TASK-024.md) identify the guarded operation | Entry flow | Bounded evidence-backed follow-up tasks |
| 4 Resources | [009](tasks/TASK-009.md) investigate one candidate; [017](tasks/TASK-017.md) examine its structure (complete) | Filesystem inventory | Reproducible observations and follow-ups |
| 5 Strategy | [Framework evaluation](RECOMPILER_EVALUATION.md); [025](tasks/TASK-025.md) bounded native boot, [029](tasks/TASK-029.md) reference comparison, [026](tasks/TASK-026.md) compare Zmbor discovery, [027](tasks/TASK-027.md) track REA support; [010](tasks/TASK-010.md) compare approaches | Executable and subsystem evidence | Reviewable decision |
| 6 Runtime | [011](tasks/TASK-011.md) plan first slice | Strategy | Testable implementation tasks |
| 7 Playable | [012](tasks/TASK-012.md) define milestone; [030](tasks/TASK-030.md) menu-to-scene transition; [031](tasks/TASK-031.md) ship dialogue and gameplay transition (paused); [032](tasks/TASK-032.md) interactive Windows; [033](tasks/TASK-033.md) early transition stalls; [034](tasks/TASK-034.md) first-visit compilation; [035](tasks/TASK-035.md) broad AOT discovery and validation | Runtime slice | Observable milestone and dependencies |
| 8 Gameplay | [013](tasks/TASK-013.md) plan compatibility slice | First playable | Differential validation plan |
| 9 Localization | [014](tasks/TASK-014.md) examine text; [037](tasks/TASK-037.md) inspect candidate resources; [038](tasks/TASK-038.md) trace a visible description and isolated English proof | Resource evidence | Reusable resource-level localization, fallback, layout and bounded language comparison |
| 10 Handheld | [015](tasks/TASK-015.md) plan measurements | First playable | Target-specific measurable plan |

Later-phase tasks are provisional planning gates; split them as evidence permits. Blockers: REA Windows Ghidra does not admit ELF; standalone R5900 Ghidra is configured, but its rom0 import conflict and instruction coverage require assessment. ISO 9660 and 32-bit little-endian MIPS ELF are identified; CPU extensions and engine remain unknown. TASK-009 was undertaken ahead of phase 3 because it depends only on the completed filesystem inventory and executable tooling is blocked. TASK-017 completed a bounded analysis of that candidate. Current priority is manual validation of the interactive build and cutscene performance; [TASK-029](tasks/TASK-029.md), [TASK-024](tasks/TASK-024.md) and `0x0011d8d8` remain pending.

The user has prioritized a windowed manual-playtesting launcher and cross-platform controller support. Automated dialogue investigation in TASK-031 is paused. A Windows SDL2/Vulkan launcher and configurable dead zone are available; the user confirmed the Xbox controller works. A measured early EE compilation stall was eliminated on the tested warm cache, and enabling cached VU compilation brought a measured ship checkpoint close to 60 FPS; newly reached code can still stall. Full-scene manual verification remains pending. Play! provides preliminary independent startup checkpoints, while PCSX2 and aligned fidelity comparisons remain pending. This is not a gameplay or accuracy claim. Details: [playtest instructions](INTERACTIVE_PLAYTEST.md) and [transition analysis](SCENE_TRANSITION_PERFORMANCE.md).

Current priority: reduce first-visit compilation stalls through evidence-backed precompilation and cache reuse. TASK-034 tested an isolated seeded Windows build; it is not yet validated on the later scene or installed. TASK-031 remains paused, and TASK-024 and the candidate at `0x0011d8d8` remain pending.

Current prioritized path: validate the optional broad AOT build and investigate safe runtime guards and reproducible overlay/VU capture before making it the default; unknown code retains live fallback. TASK-031 remains paused; TASK-024 and `0x0011d8d8` remain pending.

The user considers the successful manual AOT playtest an Alpha 1.0.0 candidate. Preserve this milestone on `main` and continue development on `dev`; verify broader gameplay, controller behavior, modified-code guards and independent reference accuracy before claiming full compatibility.

Windows installation instructions are tracked in [TASK-036](tasks/TASK-036.md) and [INSTALL.md](../INSTALL.md).

The earlier localization priority was to trace an on-screen label or a bounded consumer of `MSG.MGC`. Preserve the existing AOT launcher and Japanese behavior; the F1 language choice remains pending until a reusable translation path works.

A submenu description is now traced to a glyph-index resource and an isolated diagnostic build renders a short English replacement. The next priority is a stable, reversible resource-level implementation with Japanese fallback and layout checks; the frame-specific diagnostic is not a product hook. The F1 choice and the separate `MSG.MGC` reader remain pending.

Current localization priority: [TASK-039](tasks/TASK-039.md) evaluates the existing English patch before further independent resource work. Test its modified ELF and overlays only in a separate AOT build, verify asset permissions, and resolve cross-language save-state behavior before exposing an F1 switch. Preserve TASK-024 and the existing `main` milestone.

[TASK-040](tasks/TASK-040.md) demonstrates a separate English AOT boot/menu variant. Next assess English-specific AOT coverage, secondary-program startup, actual overlay execution and language-bound state compatibility before considering a restart-based selector; retain independent permissions and asset requirements for each language.

The initial English lag was traced to synchronous EE compilation and materially reduced on the bounded startup/menu path by generating a broader patched-ELF AOT build. Continue measuring later English scenes, VU caches and secondary executables without reusing Japanese compiled cache binaries.
