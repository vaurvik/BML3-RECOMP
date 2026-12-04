# Broad ahead-of-time EE compilation

## Result and boundary

A broader ahead-of-time (AOT) build of the pinned `ps2-native-recomp` revision `157e1781de61c1b338986a8f6350024838c048f1` is technically feasible. A local Windows experiment seeded with 197 successfully observed main-program misses completed both a bounded startup and a saved ship checkpoint without EE misses from an empty EE cache. It is available for **experimental** manual play via `Play Bomberman AOT.cmd`. The normal launcher remains available. This does not establish complete coverage, fidelity, or zero stutters. The independent PS2 comparison remains pending.

## Architecture and evidence

At build time, `recomp/analysis.cpp` seeds discovery from the ELF entry, function symbols and explicit `--entries`. It walks direct branches and calls and iterates address constants, computed-branch patterns, stack-frame starts and candidate pointers, using a tentative decoder/control-flow check for weak candidates. A register-indirect call or jump does not by itself reveal its destination. Unsupported/invalid decoding stops a path; delay-slot limitations also exist. These are framework capabilities and limits, not a claim that a particular game miss was caused by each one. The baseline run reported 84,228 instructions, 1,212 functions, 8,282 entries and 31 generated units. The 197-seed run reported 422,086 instructions, 4,935 functions, 63,919 entries and 108 units, with zero rejected seeds. These counts describe its analysis, not verified function or instruction coverage.

The live fallback observes an actual missed PC, classifies the guest-memory region, snapshots memory, discovers and translates code, compiles a native library and adds it to a persistent cache. The 197 entry addresses in `tools/interactive/observed-main-ee-entries.txt` came from existing local Windows logs where a miss was classified as the main program and followed by a successful switch-in. `collect-ee-misses.py` independently checks the exact ELF hash, alignment, nonzero bytes and unique file-backed executable segment; it records source log hashes and ELF file offsets/first words in an ignored local manifest. It does **not** establish that runtime bytes matched the original file. Addresses alone are observations, not proof that the complete expansion is correct. A repeated collection produced an identical entry list. It does not scan every ELF address or turn opaque cache DLLs into executable inputs.

A generated static table is consulted as code by `runtime/src/dispatch.cpp`; unlike dynamically captured modules, a static main-program entry does not provide the same general runtime content guard. Code overwritten at an observed address or a bad seed could therefore behave differently. This is why this build stays optional despite its successful short checks. Runtime overlays, dynamically loaded programs, modified code and indirect targets not yet observed may require different captures or fallback translation. The framework supports `--overlays` and `--programs` for correctly captured and identified images, and `vurecomp` for recorded VU program images with key validation; it does not establish that every needed image can be discovered from the ELF. Its EE background watcher handles settled code windows, but may still block if execution reaches them before compilation finishes; it cannot be assumed to predict all main-program misses.

## Controlled results

Windows, AMD Radeon RX 6600 Vulkan driver 26.11.2. Same 500 startup frames, same scripted configuration, separate caches, VU live disabled for startup controls. Ship tests restore the same existing frame-3,700 state, use no input, enable the same seeded VU cache and stop at frame 3,920. `PS2_TIME` captures the indicated 150-frame interval; wait totals are rounded log values across the **whole** run, including startup or state restoration outside that interval. Sampled working set is the runner process at one-second intervals, excluding compiler subprocesses and GPU memory; it is not peak system memory.

| Checkpoint and runner | EE cache | Misses / sum / longest | Interval mean | Audio queue dry | Sampled runner working set |
| --- | --- | --- | --- | --- | --- |
| Startup, original | Empty | 26 / 51.8 s / 20.6 s | 361.34 ms | 6, ~51.30 s silence | 1,961,623,552 B |
| Startup, original | Existing startup seed | 0 / 0 / 0 | 16.81 ms | 0 | 1,746,456,576 B |
| Startup, 197-seed AOT | Empty | 0 / 0 / 0 | 16.81 ms | 0 | 1,595,219,968 B |
| Ship, original | Empty | 30 / 86.1 s / 23.4 s | 84.37 ms | 4, ~9.54 s silence | 884,555,776 B |
| Ship, original | Warmed by same ship control | 0 / 0 / 0 | 17.23 ms | 0 | 888,094,720 B |
| Ship, 197-seed AOT | Empty | 0 / 0 / 0 | 17.24 ms | 0 | 873,353,216 B |

