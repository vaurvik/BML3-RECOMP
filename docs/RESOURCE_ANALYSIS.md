# Resource candidate analysis

## TASK-009: `/MENU/BT_STSLN.MRG;1`

Selected the smallest `.MRG` file in the extracted inventory as a bounded candidate, without assuming the extension proves a container. Its size is 4,496 bytes and SHA-256 is `a1e696df280d665580a241dbd8868422c3eb01584f2fc7b7f2d731fb4f644e2c`, matching the verified extraction inventory.

Confirmed byte observations: offsets `0x00?0x07` are ASCII `MGFD0131`; the little-endian 32-bit integers at offsets `0x08` and `0x0c` are 10 and 4. Bytes at `0x10` begin the null-terminated ASCII string `bt_stsln0.tm2`. The meaning of the integers and string, any member count, boundaries, compression, and actual internal format are unknown. No claim is made that a `.tm2` member has been identified or extracted.

Python 3.14.7 and PowerShell/.NET independently read the prefix, integers, size and SHA-256. REA 7.0.0 `open_binary` returned `target_unavailable` / `unsupported binary format` for this candidate, so no REA structural analysis is claimed. The original BIN/CUE hashes still match the baseline. A follow-up [TASK-017](tasks/TASK-017.md) scopes structural investigation; no proprietary output was added to Git.

## TASK-017: Bounded table hypothesis

For this one file, the value 10 at `0x08` is consistent with an entry count: ten consecutive 32-byte records start at `0x10` and end at `0x150`. Each record contains a 16-byte null-padded name followed by four little-endian 32-bit values. Interpreting the first two integers as file offset and length produces ten consecutive, non-overlapping in-bounds ranges. The first begins at `0x150`, each length is `0x1a0`, and the final range ends exactly at file size `0x1190`. Each range begins with bytes `54 49 4d 32 04 00 01 00` (`TIM2` prefix); each corresponding name ends in `.tm2`. These independent boundary and signature checks support a high-confidence offset/length interpretation for this candidate, but do not establish a universal MRG schema, the TIM2 payload semantics, or the purpose of the other two integers. The integer at header offset `0x0c` remains unexplained. Ten coincidental arbitrary values are less consistent with the contiguous layout and repeated signatures, but the observations do not prove the producer's intent.

Python 3.14.7 walked all candidate records; a separate PowerShell/.NET reader checked all ten ranges and the `TIM2` prefix, confirming the final end equals 4,496 bytes. Original BIN/CUE hashes remain unchanged. No embedded data was extracted and no REA format support was claimed. Future work should examine a structurally different MRG sample and validate bounds before generalizing.
