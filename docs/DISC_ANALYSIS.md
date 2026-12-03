# Disc descriptor analysis

2026-12-03, TASK-001. Confidence: confirmed for the descriptor's declarations and the observed file size; the descriptor itself has not been corroborated by inspecting disc sectors.

The 90-byte CUE at `original/Bomberman Land 3 (Japan)/Bomberman Land 3 (Japan).cue` declares one binary file named `Bomberman Land 3 (Japan).bin`, one track (`01`) with mode `MODE2/2352`, and `INDEX 01 00:00:00`. The referenced file exists beside the CUE and is 683,773,440 bytes. Dividing that length by 2,352 yields exactly 290,720 units, with remainder zero. This arithmetic is consistent with the declared sector size; it does not verify sector content, exact disc topology, pregaps, physical media, or filesystem format. The descriptor has no other tracks or indices; it does not establish what is absent from the original physical disc.

## Reproduction and validation

Using Windows PowerShell, run `Get-Content -LiteralPath <cue path>` and `Get-ChildItem -LiteralPath <original directory> -File | Select-Object Name,Length`. Calculate `683773440 / 2352` and the remainder; Python 3.14.7 `divmod(683773440, 2352)` returned `(290720, 0)`. `Get-ChildItem original -Recurse -File | Get-FileHash -Algorithm SHA256` returned both original baseline hashes recorded in [initial analysis](INITIAL_ANALYSIS.md). Originals were read only and no proprietary data was extracted.

## Unknowns and follow-up

The actual sector structure and filesystem remain unverified; executable identity, format, architecture and engine remain unknown. [TASK-002](tasks/TASK-002.md) investigates the filesystem using evidence and suitable read-only tooling. REA is not currently exposed as a connected tool, and Ghidra is not needed to read the descriptor.
