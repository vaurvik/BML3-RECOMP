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

## TASK-020: First startup child `0x00111d40`

Ghidra 12.2 with `r5900:LE:32:default` identifies provisional `FUN_00111d40` spanning `0x00111d40?0x00111d87`; its incoming-reference listing reports the call at `0x00111f70`. This is a tool-derived boundary and reference inventory, not proof of all possible indirect callers. Its displayed instructions reserve `0x50` stack bytes, save the return address, write 1 into several stack offsets, and make two JAL transfers to `0x001090a0`, with `a0` set to `sp` and `sp+0x20` respectively. The first call's delay slot stores 1 at `sp+0x24`; the second call's delay slot stores the first returned `v0` to `0x002b1390`. After the second returns, the code stores its `v0` to `0x002b1394` and returns via `jr ra` with stack restoration in the delay slot. This describes the decoded instruction sequence conditional on normal call return; the callee's semantics, argument structure and stored values remain unknown.

Python 3.14.7 independently read the little-endian words from the ELF LOAD mapping: the incoming JAL at file offset `0x12270` targets `0x00111d40`; JAL words at offsets `0x1205c` and `0x1206c` both target `0x001090a0`. Words at `0x12070` and `0x1207c`, together with their preceding LUI instructions, support the two write addresses. These addresses are within the initialized `SECTION4` block, but subsequent interpretation may still depend on the unresolved memory-only LOAD mappings and rom0 conflict described in TASK-018. REA native provider was not used for this Windows ELF. Source executable and original BIN/CUE SHA-256 hashes matched the recorded baselines; no game code was run.

High confidence: encoded calls and the displayed sequential stores. Unknown: the shared callee, parameter meaning, whether values correspond to particular resources or subsystems, indirect callers, and runtime behavior. [TASK-021](tasks/TASK-021.md) investigates the shared callee without assigning a name in advance.

## TASK-021: Shared callee `0x001090a0`

Ghidra 12.2 with the R5900 extension identifies a function at `0x001090a0?0x001090af` and labels it `CreateSema`. The four decoded instructions are `li v1,0x40`, `syscall 0`, `jr ra`, and a NOP delay slot. Python 3.14.7 independently read words `0x24030040`, `0x0000000c`, `0x03e00008`, and `0x00000000` at ELF file offsets `0x93a0?0x93af`. The body contains no direct JAL instructions; actual syscall behavior, effects, errors, and runtime execution are not established by static decoding.

The installed Emotion Engine Reloaded v2.1.39 pattern file `data/patterns/r5900_LE_patterns.xml` associates exactly these 16 bytes with `funcstart label="CreateSema"`. Therefore the label is an extension pattern label, not evidence of an original executable symbol. The wrapper's semaphore-creation role is a plausible hypothesis based on that external pattern, not yet independently confirmed. In particular, the two values stored by TASK-020 should not yet be asserted to be semaphore identifiers.

Ghidra's incoming reference inventory includes the independently verified caller sites `0x00111d5c` and `0x00111d6c`, and many other direct callers; this inventory is analysis-dependent and may omit indirect references. The wrapper's code is in file-backed SECTION4; uninitialized LOAD mappings and the rom0 conflict remain unresolved and can affect broader analysis. The original ELF and BIN/CUE hashes matched their recorded baselines. Further work should investigate the use of the two stored values and seek independent evidence for syscall 0x40 before promoting the hypothesis.

## TASK-022: References to stored startup values

A Ghidra 12.2 reference-manager query in the primary analysed project reported three direct references to `0x002b1390`: the startup write at `0x00111d70` and reads at `0x0011e474` and `0x0011e4d0`. For `0x002b1394`, it reported only the startup write at `0x00111d7c`. These are the references currently present in this analysed database, not a complete inventory of indirect, dynamically computed or undiscovered uses.

Ghidra identifies the first read inside provisional `FUN_0011e428` (`0x0011e428?0x0011e4a3`): on one conditional path the instruction at `0x0011e474` loads the value into `a0` in the delay slot of a JAL at `0x0011e470` to `0x001090e0`. The second read is in provisional `FUN_0011e4a8` (`0x0011e4a8?0x0011e4f3`): when its decremented value at `0x002b4564` is zero, it loads `0x002b1390` into `a0` and later jumps to `0x001090c0`. It also writes `-1` to `0x002b4560`. These are static control-flow interpretations, not proof these paths execute or of the target functions' purposes.

Python 3.14.7 independently checked the relevant raw instruction words. The LUI/LW pairs decode to `0x002b1390`; JAL at `0x0011e470` encodes `0x001090e0` and J at `0x0011e4e0` encodes `0x001090c0`. The latter is a J instruction even though Ghidra labels its reference as an unconditional call. Both target addresses lie in file-backed code. The startup values may participate in synchronization, but their identity and syscall semantics remain hypotheses; see TASK-021. Ghidra's unresolved memory-only LOAD mapping and rom0 conflict still limit analysis. The executable and original BIN/CUE hashes matched the recorded baselines.
