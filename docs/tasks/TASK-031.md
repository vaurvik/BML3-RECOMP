# TASK-031: Validate ship dialogue and transition toward gameplay

## Status
Paused by user priority change; manual playtesting takes precedence.

## Objective
Determine whether the new-game ship sequence advances into an interactive scene, using bounded native runs and a separate no-input control.

## Context and dependencies
TASK-030 selected Bomberman Land, started a new game and reached a shipboard dialogue by frame 3,300. The framework is pinned and the live translation cache is persistent. See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md). Independent fidelity comparison remains [TASK-029](TASK-029.md); TASK-024 remains pending.

## Findings so far
A 3,700-frame run pressed Circle at frame 3,350. The first dialogue disappeared relative to the no-input control, the sequence continued, and another dialogue appeared by sampled frame 3,660. The run reached its frame limit; movement and an interactive state remain unverified.

Further bounded experiments continued through shipboard dialogue and automatic camera changes. A frame-3,700 save state restored identically to the full-run no-input control at frames 3,750, 3,760, 3,780, 3,820 and 3,960; a later frame-4,850 state matched at frames 4,860, 4,920 and 4,980. A completed run reached frame 11,200 and additional dialogue; no directional test was made because gameplay readiness was not established. Private screenshots, input configurations, saves and logs remain under `/home/vaurvik/bml3-native-boot/runs/`. The `frames-12300-livecapture` run was interrupted before a recorded outcome and must not be counted as a completed test. In `frames-6500-livecapture`, a mistyped save path caused the requested state save to fail despite the run reaching its frame limit; the corrected `frames-6501-livecapture` saved successfully and matched sampled captures. Continue this work only when needed for manual playtesting.

## Scope
Record scripted dialogue inputs and captures, compare against a matching control, identify the first demonstrably interactive state, and trace a specific stop if observed. Use fresh private card files and avoid speculative source changes.

## Validation and acceptance
- [ ] Demonstrate a reproducible transition or document a specific blocker.
- [ ] Preserve input, logs, timeout, frames and original hashes.
- [ ] Distinguish native observations from independently verified behavior.
