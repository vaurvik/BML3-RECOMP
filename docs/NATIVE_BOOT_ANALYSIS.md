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

## Startup, input, and independent emulator follow-up

An additional 1,800-frame no-input run (`runs/frames-1800-livecapture`) reached its frame limit with the same save-data prompt visible from sampled frames 420 through 1,800. A fresh blank private virtual card was used. The game asks whether to create save data; this is a user-interaction gate, not evidence of a CPU or renderer stall.

The framework's existing `--press` option drives port 1 through its runtime pad latch. In a separate fresh-card run (`frames-1200-livecapture`), Circle at frame 480 changed the initial Yes/No prompt to a message saying the PS2 memory card was unformatted and asking whether to format it; the default selection was No. A further fresh-card run selected No at frame 560, then selected Yes on the subsequent 'start the game as is?' prompt using Up at frame 675 and Circle at 710. The game progressed to the Bomberman Land 3 title screen by sampled frame 1,020; `frames-2000-livecapture` reached the 2,000-frame limit with the title displayed. The image includes `PRESS START BUTTON`; the title screen is not itself a confirmed main menu. These experiments show a response to scripted Circle and Up input; they do not verify physical controllers or all control paths.

Reproduction (fresh per-run cards and existing live cache; select a new frame count or experiment root if a directory already exists):

```sh
bash tools/validation/native_boot.sh run 1200 180 livecapture --press 480:circle:15 --trace-io
bash tools/validation/native_boot.sh run 2000 210 livecapture --press 480:circle:15 --press 560:circle:15 --press 675:up:12 --press 710:circle:15 --trace-io
bash tools/validation/native_boot.sh run 2400 240 livecapture --press 480:circle:15 --press 560:circle:15 --press 675:up:12 --press 710:circle:15 --press 1050:start:15 --trace-io
bash tools/validation/native_boot.sh run 1600 180 livecapture --press 480:circle:15 --press 560:circle:15 --press 675:up:12 --press 710:circle:15 --press 1050:start:15 --press 1300:down:15
```

`livecapture` reuses `runs/frames-600-live/ee-live`; create that cache first with the `live` command above. `config.txt`, `run.log`, screenshots and the isolated virtual card are under each run directory. The runner emitted IOP loads for `SIO2MAN.IRX`, `PADMAN.IRX`, `MCMAN.IRX` and related modules. Source inspection shows `apply_presses()` sets the pad buttons before the frame's pad latch; the PS2SDK [libpad header](https://github.com/ps2dev/ps2sdk/blob/master/ee/rpc/pad/include/libpad.h) documents the general pad initialization, port and read APIs. This corroborates the kind of service involved, not the exact game's library implementation. Disc module paths and later title assets are observed; exact read-by-read fidelity is unproven.

In the `frames-2400-livecapture` run, adding Start at frame 1,050 progressed from the title to the screen labeled トップメニュー (Top Menu), visible at sampled frame 1,200 and thereafter. The runtime reached the 2,400-frame limit with exit 0 and 11,797,463,073 EE cycles. At frame 1,140 live translation handled a further miss at `0x00220A60`. In the separate `frames-1600-livecapture` run, holding Down for 15 frames at frame 1,300 moved the selection from the first entry to the third, Battle Game, changing the preview and description; the no-Down control retained the first selection. The run reached its 1,600-frame limit. This demonstrates response to scripted input, not the number of physical key presses or complete input compatibility. No menu entry was launched in these tests.

At `0x00220F40`, original ELF file offset `0x121240` contains bytes `f0 ff bd 27 00 00 bf ff d4 52 05 0c 7f 00 04 24`, inside a file-backed executable LOAD segment. In the cold live run the framework reported the miss at frame 359, selected the program segment, copied an image from guest memory, seeded the missed PC and candidate pointers, generated and compiled C++, loaded the shared library and resumed. Its log records 584 candidate pointers, 75,190 generated instructions and 88 files, with roughly 30.5 seconds waiting in this environment. The source's segment classification and this execution are evidence for how the framework handled the miss, not proof that all dynamically generated code has correct semantics. With live translation disabled the runtime stopped; it did not establish a reference-PS2 divergence.

