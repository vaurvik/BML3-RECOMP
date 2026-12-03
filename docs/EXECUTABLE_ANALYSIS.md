# Executable candidate inventory

## TASK-004 ? 2026-12-03

Selection is based on extracted filesystem metadata, not binary format inspection or execution. TASK-003 independently matched all extracted files against ISO file contents; this task rechecked the sizes and SHA-256 hashes of the items below against `extracted/inventory.json`.

| Candidate | Evidence | Size (bytes) | SHA-256 | Status |
| --- | --- | ---: | --- | --- |
| `/SLPM_626.43;1` | `/SYSTEM.CNF;1` contains `BOOT2 = cdrom0:\SLPM_626.43;1` | 2,334,672 | `7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d` | First candidate for format and architecture analysis. The configuration identifies the boot target; its actual runtime role remains to be verified. |
| `/BATTLES.ELF;1` | Root directory entry and `.ELF` extension | 4,064,208 | `a1e6eb7f1ef970884b5ddcc817b22f212ff1805b035e7b15887e9b42aa14838f` | Secondary candidate; extension does not establish format or use. |
| `/MODULES/*.IRX;1` | 18 files with `.IRX` extension under `MODULES` | Varies | See ignored `extracted/inventory.json` | Potential executable modules; format, purpose and use are unverified. |

The extracted `SYSTEM.CNF` is 57 bytes, SHA-256 `6d6222f7a5defe98e86176159548f8d63164c0d4027de321052aec5197d9cbc9`. Its boot path matches the inventory entry for the extracted file. Its other entries are `VER = 1.02` and `VMODE = NTSC`; neither is interpreted here. Filenames and extensions are evidence for candidate selection only. Other binary data or executables may be embedded in containers or use different names; this is not an exhaustive code inventory.

## Validation and next step

Python 3.14.7 recomputed the size and SHA-256 of the boot configuration, both root candidates and all 18 `.IRX` files and matched them to the independently verified extraction inventory. The original BIN/CUE SHA-256 values still match the baseline in [initial analysis](INITIAL_ANALYSIS.md). No original or extracted files were modified, and no execution was performed. REA was not required to read this metadata and no REA binary-analysis result is claimed.

[TASK-005](tasks/TASK-005.md) should begin with `SLPM_626.43` and determine its actual format and architecture using evidence. The role and format of `BATTLES.ELF`, module architecture, entry points, engine, and behavior remain unknown. Configure a suitable analysis provider when needed; the current REA connection alone does not establish one.

## TASK-005 ? Boot target format and architecture

Confirmed: REA 7.0.0 `open_binary` on the extracted `SLPM_626.43` reported `format: elf`, `architecture: mips`, SHA-256 `7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d`. Independent Python 3.14.7 raw-header parsing and pyelftools 0.33 agree: ELF magic at file offset 0; ELFCLASS32 at 0x04; little-endian ELFDATA2LSB at 0x05; `e_type=2` (ET_EXEC) at 0x10; `e_machine=8` (EM_MIPS) at 0x12; entry field `0x00100008` at 0x18; and flags `0x20924000` at 0x24. pyelftools reports 28 sections and 22 program headers. The header identifies MIPS, but precise CPU extensions, compiler, calling conventions and runtime behavior remain unverified; no specific R5900 implementation should be assumed from this header alone. The entry is a header value, not an analysis of what executes there.

REA `binary_overview` returned `capability_unavailable`: its Windows Ghidra adapter does not support ELF targets in the current profile, and other available provider candidates do not admit MIPS or are not configured. Installing Ghidra on Windows alone therefore does not resolve this REA path. The tool reported the Ghidra provider accepts ELF on a different supported host profile; exact target and processor support still need validation. The active REA target was closed. WSL status reports it is not installed, and no Ghidra was found in the checked common locations; these are environment observations, not a complete system search. Standalone Ghidra on Windows is a possible separate workflow, but its processor support and project reload are not yet verified.

