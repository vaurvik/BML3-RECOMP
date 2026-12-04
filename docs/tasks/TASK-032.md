# TASK-032: Enable interactive Windows playtesting

## Status
Complete for the local Windows prototype; device and platform limitations remain.

## Objective and scope
Reuse the pinned framework's window, normalized controller input and keyboard fallback to enable a local manual test, without modifying original game files.

## Findings and validation
The Windows SDL2 runner opened a Vulkan window on the Radeon RX 6600. The Xbox controller was detected and the user confirmed that it works. A 500-frame bounded window run passed the original missing-code point using native live translation. The unbounded launcher retains a private cache and card. An isolated patch provides a configurable radial stick dead zone; Windows and Linux boundary checks passed. Linux SDL virtual pad tests passed 62/62; Windows virtual testing had four unresolved two-port failures. Physical unplug, keyboard, PlayStation/generic controllers, additional local players, gameplay movement and Linux/R36S windows remain unverified. See [playtest instructions](../INTERACTIVE_PLAYTEST.md).

## Acceptance criteria
- [x] Provide an unbounded windowed local launcher, persistent logs and cache.
- [x] Document mapping, configuration, validation and untested hardware.
- [x] Preserve original and extracted proprietary files outside Git.

## Follow-up
See [TASK-033](TASK-033.md) for transition stalls and [TASK-031](TASK-031.md) for gameplay input once manual testing reaches that point.
