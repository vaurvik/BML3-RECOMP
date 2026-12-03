# Startup analysis

## TASK-008: Select first subsystem

Select the boot entry and its initialization path for the first bounded subsystem investigation. `SYSTEM.CNF` names the boot target, whose ELF entry is `0x00100008`. Ghidra identifies a register-initializing entry routine and direct call targets documented in [executable analysis](EXECUTABLE_ANALYSIS.md). These observations justify studying startup, not naming callees or claiming a main loop. The source executable SHA-256 is `7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d`.

A prerequisite is resolving the analysis memory-map discrepancy: `readelf -lW` reports the first LOAD at `0x00100000` with file size `0x239800` and memory size `0x2b8180`, so the declared memory-only tail covers `0x00339800?0x003b817f`. The reopened Ghidra project's memory-block list has initialized `SECTION4` at `0x00100000?0x003397ff` and no block at `0x003d2058`, where a prior decompiler warning occurred. Other LOAD entries share `0x003b8180` with different memory sizes. This is an observed mismatch; runtime loading and overlay semantics are not established. It can affect references and decompilation. [TASK-018](tasks/TASK-018.md) will investigate it before deeper callee interpretation. No emulator or game execution was performed.

Validation: GNU readelf 2.42 program headers and a read-only Ghidra 12.2 memory-block listing were independently inspected; original SHA-256 values match the baseline. No REA-backed native analysis was available in the Windows provider profile. The pre-existing empty `docs/GAME_ANALYSIS.md` is left untouched.

## TASK-018: Memory-map investigation

GNU readelf 2.42 reports the first LOAD as `vaddr=0x00100000`, `filesz=0x239800`, `memsz=0x2b8180`; the file-backed part ends at `0x003397ff` and the declared memory-only tail ends at `0x003b817f`. Twenty subsequent non-empty LOAD entries start at `0x003b8180` with zero file size and varying memory sizes; their largest end is `0x0049d8ff`. The section table includes zero-sized PROGBITS sections for these starts, which Ghidra reported skipping. The shared-address LOAD declarations overlap; their runtime or overlay semantics are unknown. The program-header union is an analytical range, not proof that the loader allocates or initializes all of it simultaneously.

The original Ghidra project has no block covering the first LOAD's memory-only tail or `0x003d2058`. Its initialized SECTION4 ends at `0x003397ff`, which explains why that address is not available from that block; it does not establish the sole cause of the decompiler warning or the correct runtime contents. The extension's `r5900.pspec` declares `rom0` at `0x1fc00000` with length `0x04000000` (ending `0x23bfffff`); this intersects Ghidra's already-created `RAM(uncached)` block `0x20000000?0x21e847ff`, consistent with the reported conflict. These are tool-generated mappings, not validated hardware behavior.

A fresh ignored project `analysis/ghidra/bml3_map_experiment` was imported with the same explicit R5900 language and no autoanalysis. In that separate project only, an uninitialized read/write, non-executable block was added over the contiguous declared LOAD union from `0x00339800` through `0x0049d8ff`. A read-only reopen confirmed the block and original source SHA-256; the original `bml3_r5900` project was not changed by the experiment. The block contains no bytes and does not by itself resolve an attempt to read initialized data, establish permissions, or validate the runtime overlay model. Do not use it as a definitive fix. Investigate a bounded direct callee against both mappings, reporting the differences and uncertainty, before deciding whether to change the primary project.

Original BIN/CUE and extracted executable SHA-256 values matched their baselines after the experiment. Ghidra files remain under ignored `analysis/ghidra/`.

## TASK-019: First direct startup callee

The entry instruction at `0x00100198` encodes JAL `0x00111f68` (TASK-007). In the primary R5900 Ghidra project, the provisional function `FUN_00111f68` occupies `0x00111f68?0x00111fa3`. Ghidra shows stack adjustment and return-address save, then the following direct encoded transfers:

| Instruction address | Transfer | Encoded target |
| --- | --- | --- |
| `0x00111f70` | JAL | `0x00111d40` |
| `0x00111f78` | JAL | `0x00111e58` |
| `0x00111f80` | JAL | `0x00112430` |
| `0x00111f88` | JAL | `0x00109e78` |
| `0x00111f90` | JAL | `0x00112078` |
| `0x00111f9c` | J | `0x001115b8` |

Ghidra displays a NOP delay slot after each JAL, and a stack-restoring instruction in the final jump's delay slot. The five call targets and final jump target were independently decoded from the original little-endian instruction words using the LOAD mapping; the last is a J instruction even though Ghidra classifies its flow as an unconditional call. It is reasonable to describe this as a call sequence, but no semantic name, function prototypes, runtime path, return behavior of callees or subsystem role is established.

Both the primary and unanalysed experimental Ghidra projects report R5900 and identical SHA-256 `7746ceaafd844e3ac74251a0b7f031352569a3ce32c10b2acc8364be4e847119` for the 60 file-backed bytes beginning at `0x00111f68`. This only compares bytes and language, not decompilation or references: the experimental project was not autoanalysed. The added uninitialized block does not cover this code, and the TASK-018 mapping and decompiler warnings remain unresolved. Ghidra 12.2 and Python 3.14.7 were used; the original target and BIN/CUE hashes remain the recorded baseline. Further work should inspect one child at a time, starting at `0x00111d40`, and independently test any semantic hypothesis.