Validation: input SHA-256 matched the inventory; independent pyelftools and raw header values agreed with REA on format and architecture. BIN and CUE hashes still matched the baseline. No game code was executed or altered. TASK-006 remains blocked on a suitable installed analysis environment and verified processor support.

## TASK-006 ? Ghidra environment and R5900 import

Ubuntu 24.04 runs under WSL2; GNU readelf 2.42 decodes the boot ELF flags `0x20924000` as `5900, eabi64, mips3`. These are header declarations, not proof every instruction or runtime behavior conforms. Standalone Windows Ghidra 12.2 with Amazon Corretto 25.0.5.1 starts successfully. Its default ELF import chose `MIPS:LE:64:64-32R6addr:default`, which is not established as appropriate for these flags; the separate unanalysed `bml3_boot` project must not be used as an authoritative decode.

Installed the [Emotion Engine Reloaded extension v2.1.39](https://github.com/chaoticgd/ghidra-emotionengine-reloaded/releases/tag/v2.1.39), release archive SHA-256 `68a5657c54252ebd6075ebeb26d7bdec1881d18da4d053f62d9a040cb1de70c6`, in the user Ghidra 12.2 Extensions directory. A fresh ignored project `analysis/ghidra/bml3_r5900` imported the ELF with `-processor r5900:LE:32:default -cspec default -noanalysis`. Reopening that project and executing a read-only verification script reported the same language and compiler, source SHA-256 `7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d`, and external entry `00100008`. The extension's instruction coverage and correctness are not yet established for this binary.

The importer reported `Failed to add language defined memory block due to conflict: rom0` at `0x1fc00000` (length `0x4000000`), plus skipped empty sections and a zero-length segment. Memory map and overlay implications require examination before relying on hardware-region references. This does not invalidate the observed import/reopen checks, but is an unresolved analysis limitation. REA's Windows Ghidra adapter still does not admit this ELF; this project is accessed directly with standalone Ghidra, not through REA. WSL provides a separate route but has no Linux JDK configured yet, and REA's generic MIPS admission does not establish support for the R5900/EABI64 flags.

Reproduce with `JAVA_HOME` pointing to Corretto JDK 25, Ghidra `support/analyzeHeadless.bat`, a new project in ignored `analysis/ghidra`, and the explicit processor/compiler options above. Reopen the project and compare its program language, compiler, executable SHA-256, and entry point to the recorded values before analysis. Do not force or overwrite the existing project.

## TASK-007 ? Initial entry flow

Ghidra 12.2, Emotion Engine Reloaded v2.1.39, explicit `r5900:LE:32:default`, completed its initial analysis in 57 seconds and saved the ignored project. It warned `Unable to read bytes at ram:003d2058` while decompiling another address; the earlier `rom0` block conflict also remains unresolved. Treat generated disassembly as a tool interpretation, not proof of complete analysis. No original symbols or semantic function names are asserted.

The ELF entry field and Ghidra external entry agree on `0x00100008`. Ghidra's provisional `entry` function spans `0x00100008?0x001001c7`. Its initial instructions are displayed as clearing general and floating-point registers; at `0x0010012c?0x00100144` Ghidra shows a store/conditional-branch loop; syscall instructions occur at `0x00100178` and `0x00100194`. Their purpose and the memory region's role are not established. Ghidra reports direct calls at `0x00100198 ? 0x00111f68`, `0x001001a0 ? 0x00109320`, and `0x001001b8 ? 0x0012b340`, followed by a jump at `0x001001c0 ? 0x00112350`. Delay-slot instructions are part of the actual flow; do not infer high-level signatures or behavior from these references alone.

Independent validation: Python raw little-endian instruction-word checks used the ELF load segment mapping (file offset `0x300` corresponds to virtual address `0x00100000`). The direct JAL/J words at file offsets `0x498`, `0x4a0`, `0x4b8`, and `0x4c0` decode to the four targets above. The ELF and Ghidra entry point agree. This corroborates encoded direct targets, not whether all are executed or how indirect flow behaves. BIN/CUE hashes matched the baseline; source files were not modified. A focused follow-up should assess the import memory-map warning and inspect one callee at a time before naming it or asserting a main loop.
