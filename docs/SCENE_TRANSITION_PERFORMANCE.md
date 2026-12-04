# Early scene-transition performance

Measured on 2026-12-03 with the pinned Windows runner and identical startup inputs: native Windows, AMD Radeon RX 6600, Vulkan, AMD driver `26.11.2`, Ryzen 5 4600G. The Vulkan adapter is hardware, not WSL Mesa llvmpipe. The user reported freezes around loading/black screens and confirmed controller operation.

## Controlled early-transition comparison

The same 500-frame windowed startup was run twice with the patched executable, fresh virtual cards, Vulkan, VU live compilation disabled, `PS2_EE_LIVE_BG=0`, two EE compiler jobs, input logging off, and the same instrumentation. The cold run had a new empty EE cache; the warm run copied the learned cache from the prior manual session into an isolated directory. The GPU driver shader cache was already warm for both runs. All runs reached the frame limit with exit 0.

| Measurement | Cold EE cache | Learned EE cache |
| --- | ---: | ---: |
| Frames 300–450, mean wall time | 373.63 ms/frame, ~56.04 s total | 16.81 ms/frame, ~2.52 s total |
| EE live translation pauses in run | 26, totaling 53.4 s | 0 through frame 500 |
| Reported compiler time in those pauses | 34.0 s | 0 s |
| First missing entry, frame 359 | 21.6 s pause, including 21.0 s compile | Already present in cache |
| Next cluster, frame 377 | 6.8 s initial pause plus smaller misses | No miss in the measured run |
| Nine startup shaders | 20 ms | 18 ms |
| IOP synchronization, frames 300–400 | 0.31 ms/frame | 0.29 ms/frame |
| Disc timing, frames 300–400 | 0.008 ms/frame | 0.007 ms/frame |

The log's per-operation pause totals are rounded and overlap the frame interval; do not add them to the interval a second time. The cold emulation-thread sampler attributed 25.9% of its samples to `loaded_at` while misses were being handled; this sampling includes time during the stalled interval and is not a complete CPU accounting. The warm sampler mostly observed other runtime functions. In the corresponding 100-vblank block the graphics-thread instrumentation reported about 1.58 ms/vblank in wgpu in the cold run and 1.85 ms/vblank in the warm run; these are CPU-side API timings, not isolated GPU execution times. Resource initialization and decompression were not independently timed end-to-end; they cannot be excluded as causes of other transitions.

For the measured early transition, the evidence identifies synchronous translation/compilation of missing EE code as the dominant stall. The same transition was fast with the cached translations, so it was not repeatedly slow in this comparison. The log also records shader setup and limited IOP/disc timing; none explains the 53 seconds of translation pauses. The title-bar FPS is computed from frames divided by elapsed wall time, so a blocked frame can make that number very low; it does not by itself measure pure GPU throughput. This result does **not** establish the cause of every later transition or rule out different loading, synchronization, graphics or correctness issues elsewhere.

The targeted change is to preserve and reuse the learned Windows EE cache, with a private local seed used only when a launcher cache does not already exist. The warm comparison verifies the result for this transition; unseen code can still trigger first-visit stalls. The launcher disables verbose pad logging by default, but this comparison did not measure logging as a cause. No timing, synchronization, FPS display, renderer or loading logic was bypassed.

## Sustained shipboard performance and audio

The user later clarified that the cutscene continued at roughly 5 FPS with choppy, slowed music, rather than being permanently frozen. The first Windows launcher set `PS2_VU_LIVE=0`: that disabled the framework's optional vector-unit live compiler. This was a launcher configuration choice made during the initial bounded window test, not a requirement of the EE-cache improvement. Earlier short tests ended while background VU compilers were still running, causing compiler-stop messages; a longer controlled run confirmed the VU compiler can build and load programs successfully.

The comparison below uses the same framework revision, Windows/Vulkan hardware, instrumentation, warm EE seed, fresh card and no additional inputs. Menu uses a bounded scripted path only to reach the Top Menu; ship tests restore the existing frame-3,700 checkpoint, without automatically progressing the cutscene. `PS2_TIME` measures 150 emulated frames. The ship tests also save a frame capture, so their graphics timing includes the capture configuration. No audio was disabled.

| State | Measured frame time | Relevant CPU, graphics, I/O and audio observations |
| --- | ---: | --- |
| A: Top Menu, frames 1,250–1,400, VU live off | 16.68 ms, ~60 FPS | IOP synchronization ~0.42–0.46 ms/frame; disc timing rounded to 0; GPU-thread wgpu API time in nearby 50-vblank blocks ~1.1–1.3 ms/vblank. Audio device received 24.15 s of game sound in 25.56 s, zero underruns across the whole bounded run. |
| B: early loading/transition, frames 300–450 | Cold EE cache 373.63 ms; learned EE cache 16.81 ms | 53.4 s of cold EE translation pauses versus none warm; initial cold miss 21.6 s. See table above. |
| C: ship dialogue, frames 3,720–3,870, warm EE, VU live off | 43.69 ms, ~23 FPS | Emulation-thread sampler attributed 45.8% of samples to `vu::run_fast` plus 8.8% to a VU interpreter helper. IOP sync 0.40 ms/frame and measured disc 0 in frames 3,800–3,900. GPU-thread wgpu calls ~2.4–2.5 ms/vblank in nearby blocks. Device received 3.67 s of game sound in 9.30 s; zero underruns, but 9.32 s was stretched. |
| C: same checkpoint, warm EE and warm compiled VU cache | 17.25 ms, ~58 FPS; repeat 17.44 ms, ~57 FPS | 62 compiled VU programs loaded from seven DLLs. The emulator-thread samples no longer had the VU interpreter as the leading function. IOP sync 0.38 ms/frame, measured disc 0, GPU-thread wgpu calls ~2.4–2.5 ms/vblank. Device received 3.67 s of game sound in 3.78 s; zero underruns and 1.11 s stretched. Repeat: 3.67 s in 3.77 s, zero underruns. |

