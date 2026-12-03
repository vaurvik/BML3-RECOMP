# Startup analysis

## TASK-008: Select first subsystem

Select the boot entry and its initialization path for the first bounded subsystem investigation. `SYSTEM.CNF` names the boot target, whose ELF entry is `0x00100008`. Ghidra identifies a register-initializing entry routine and direct call targets documented in [executable analysis](EXECUTABLE_ANALYSIS.md). These observations justify studying startup, not naming callees or claiming a main loop. The source executable SHA-256 is `7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d`.

A prerequisite is resolving the analysis memory-map discrepancy: `readelf -lW` reports the first LOAD at `0x00100000` with file size `0x239800` and memory size `0x2b8180`, so the declared memory-only tail covers `0x00339800?0x003b817f`. The reopened Ghidra project's memory-block list has initialized `SECTION4` at `0x00100000?0x003397ff` and no block at `0x003d2058`, where a prior decompiler warning occurred. Other LOAD entries share `0x003b8180` with different memory sizes. This is an observed mismatch; runtime loading and overlay semantics are not established. It can affect references and decompilation. [TASK-018](tasks/TASK-018.md) will investigate it before deeper callee interpretation. No emulator or game execution was performed.

Validation: GNU readelf 2.42 program headers and a read-only Ghidra 12.2 memory-block listing were independently inspected; original SHA-256 values match the baseline. No REA-backed native analysis was available in the Windows provider profile. The pre-existing empty `docs/GAME_ANALYSIS.md` is left untouched.
