# TASK-030: Validate Top Menu input and transitions

## Status
In progress.

## Objective
Use bounded native runs to test menu navigation and a minimal transition beyond the Top Menu.

## Context and dependencies
Pinned ps2-native-recomp reaches the Top Menu after scripted memory-card choices and Start. See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md). Independent accuracy comparison remains [TASK-029](TASK-029.md); [TASK-024](TASK-024.md) is preserved.

## Scope
Use a fresh isolated virtual card per run, record input and captures, compare against a no-input control, and investigate only observed stops or missing services. Do not assume that title or menu graphics establish playable or correct gameplay.

## Findings
The 2,400-frame run reached the Top Menu after Start. A separate 1,600-frame run held Down and changed the highlighted selection, preview and description relative to the no-Down control. See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md) for commands and evidence. Selection of an entry and transition beyond the menu have not been tested.

## Validation and acceptance
- [ ] Record a subsequent transition beyond the menu, or an observed specific blocker.
- [x] Preserve run configuration, stop reason, input events and visual evidence in private persistent storage.
- [x] Record limitations and a focused next step without speculative fixes.