The 3,720 screenshot from the VU-off and warm-VU runs was byte-identical. In a separate 10-frame run, the framework's sampled compiled-versus-interpreted VU checker reported 1,000 samples and zero mismatches. These are useful local checks, not proof of complete game accuracy. The emulation-thread sampler is statistical, GPU API timings are not GPU execution times, and subsystem values overlap and must not be added into a complete frame-time budget. The first restored-frame IOP report was diluted by the saved frame number and is not used above. Exact elapsed time in EE translated instructions, resource initialization and GPU execution was not independently isolated. The user-reported 5 FPS scene was not matched frame-for-frame by this restored dialogue checkpoint; this local comparison demonstrates the cause and correction for the measured ship state, not every cutscene or machine.

With a fresh VU cache but the same warm EE seed, the first 150-frame ship interval averaged 41.25 ms/frame while VU compilation ran in the background; later 50-vblank blocks in that same warm-up run reached roughly 16.5–16.9 ms/vblank after programs were installed. This is a cold-versus-warm VU comparison for the same checkpoint, not a measurement of every new scene. The separate first ship attempt with an incompletely warmed EE cache also encountered three EE misses, so its 58.40 ms/frame is not the clean VU-off baseline.

For this checkpoint, disabling VU live compilation was the dominant measured sustained bottleneck, while cold EE compilation caused separate long transition stalls. The launcher now re-enables the upstream VU compiler, retains a Windows VU cache, and seeds a missing cache from the tested private copy. Both EE and VU caches are reused without overwriting existing ones. New code may still compile on first encounter. This fixes the earlier launcher setting; it does not skip rendering, audio, synchronization or guest timing. Manual verification of the complete cutscene is still needed.

During the updated manual session (`playtest/launcher-logs/20261203_221134_8ee2c0de.stderr.log`), the title bar was observed near 60 FPS, but the log also showed new EE entries at frames 6,634, 7,162, 7,960 and 8,990. Recent logged translation waits were roughly 2–3 seconds and were followed by audio queue-dry messages. At one inspection, all eight observed misses were distinct addresses, with 19.2 seconds of reported waits in total; this does not establish what happens on a later replay. The user confirmed that the result is much better, with occasional pauses of roughly 0–5 seconds before scenes and recovery to around 60 FPS. The session ended with the window closed at frame 13,504: its final audio report recorded 225.05 seconds of game sound in 245.16 seconds of wall time, eight queue-dry events and approximately 18.66 seconds of silence. These whole-session figures include the translation stalls, and do not establish full-scene visual correctness. The warmed checkpoint improvement does not eliminate first-visit stalls elsewhere.

## Reproduce

The commands create new isolated caches and logs; `Warm` copies the existing `playtest/ee-live` cache without modifying it. Both launch a short visible 500-frame window; do not interact with it.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/interactive/Profile-Startup.ps1 -Mode Cold
powershell -NoProfile -ExecutionPolicy Bypass -File tools/interactive/Profile-Startup.ps1 -Mode Warm
```

The exact observed logs, settings and CPU profiles are in `extracted/interactive/profiles/cold_20261203_215903_0ea47748` and `extracted/interactive/profiles/warm_20261203_220013_b0b6b0c4`. `PS2_TIME=300,150` measures the bounded frame interval; `PS2_IOP_LOAD=1` adds IOP and disc counters; `PS2_GPU_WGPU_TIME=100` reports rendering-thread API timings; the Windows sampler covers frames 300–450. These diagnostics add overhead and the timing is not a general benchmark.

The scene profiles are under `extracted/interactive/scene-profiles/`: `menu_vu-off_20261203_220931_74991f97`, `ship_vu-off_20261203_220842_81f7d574`, `ship_vu-on_20261203_220901_c6ee3442`, and repeat `ship_vu-on_20261203_221032_a58ec84b`. The VU warm-up is `ship_vu-on_20261203_220812_c3c61f0e`; the sampled correctness check is `ship_vu-on_20261203_221119_6b8ee2cd`. Each contains configuration and logs. Reproduce with `tools/interactive/Profile-Scene.ps1`, passing `-Scene Menu` or `-Scene Ship`; `-VuLive -VuSeed <warm-vu-cache> -EeSeed <warm-ee-cache>` selects the measured warm compiled path. The ship test requires the ignored `extracted/interactive/checkpoints/ship-dialogue-3700.state`; its SHA-256 is `62a9484dcdf27b59abc2792103a8d459bcf8bc2492c7ac87dfa5980da9d21ec`. The profile script's `-VuCheck -EndFrame 3710` invokes the sampled VU checker and is for correctness diagnostics, not performance comparison.
