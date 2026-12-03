# Disc descriptor analysis

2026-12-03, TASK-001. Confidence: confirmed for the descriptor's declarations and the observed file size; the descriptor itself has not been corroborated by inspecting disc sectors.

The 90-byte CUE at `original/Bomberman Land 3 (Japan)/Bomberman Land 3 (Japan).cue` declares one binary file named `Bomberman Land 3 (Japan).bin`, one track (`01`) with mode `MODE2/2352`, and `INDEX 01 00:00:00`. The referenced file exists beside the CUE and is 683,773,440 bytes. Dividing that length by 2,352 yields exactly 290,720 units, with remainder zero. This arithmetic is consistent with the declared sector size; it does not verify sector content, exact disc topology, pregaps, physical media, or filesystem format. The descriptor has no other tracks or indices; it does not establish what is absent from the original physical disc.

## Reproduction and validation

Using Windows PowerShell, run `Get-Content -LiteralPath <cue path>` and `Get-ChildItem -LiteralPath <original directory> -File | Select-Object Name,Length`. Calculate `683773440 / 2352` and the remainder; Python 3.14.7 `divmod(683773440, 2352)` returned `(290720, 0)`. `Get-ChildItem original -Recurse -File | Get-FileHash -Algorithm SHA256` returned both original baseline hashes recorded in [initial analysis](INITIAL_ANALYSIS.md). Originals were read only and no proprietary data was extracted.

## Unknowns and follow-up

The full sector structure and filesystem integrity remain unverified; executable identity, format, architecture and engine remain unknown. [TASK-002](tasks/TASK-002.md) investigates the filesystem using evidence and suitable read-only tooling. REA is now connected; Ghidra was not needed to read the descriptor.

## Filesystem identification (TASK-002)

Confirmed: an ISO 9660 volume descriptor sequence is present in the raw image. Read-only Python 3.14.7 inspection of 2,352-byte raw sectors found the primary volume descriptor at sector 16 (raw byte offset 37,632). Its 2,048-byte payload starts at sector offset 24 (raw offset 37,656), with bytes `01 43 44 30 30 31 01`: type 1, `CD001`, version 1. Sector 17 contains `ff 43 44 30 30 31 01`, a descriptor-set terminator. The primary descriptor declares 290,720 logical blocks and a 2,048-byte logical block size; its little- and big-endian copies agree. The root directory record declares extent 22 in both endian forms. Sector 22's first record independently points to extent 22 and has the directory flag set. The declared volume block count also equals the raw image length divided by 2,352.

The checked sectors have the sync bytes `00 ff ff ff ff ff ff ff ff ff ff 00`, mode byte `02`, and identical four-byte subheader copies; this supports the CUE's MODE2/2352 declaration for those sectors. It does not validate every sector, establish the physical original media, or identify the executable. This identifies an ISO 9660 descriptor and root directory, not comprehensive filesystem integrity or the absence of other extensions.

Validation: independently read the same raw offsets with PowerShell/.NET `System.IO.File.OpenRead`, confirming descriptor type, `CD001`, block size, block count, and root-directory extent/flag. Both original SHA-256 hashes matched the initialization baseline after inspection. No files were extracted. Ghidra was not needed for these raw reads. REA MCP is connected, but no specific REA operation was used to infer this filesystem: these are Python and PowerShell observations.

Reproduction: seek to `16 * 2352`, read 2352 bytes, and inspect sector bytes `[24:31]`, `[104:112]`, `[152:156]`, and `[180:190]`; seek to `17 * 2352` and inspect `[24:31]`; at `22 * 2352` inspect the first directory record starting at byte 24. Values are in raw-sector offsets, and multibyte volume fields use paired little- and big-endian encodings. Next: [TASK-003](tasks/TASK-003.md), select a reproducible extraction/inventory method and independently validate it.
