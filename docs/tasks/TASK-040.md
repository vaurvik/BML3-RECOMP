# TASK-040: Experimental English AOT build

Status: bounded boot, English menus and same-variant state restore validated; secondary executable and overlays require follow-up.

- Applied upstream v1.2 to a separate image, verified every changed sector and cross-checked its complete ISO view. Preserved original media hashes.
- Regenerated the boot AOT translation from the patched ELF with no Japanese seeds or cache DLLs. A bounded run reached the English title; a restored run reached the English main menu and Bomberman Land submenu. Two restores matched at a sampled frame.
- A separate Battle Mode attempt loaded and translated the modified `BATTLES.ELF`, but showed a black frame at the limit; no changed overlay execution or battle gameplay is established. Compilation causes significant cold stalls and audio underruns.
- Next: safely precompile or warm English-observed code, investigate the bounded battle result and an actual changed overlay, compare English audio/graphics/input in longer controlled tests, and design explicit cross-variant state isolation. Do not integrate F1 language switching or redistribute patched assets.

Full evidence and reproduction: [localization architecture](../LOCALIZATION_ARCHITECTURE.md).

- Performance follow-up: a 198-entry broad English AOT build eliminated EE misses in the tested startup and restored submenu paths, with pixel-identical sampled captures. A separate English launcher and isolated cache directory are available locally. The translated Kart character-select screen was reached; actual Kart overlay execution and racing remain unverified.
