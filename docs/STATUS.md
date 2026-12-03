# Status

Updated: 2026-12-03.

- Current phase: 2, executable analysis; REA connected; native analysis provider configuration remains pending.
- Current task: TASK-023 completed; TASK-024 is next.
- Completed: read project instructions; preserved existing layout; recorded BIN/CUE existence and SHA-256 baseline; surveyed environment; created initial documentation, tasks and ignore rules; TASK-001 documented the CUE-declared track; TASK-002 identified an ISO 9660 volume descriptor and root directory; TASK-016 verified the live REA connection; TASK-003 extracted and independently verified 127 files; TASK-004 catalogued executable candidates; TASK-005 identified the boot target as 32-bit little-endian MIPS ELF; TASK-009 documented one MGFD-prefixed resource candidate; TASK-017 corroborated ten bounded TIM2-prefixed ranges; TASK-006 imported and reopened the boot target in standalone R5900-enabled Ghidra; TASK-007 recorded its initial direct control-flow targets; TASK-008 selected startup; TASK-018 isolated the memory-map discrepancy; TASK-019 documented direct transfers; TASK-020 documented two calls to a shared callee; TASK-021 identified its syscall-wrapper pattern; TASK-022 documented direct references to the stored values; TASK-023 verified EE kernel service stubs and mapped their consumers.
- In progress: none.
- Blocked: REA Windows Ghidra adapter rejects ELF targets; standalone Ghidra is available. Its import reported a rom0 conflict and missing declared memory-only LOAD ranges requiring further assessment. bsdtar 3.8.9 and pycdlib 1.22.0 were used for disc extraction and validation; standalone R5900 Ghidra is configured. This does not establish absence elsewhere.
- Confirmed discoveries: original files and hashes are listed in [initial analysis](INITIAL_ANALYSIS.md). The CUE declares one MODE2/2352 track with index 01 at 00:00:00; sector 16 contains an ISO 9660 primary volume descriptor and sector 17 a descriptor terminator. SYSTEM.CNF specifies SLPM_626.43 as BOOT2; candidate details are in [executable analysis](EXECUTABLE_ANALYSIS.md).
- Unknown: physical disc topology, full sector and filesystem integrity, instruction coverage, runtime mapping and overlay semantics, the guarded subsystem role, engine, assets and behavior.
- Validation: original hashes match the initialization baseline; CUE filename, BIN length, ISO descriptor and root extent cross-checked; 127 extracted files matched independent ISO reads; candidate sizes and hashes matched the inventory; REA, pyelftools and raw header checks agreed on MIPS ELF; see [disc analysis](DISC_ANALYSIS.md).
- Latest commit: use `git log -1` to inspect the current commit.
- Recommended next investigation: [TASK-024](tasks/TASK-024.md), identify the operation guarded by the synchronization paths.
