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

On 2026-12-03, the user approved the setup plan and `npx.cmd -y rea-agents@latest setup --client codex --yes --json` configured Codex and installed the shared REA skill. REA 7.0.0 reported the registration and skill aligned, with a backup at `C:/Users/andre/.codex/config.toml.rea.backup`. The registered executable points into the npm cache, so cache cleanup can invalidate it.

An independent local MCP stdio handshake against the registered command returned server `rea` version 7.0.0 and `tools/list` returned 274 advertised tools, including `inspect_native_instruction`, `resolve_native_call_targets`, and `list_procedures`. These are advertised capabilities, not successful binary-analysis tests. After reconnect, Codex successfully invoked REA binary_session: live server 7.0.0 exposes a 274-tool catalog, with built-in artifact and managed inspection capabilities. No native analysis provider is configured. Setup diagnostics reported no configured Ghidra, IDA, JADX or Kuna provider and `environment_healthy: false`. The Ghidra diagnostic requests `GHIDRA_INSTALL_DIR` pointing to Ghidra 12.x >=12.2. Provider-dependent analysis cannot be assumed available; confirm Java and processor support for the chosen Ghidra release and actual executable. Disc descriptor inspection and documentation can proceed without it.

## Unknowns

Physical disc type and topology, complete sector and filesystem integrity, executable identity and format, instruction architecture, engine design, functions, game behavior and asset formats are unknown. An ISO 9660 descriptor was identified; the evidence and CUE-declared track layout are documented in [disc analysis](DISC_ANALYSIS.md). Names and file extensions alone do not establish these properties.
