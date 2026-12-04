# TASK-030: Validate Top Menu input and transitions

## Status
Complete.

## Objective
Use bounded native runs to test menu navigation and a minimal transition beyond the Top Menu.

## Context and dependencies
Pinned ps2-native-recomp reaches the Top Menu after scripted memory-card choices and Start. See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md). Independent accuracy comparison remains [TASK-029](TASK-029.md); [TASK-024](TASK-024.md) is preserved.

## Scope
Use a fresh isolated virtual card per run, record input and captures, compare against a no-input control, and investigate only observed stops or missing services. Do not assume that title or menu graphics establish playable or correct gameplay.

## Findings
The 2,400-frame run reached the Top Menu after Start. A separate 1,600-frame run held Down and changed the highlighted selection, preview and description relative to the no-Down control. A fresh menu control and separate Circle runs selected Bomberman Land, entered the start/continue submenu, selected start, and reached a ship cinematic and dialogue. A cold-cache run timed out during extensive successful on-demand translation; a warmed-cache run reached 3,400 frames. See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md). In-game movement and fidelity remain unverified; follow-up is [TASK-031](TASK-031.md).

## Validation and acceptance
- [x] Record a subsequent transition beyond the menu, or an observed specific blocker.
- [x] Preserve run configuration, stop reason, input events and visual evidence in private persistent storage.
- [x] Record limitations and a focused next step without speculative fixes.
