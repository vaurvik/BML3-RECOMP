# TASK-029: Compare native boot with an independent reference

## Status
In progress: preliminary independent Play! checkpoints captured; aligned comparison and PCSX2 remain pending.

## Objective
Identify the earliest reproducible mismatch between the pinned native prototype and an independent PS2 reference.

## Context and dependencies
See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md). TASK-025 produced bounded captured frames and addressed the observed frame-359 missing-code stop using existing configuration. TASK-024 and candidate `0x0011D8D8` remain pending.

## Scope
Configure a suitable independent reference using the same legally obtained game and required firmware. Capture startup events and images near the native observations, accounting for differences in boot sequence and frame timing. Compare EE and kernel activity first, then IOP, disc, DMA, VIF/VU, GIF and GS as evidence directs. Preserve independent logs and do not infer correctness from a matching logo alone.

## Validation and acceptance
- [ ] Document reference revision, configuration, input hashes and any unavailable dependencies.
- [ ] Capture comparable bounded checkpoints and identify the earliest supported difference, or document a specific reference blocker.
- [ ] Propose the smallest testable follow-up; do not make speculative game-specific changes.
- [ ] Preserve original and extracted proprietary data outside Git.

## Findings and blocker
Play! 0.70, using its built-in HLE BIOS and the same extracted disc, displayed the Hudson logo sequence and initial save-data prompt, also seen in the native experiment. The captures are not frame-aligned and do not establish visual, timing or behavior accuracy. PCSX2 and a user-dumped PS2 BIOS are unavailable; the user requested that work continue without them. See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md) for versions, paths and commands.
