# TASK-034: Reduce first-visit compilation stalls

## Status
Investigation and bounded build experiment complete; later-scene validation and a general solution remain pending.

## Objective
Identify the measured first-use costs and evaluate safe compilation before gameplay without changing timing or skipping game content.

## Evidence and result
Eight observed manual-session EE misses each blocked for 2.1?3.0 seconds and were followed by audio underruns. VU compilation was logged in the background; later-scene shader, pipeline and resource costs are not isolated. A seeded startup cache removed the tested startup misses. An experimental build seeded with the eight observed entry addresses completed a 500-frame test and reduced measured cold startup cost, but still missed three addresses. It has not been tested on the eight later entries and is not installed in the launcher. Detailed results and reproducible artifact paths are in [performance analysis](../SCENE_TRANSITION_PERFORMANCE.md).

## Validation
- [x] Inspect manual trace and compare recorded wait, compile and audio events.
- [x] Re-run the existing local seed on the bounded startup case.
- [x] Generate and compile an isolated Windows build using observed EE entries.
- [x] Measure that build with fresh and seeded caches.
- [ ] Compare cold, warm and precompiled builds on the same later scene; no long cutscene automation was undertaken.
- [ ] Validate semantics and audio at later entries before changing the normal launcher.
- [ ] Find a safe method to precompile code or VU programs not yet observed, where possible.

## Scope and limitations
Preserve originals, the current launcher, and user caches. No unsupported assumption about pipeline caches, speculative translations, platform portability or redistributability. Independent PS2 accuracy and broader scene coverage remain unverified.
