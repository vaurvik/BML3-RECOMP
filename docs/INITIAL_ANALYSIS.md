# Initial analysis

Inventory taken 2026-12-03. This is initialization, not disc or executable analysis.

## Confirmed file presence and integrity baseline

| Original relative path | Bytes | SHA-256 |
| --- | ---: | --- |
| `original/Bomberman Land 3 (Japan)/Bomberman Land 3 (Japan).bin` | 683773440 | `8ffb468c087c61fd5e8fddd63fe68c26f84be6f52f6d8fceda70531fadf6acb7` |
| `original/Bomberman Land 3 (Japan)/Bomberman Land 3 (Japan).cue` | 90 | `11b88e48a00d7c9bb304146da4070b258be337f13f570f08abe96c7301d166fe` |

Hashes were computed read-only with `Get-FileHash -Algorithm SHA256`. This baseline establishes current bytes, not authenticity. Do not modify files under `original/`.

## Environment

Windows, PowerShell. On PATH: Node.js v26.14.0, npm 11.21.3, Git 2.55.0.windows.5, Rust 1.99.1, Cargo 1.99.1, Python 3.14.7, Java 21.0.12. Not found on PATH: Ghidra/analyzeHeadless, readelf, objdump, file, strings, 7z, bchunk, isoinfo, xorriso, radare2, rizin, CMake, GCC, Clang and MSVC `cl`. This is a PATH check, not proof of absence elsewhere. Select and verify appropriate tools after identifying actual formats.

## REA

No REA MCP tools are exposed in the current agent session, so there are no capabilities available to inspect or use here. `codex` is not on PATH. REA setup remains pending: the user requested review and approval of the concrete setup plan before applying it; the dry run completed with a plan to update `C:/Users/andre/.codex/config.toml` (backup `config.toml.rea.backup`) and install `C:/Users/andre/.agents/skills/reverse-engineer-anything`. It proposes the current npm-cache REA entry point and detects JAVA_HOME. No Ghidra, IDA, JADX or Kuna provider is configured. Obtain approval, apply the plan, restart/reconnect as required, and inspect the tools actually exposed. Do not claim capabilities until observed. Documentation and checksum work can proceed without REA.

## Unknowns

Disc type, track layout, filesystem, executable identity and format, instruction architecture, engine design, functions, game behavior and asset formats are unknown. Names and file extensions alone do not establish these properties.