The original cold ship's first stalls occur during state restoration before the device audio interval, so reported silence is not the full stall sum. Both ship builds reached 19,268,567,098 reported EE cycles at frame 3,920 and their four frame captures at 3,720, 3,780, 3,840 and 3,900 were byte-identical. Both startup builds reached 2,458,583,073 cycles at frame 500. These checks do not verify all gameplay, future scenes, physical controller response, audio waveform synchronization or independent visual accuracy. On the experimental launch the existing Xbox controller was detected, but no physical button action was tested in this build. The separate AOT launcher reached five bounded windowed frames with the cache and card copies.

The AOT generator took 0.77 s; the clean four-job Windows build took 137.69 s. The resulting runner is 36,784,640 B versus 24,472,576 B for the existing runner. This is a full-build cost, not an incremental-build comparison. New-process shader initialization logged 2.981 s on the first AOT run and 19 ms on a later run; the GPU driver cache was not controlled, so its cause and later-scene impact are unknown. On measured startup frames 300?400, the cold original's disk timing was about 0.008 ms/frame and AOT did not need runtime translation there; this does not measure all loading, decompression, graphics resource initialization or any wardrobe-specific behavior. No evidence yet justifies permanently loading assets into RAM or changing streaming.

## Reproduction and artifacts

Private evidence is under `extracted/interactive/` and `/home/vaurvik/bml3-native-boot/aot-observed-197/`; generated code, native caches, captures, card and game inputs stay out of Git. Startup logs: `profiles/cold_20261203_225252_d3c3a408`, `profiles/seed_20261203_225401_d117f323`, `profiles/cold_20261203_225223_dd6a5935`. Ship logs: `scene-profiles/ship_vu-on_20261203_225612_fc4db3c3`, `ship_vu-on_20261203_225553_e8388a07`, and `ship_vu-on_20261203_225537_d86f9466`. Each has config, stderr, outcome and sampled memory; ship runs include captures. The local manifest and source log hashes are `aot-manifest-20261203/manifest.json`. `summarize-ee-profile.py` summarizes bounded logs.

From a prepared WSL environment, build the recorded snapshot using:

```sh
bash tools/interactive/build-observed-ee.sh \
  /mnt/c/Workspace/Projects/bomberman-land-3-recomp/extracted/filesystem/SLPM_626.43 \
  /home/vaurvik/bml3-native-boot/aot-new-build
```

The script requires the pinned worktree, existing host translator and pinned cross dependencies described in [interactive playtest](INTERACTIVE_PLAYTEST.md); it refuses an existing output directory and does not install the result. An optional third argument chooses a newly generated entries file. To regenerate a private manifest, run `python tools/interactive/collect-ee-misses.py --elf <ELF> --out <new-directory> <trusted-stderr-log> ...`; review the log hashes, address provenance, runtime/original-byte caveat and generated build before using it. Only use trusted local logs and native cache binaries. Copies of the original BIN/CUE remain unchanged.

The framework is MIT licensed; generated game-derived native code, VU recordings, caches and game data have separate rights considerations and are not included here. A future distribution should provide reproducible build tools and a manifest for locally supplied game files unless distribution rights are established. Windows DLL caches are not Linux or ARM64 artifacts; Linux needs its own build and validation. R36S needs separate ARM64 toolchain, memory, graphics and performance measurements. The 36.8 MB x86-64 runner and observed desktop working sets cannot be assumed suitable for it.

## Next steps

1. Manually test the experimental runner on representative content, comparing behavior and logging any new misses; do not assume controller or full-game correctness from detection alone.
2. Add a framework-supported runtime byte guard or another validated approach for main-program entries when memory may be modified, then compare compiled code against an independent interpreter/reference at targeted entries.
3. Feed only reviewed main-program observations back into the reproducible manifest. Separately capture/hash any demonstrated overlays and VU images and investigate AOT generation with correct fallback; avoid indiscriminate binary scanning.
4. Profile any remaining first-use pauses with operation-level asset, shader/pipeline and resource timings before changing streaming or prefetch. Measure runtime and build memory on each target.
