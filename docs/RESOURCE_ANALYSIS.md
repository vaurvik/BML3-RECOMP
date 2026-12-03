# Resource candidate analysis

## TASK-009: `/MENU/BT_STSLN.MRG;1`

Selected the smallest `.MRG` file in the extracted inventory as a bounded candidate, without assuming the extension proves a container. Its size is 4,496 bytes and SHA-256 is `a1e696df280d665580a241dbd8868422c3eb01584f2fc7b7f2d731fb4f644e2c`, matching the verified extraction inventory.

Confirmed byte observations: offsets `0x00?0x07` are ASCII `MGFD0131`; the little-endian 32-bit integers at offsets `0x08` and `0x0c` are 10 and 4. Bytes at `0x10` begin the null-terminated ASCII string `bt_stsln0.tm2`. The meaning of the integers and string, any member count, boundaries, compression, and actual internal format are unknown. No claim is made that a `.tm2` member has been identified or extracted.

Python 3.14.7 and PowerShell/.NET independently read the prefix, integers, size and SHA-256. REA 7.0.0 `open_binary` returned `target_unavailable` / `unsupported binary format` for this candidate, so no REA structural analysis is claimed. The original BIN/CUE hashes still match the baseline. A follow-up [TASK-017](tasks/TASK-017.md) scopes structural investigation; no proprietary output was added to Git.
