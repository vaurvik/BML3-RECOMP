# TASK-031: Validate ship dialogue and transition toward gameplay

## Status
In progress.

## Objective
Determine whether the new-game ship sequence advances into an interactive scene, using bounded native runs and a separate no-input control.

## Context and dependencies
TASK-030 selected Bomberman Land, started a new game and reached a shipboard dialogue by frame 3,300. The framework is pinned and the live translation cache is persistent. See [native boot analysis](../NATIVE_BOOT_ANALYSIS.md). Independent fidelity comparison remains [TASK-029](TASK-029.md); TASK-024 remains pending.

## Findings so far
A 3,700-frame run pressed Circle at frame 3,350. The first dialogue disappeared relative to the no-input control, the sequence continued, and another dialogue appeared by sampled frame 3,660. The run reached its frame limit; movement and an interactive state remain unverified.

## Scope
Record scripted dialogue inputs and captures, compare against a matching control, identify the first demonstrably interactive state, and trace a specific stop if observed. Use fresh private card files and avoid speculative source changes.

## Validation and acceptance
- [ ] Demonstrate a reproducible transition or document a specific blocker.
- [ ] Preserve input, logs, timeout, frames and original hashes.
- [ ] Distinguish native observations from independently verified behavior.