An independent emulator was tested without a PS2 BIOS: official [Play! 0.70](https://purei.org/downloads.php), reported commit `0bd77c19`, Linux AppImage SHA-256 `81568990056a2efb4bbdb267daa18278dd9494b79b8925da373d19a7bcf589ad`. [Play! documents](https://github.com/jpd002/Play-) its built-in high-level BIOS; it is an independent implementation, not a hardware-accuracy oracle. The same hashed ISO was loaded in an isolated Xvfb session with OpenGL; Play! displayed a Hudson animation, final logo and the same initial save-data question also seen in native captures. Session screenshots are wall-clock samples, not synchronized game frames; no pixel, timing, syscall or behavioral equivalence has been established. PCSX2 and a user-dumped PS2 BIOS are unavailable, so that comparison remains pending. No unauthorized BIOS was downloaded or used.

Play! artifacts and per-session configuration are under `/home/vaurvik/bml3-native-boot/reference-play`. After extracting the official AppImage and installing Xvfb and ImageMagick, the bounded capture used:

```sh
xvfb-run -a python3 tools/validation/play_reference.py \
  ~/bml3-native-boot/reference-play/squashfs-root/AppRun extracted/disc-view.iso \
  ~/bml3-native-boot/reference-play/session-1
```

The script requests screenshots at 10, 25 and 40 seconds, terminates the emulator after capture, uses isolated config/data directories, and records the disc hash. A second run uses `--seconds 60 100 140`; at 140 seconds it shows the initial save-data question. These unsynchronized captures cannot identify the earliest fidelity divergence. The earliest confirmed native-only stop remains the default build's missing-code stop; enabling live translation bypasses it.

## Entering Bomberman Land (TASK-030)

The framework remained at `157e1781de61c1b338986a8f6350024838c048f1`. All experiments used separate fresh virtual cards, the existing persistent live-translation cache, the same ISO, llvmpipe Vulkan and the previous startup sequence. They were bounded by wall-clock time and captured frames every 60 frames. The no-input control means **no further input after entering the Top Menu**, not no startup input at all.

| Private run directory | Post-startup input | Observed outcome |
| --- | --- | --- |
| `frames-2600-livecapture` | None after Top Menu | Exit 0, frame limit. The first Top Menu option remained selected. Frame 1,260 was pixel-identical to the previous frame-1,260 baseline. |
| `frames-3000-livecapture` | Circle at 1,350 | Exit 0, frame limit. Frame 1,320 was pixel-identical to the control; at frame 1,380 the menu was transitioning; by frame 1,440 the Bomberman Land submenu offered start from the beginning and continue. |
| `frames-3200-livecapture` | Circle at 1,350 and 1,650 | The second press chose start from the beginning. A loading image led to a new ocean-and-ship scene; the 360-second limit ended the process with status 124 before the requested frame limit. Many previously untranslated EE entries were compiled and loaded while the game waited. This is a timed-out run, not a completed 3,200-frame test. |
| `frames-3400-livecapture` | Same two Circle presses | With the cache warmed by the prior run, exit 0 and frame limit reached at 3,400 frames and 16,712,663,098 EE cycles. The ship cinematic progressed to characters on deck and a Japanese dialogue visible by sampled frame 3,300. |
| `frames-3700-livecapture` | Same two Circle presses, plus Circle at 3,350 | Exit 0, frame limit at 3,700. The first shipboard dialogue was dismissed, the scene continued, and another dialogue appeared by sampled frame 3,660. The 3,400-frame run provides the no-input dialogue control. |

Commands, from the project root in Ubuntu; each requires a new run directory and the previously created live cache:

```sh
bash tools/validation/native_boot.sh run 2600 240 livecapture --press 480:circle:15 --press 560:circle:15 --press 675:up:12 --press 710:circle:15 --press 1050:start:15 --trace-io
bash tools/validation/native_boot.sh run 3000 300 livecapture --press 480:circle:15 --press 560:circle:15 --press 675:up:12 --press 710:circle:15 --press 1050:start:15 --press 1350:circle:12 --trace-io
bash tools/validation/native_boot.sh run 3200 360 livecapture --press 480:circle:15 --press 560:circle:15 --press 675:up:12 --press 710:circle:15 --press 1050:start:15 --press 1350:circle:12 --press 1650:circle:12 --trace-io
bash tools/validation/native_boot.sh run 3400 360 livecapture --press 480:circle:15 --press 560:circle:15 --press 675:up:12 --press 710:circle:15 --press 1050:start:15 --press 1350:circle:12 --press 1650:circle:12 --trace-io
bash tools/validation/native_boot.sh run 3700 300 livecapture --press 480:circle:15 --press 560:circle:15 --press 675:up:12 --press 710:circle:15 --press 1050:start:15 --press 1350:circle:12 --press 1650:circle:12 --press 3350:circle:12 --trace-io
```

The extra scene and its ship, water, sky and characters are visually observed assets; the available trace does not identify their individual source files or establish when each was read. The trace logged disc archive searches during startup, but those same paths were also present in the menu control. Circle visibly triggered both menu transitions and dismissed the first shipboard dialogue relative to the no-input control. This confirms scripted input into the scene, not physical-controller operation or gameplay movement. The observed scene is cinematic/dialogue, not yet a proven interactive game state.

As a bounded regression check, PPM SHA-256 comparisons matched before each changed input (frame 1,320 for the Top Menu selection, frame 3,300 for the dialogue), and differed afterward (frames 1,440 and 3,360 respectively). The actual hash pairs are saved in `runs/frames-3700-livecapture/checkpoint-comparison.txt`; the semantic interpretation also depends on visual inspection, not hashes alone. No source fix was made.

The completed 3,400-frame run reported active EE syscalls, IOP and SIF RPC calls, DMA starts on channels 1, 3, 4, 8 and 9, VIF1 commands and 5,579,408 VU1 program starts, GIF path 1 and 2 packets, 8,063,934 GS primitives and 18,910 GPU submissions. These are runtime counters, not independent correctness measurements; VIF0 and VU0 execution remain unconfirmed. The card reported one page read and no writes. A newly encountered untranslated PC was `0x001925C0` at frame 3,187; on-demand translation resumed. The earlier 3,200-frame attempt recorded many further misses and successful switches before its timeout. No fatal stop was identified in the completed run; slow, repeated compilation is an observed runtime limitation, not a confirmed game defect.

An exploratory Play! run (`reference-play/mode-input-1`) also reached the title screen after a combination of timed and manual X11 key events. Its `config.txt`, `run.log`, `manual-input.log` and captures preserve that attempt. The short timed key events initially targeted the parent window, while later held keys targeted the child window; no comparable Bomberman Land submenu or ship checkpoint was captured before the 350-second session ended. The key-driving prototype was not retained as a validated project script, and this mixed manual experiment is not an automated reproduction. The independently observed title is a qualitative checkpoint only: no mode, visual-fidelity or timing match is established.

## Paused dialogue investigation

Subsequent TASK-031 tests advanced additional shipboard dialogue and captured before/during/after images under `/home/vaurvik/bml3-native-boot/runs/`. Restored state at frame 3,700 matched five no-input full-run captures (3,750, 3,760, 3,780, 3,820, 3,960); another state at 4,850 matched captures at 4,860, 4,920 and 4,980. A completed `frames-11200-livecapture` run reached later dialogue, with no demonstrated gameplay movement. A subsequent `frames-12300-livecapture` run was interrupted and has no recorded completion; do not infer its outcome. The `frames-6500-livecapture` run reached its frame limit but failed to save the requested checkpoint due to a mistyped path; `frames-6501-livecapture` corrected the path and its sampled frames matched. Inputs, screenshots and logs remain private and persistent. At the user's direction, automated dialogue advancement is paused in favor of manual interactive playtesting.
