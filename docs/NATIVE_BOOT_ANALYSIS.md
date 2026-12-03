# Native boot investigation

2026-12-03. This is a bounded compatibility experiment, not a claim of a correct or playable port. The proprietary ELF, generated C++, images, saves and detailed logs remain private and outside Git.

## Reproduction and environment

Framework: `exoteric33/ps2-native-recomp` at detached commit `157e1781de61c1b338986a8f6350024838c048f1`. Ubuntu 24.04 WSL2 used Clang 18.1.3, CMake 3.28.3 and Ninja 1.11.1. The upstream fetch script pins wgpu-native v29.0.1.1 and verifies its downloaded archive SHA-256 `95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a`; the installed static library hashes to `011dc082d31c060202e519548fdc2163974b3d2042e64be95f5d143ce03dfbd4`. See the saved environment and fetch logs for platform-specific details. The runtime reported **Vulkan, Mesa llvmpipe**, LLVM 20.1.2, Mesa 25.2.8: software rendering, not a hardware GPU.

Input ELF SHA-256 `7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d`; extracted disc view SHA-256 `a0c61c34236486bc694a6a1e37e2bc75b67c1a13f96b25ae30691c4322b9dc22`. The originals' hashes were checked separately against the established baseline. The translator reported 84,228 instructions, 1,212 candidate functions and 8,282 entries; generated 31 C++ units; the runtime compiled and linked. These counts do not establish complete coverage.

Experiment root: `/home/vaurvik/bml3-native-boot`, with `logs/`, `build/`, `generated/` and separate `runs/frames-<count>-<tag>/` directories. A clean repeat build, complete build transcripts and a second successful five-frame test are in `/home/vaurvik/bml3-native-boot-repro`. The first build's compiler transcript was overwritten by an incremental retry; its configuration, translation and run logs remain. Paths are in persistent WSL home, not `/tmp`; back up WSL separately if needed.

With the user's already-extracted game files in the project, and the required compiler/build tools and `unzip` installed, reproduce from Ubuntu:

```sh
git clone https://github.com/exoteric33/ps2-native-recomp.git ~/bml3-native-boot/framework
git -C ~/bml3-native-boot/framework checkout --detach 157e1781de61c1b338986a8f6350024838c048f1
cd /mnt/c/Workspace/Projects/bomberman-land-3-recomp
bash tools/validation/native_boot.sh build
bash tools/validation/native_boot.sh run 5 60
bash tools/validation/native_boot.sh run 120 90 capture
bash tools/validation/native_boot.sh run 600 100
bash tools/validation/native_boot.sh run 600 120 live
```

Set `BML3_EXPERIMENT_ROOT` and `BML3_PROJECT_ROOT` for different paths. Use a fresh root or tag: the script refuses to overwrite run directories or an existing runtime. Each run uses a private card, a wall-clock timeout and selected syscall tracing; compilation uses four jobs and live translation two. There was no memory limit. The first attempted five-frame run used a file-size limit and died with SIGXFSZ during initialization; the successful runs removed that inappropriate limit. Its log is retained as `frames-5`, distinct from `frames-5-baseline`.

## Observed bounded runs

| Run and saved directory | Outcome | Evidence |
| --- | --- | --- |
| 5, `frames-5-baseline` | Exit 0, frame limit | 25,559,063 EE cycles; Vulkan llvmpipe initialized and nine shaders compiled; 0 GPU submissions and 0 GS primitives. The five-frame observation was reproduced. |
| 120, `frames-120-baseline` | Exit 0, frame limit | 590,807,073 cycles, 16,376 GPU submissions, 78,616 GS primitives; 101 new pictures in 120 refreshes. |
| 120, `frames-120-capture` | Exit 0, frame limit | Captures at frames 20 and 40 were black; frame 60 contained visible graphics and frame 119 showed a Hudson logo. This identifies the earliest **sampled** non-black image, not the exact first visible frame or its correctness. |
| Requested 600, `frames-600-baseline` | Process exit 0, **stopped at 359**, not the frame limit | Runtime reported `no translated code at 0x00220F40 (ra 0x0014A0C8)` and `halted: missing code`; 1,765,800,649 cycles and 263,640 primitives. Process status alone is insufficient to classify a run. |
| 600, `frames-600-live` | Exit 0, frame limit | Enabling the framework's existing on-demand EE translator handled the missed address and subsequent misses; 2,950,103,073 cycles, 505,321 GS primitives and 16,857 GPU submissions. This was configuration, not a runtime source fix. |
| 600, `frames-600-livecapture` | Exit 0, frame limit | Reused the prior run's live translation cache and saved later captures; this is not an independent cold-cache compilation test. |

The upstream headless default leaves on-demand EE translation disabled; the `live` tag explicitly sets `PS2_EE_LIVE`, `PS2_EE_LIVE_BG=0`, `PS2_EE_LIVE_JOBS=2` and verbose logging. The missing address was classified by the runtime as original code not reached by the build. The script records configuration, captures logs and exit status, and checks the runtime's stop reason. Existing earlier runs predate the added outcome classifier; inspect their logs directly.

## Subsystem evidence and limits

- EE executed varied startup and later code, made CreateSema, WaitSema, thread creation and start calls, and advanced to the stated frame limits with live translation. This does not prove normal scheduling or instruction correctness. The syscall trace is filtered, not exhaustive.
- IOP module and RPC activity was logged, including disc-based module paths such as `cdrom0:\\MODULES\\IOPRP255.IMG;1`. This supports attempted disc/module loading and service activity; it does not by itself establish correct RPC responses, asset contents or timing.
- In the 600-frame live run DMA starts were ch1=582, ch3=55,930, ch4=483, ch9=63,837; ch0=0. VIF1 reported 3,102 VU1 programs; no VIF0 activity was reported. VU0 execution is not established by these counters.
- GIF path 2 reported 599,130 packed, 370,973 reglist and 171,743 image tags. The GS logged register writes and 505,321 primitives; GPU submissions and captures show a path through the software Vulkan backend. The counters are framework reports, not independent hardware measurements.
- A capture was inspected visually, but a windowed or hardware-GPU run has not been validated. More runtime activity alone is not evidence of fidelity or playable game state.

## Blocker and next comparison

The first **observed runtime stop** in the longer default run was the missing translated code at frame 359. Existing on-demand translation bypassed that stop in the bounded test. Five frames were simply too early to observe graphics; zero primitives there does not identify a renderer defect. No first divergence from real PS2 behavior has been established: a reference PCSX2 run and a suitable BIOS were not found in the locations checked, and neither visual output nor timing has been independently compared. Missing reference evidence is a validation blocker, not proof of a game defect.

Next, use an independently configured reference with the same disc and saved checkpoints to compare startup events and images around frames 40–120 and the region around frame 359, accounting for boot and frame timing differences. Investigate the earliest reproducible mismatch before making a source change. Preserve [TASK-024](tasks/TASK-024.md).
