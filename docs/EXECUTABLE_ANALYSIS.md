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
