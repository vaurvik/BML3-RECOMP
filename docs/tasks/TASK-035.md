# TASK-035: Broad ahead-of-time EE compilation

## Status
Bounded investigation and experimental build complete. Full-game validation, comprehensive coverage and guarded handling of modified code remain open follow-up work.

## Objective
Move evidenced main-program compilation from gameplay to a reproducible build while retaining live fallback, without guessing arbitrary code or targeting individual scenes.

## Results
A deterministic collector qualified 197 distinct successful runtime main-program misses against the pinned executable's file-backed executable segment. The framework expanded them to 422,086 instructions and built an isolated Windows runner in 137.69 seconds. On empty EE caches, bounded startup and a restored ship checkpoint had zero misses versus 26 and 30 in corresponding cold controls. Four ship screenshots matched exactly; reported cycles matched; both AOT tests had zero audio underruns. Full timing, memory, artifact paths and source limitations are in [AOT analysis](../AOT_COMPILATION.md). The experimental launcher uses separate caches and a copied memory card.

## Validation
- [x] Check candidate provenance, ELF hash, address alignment, executable file bounds and nonzero word; deduplicate and test manifest generation.
- [x] Build from the pinned framework and measure cold/warm/AOT checkpoints, audio, memory and binary size.
- [x] Compare four saved ship frames and bounded cycle totals.
- [x] Smoke-test the isolated windowed launcher and controller detection.
- [ ] Verify physical controller interactions and gameplay under the new runner.
- [ ] Establish runtime/original byte equality and safe handling of overwritten main-program code; static dispatch is not generally content-guarded.
- [ ] Validate broader scenes and investigate other sources of stalls and VU/overlay precompilation.

## Restrictions
No game-specific skips, exhaustive blind instruction scanning, speculative asset prefetch, unauthorized game-derived redistribution, or default-runner replacement. Original media remains immutable. TASK-024 and the paused TASK-031 are preserved.

## User playtest feedback
The user reports that AOT mode is running perfectly and considers it a candidate for Alpha 1.0.0. The report is qualitative; it does not by itself verify every scene, physical control, or modified-code case.
