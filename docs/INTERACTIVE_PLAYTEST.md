# Interactive Windows playtest

This is a local research prototype, not a finished or verified port. The tested runner and game-derived artifacts remain in ignored `extracted/interactive/`; the original disc files are not modified. The framework is pinned to `157e1781de61c1b338986a8f6350024838c048f1` with the small, reviewed [dead-zone patch](../tools/interactive/controller-deadzone.patch).

## Start the game

Double-click **Play Bomberman.cmd** in the project folder. It opens a native Windows window with no frame limit. Close the game window when finished. The first visit to previously unseen code can pause while native code is compiled; wait for it to resume. The launcher retains its Windows translation cache between runs and can seed a missing cache from the private `extracted/interactive/cache-seed/ee-live` prepared here. It never overwrites an existing cache. This improves the measured early transition, but later unvisited code may still pause; see [transition measurements](SCENE_TRANSITION_PERFORMANCE.md).

The launcher requires `extracted/interactive/runtime-patched/ps2run.exe` and `SDL2.dll`, `extracted/interactive/llvm-mingw-20260908-ucrt-x86_64/bin/clang++.exe`, the extracted ELF and `extracted/disc-view.iso`. It verifies the ELF and disc-view hashes before starting. Saves, cache, `keys.ini` and session logs are under `extracted/interactive/playtest`; each launcher log gets a unique name in `launcher-logs`. These local generated or game-derived files are ignored and are not distributed in Git.

The default requests Vulkan. On this PC it initialized the AMD Radeon RX 6600; if Vulkan is unavailable, start PowerShell in the project folder and allow the runtime to choose another backend:

```powershell
& '.\Play Bomberman.cmd' -Backend Auto
```

Use `-Backend D3D12` to request Direct3D 12. These alternatives have not yet been validated for this game. The runner enables the framework's existing VU and EE live compilation and keeps separate persistent caches; no game logic or synchronization is skipped. The private seed contains 62 tested VU programs. Newly encountered programs may still need compilation, and audio can pause while EE compilation blocks execution. The first launcher version incorrectly disabled VU live compilation; this was measured and corrected as described in [cutscene performance](SCENE_TRANSITION_PERFORMANCE.md).

## Controller and keyboard

The existing SDL2 GameController layer normalizes physical devices into logical gamepad controls, then maps those to PS2 pad state. The Xbox One S was detected by Windows and the user confirmed it works in the manual session. Physical movement in a gameplay scene and physical unplug/replug have not yet been verified. SDL2-recognized PlayStation and generic controllers are expected to work through the same interface but are untested here. Unknown devices may need a correct SDL mapping. The runtime supports two controller ports; further players and multitap behavior are unverified.

| Xbox control | Virtual PS2 control |
| --- | --- |
| A / B / X / Y | Cross / Circle / Square / Triangle |
| LB / RB | L1 / R1 |
| LT / RT | L2 / R2, including trigger pressure |
| D-pad / sticks / stick clicks | PS2 D-pad / analog sticks / L3 and R3 |
| Menu / View | Start / Select |

The game's Japanese menus used Circle to confirm in the scripted tests, so Xbox **B** is the likely confirm button in those screens. The framework reserves Select followed by Start for its quick menu and delays Select briefly; F1 also opens that menu.

Keyboard fallback uses **arrow keys** for D-pad, **W/A/S/D** for the left stick, **I/J/K/L** for the right stick, **E** for Circle, **Space or Enter** for Cross, **Escape** for Start, and **Tab** for Select. Edit `extracted/interactive/playtest/keys.ini` or use the framework's quick menu to change keyboard bindings. Keyboard control was not physically exercised in this Windows playtest.

The launcher uses a radial analog-stick dead zone of 4,096 SDL axis units by default. For example, `& '.\Play Bomberman.cmd' -Deadzone 6000` changes it on the next launch; `0` disables it. The patch falls back to the upstream zero-dead-zone behavior for invalid environment settings. Trigger threshold/pressure behavior remains the upstream implementation. The first manual test used the earlier unpatched runner; subsequent launches use the patched runner.

For device-level controller remapping, place an SDL2-format `gamecontrollerdb.txt` in `extracted/interactive/`. The launcher passes it via `SDL_GAMECONTROLLERCONFIG_FILE`; SDL's per-device GUID mappings translate physical buttons/axes into its normalized controls before the existing PS2 mapping. This file can customize device layouts; it is not a graphical rebinding interface. The default SDL mappings and the normalized-to-PS2 mapping remain framework-provided. A custom device mapping has not been tested. For diagnostics, launch with `-InputLog` and inspect the generated stderr log for pad changes; it is off by default to avoid noisy logs.

## Builds and verification

The Windows runner was cross-compiled from the pinned framework plus the dead-zone patch using the upstream checksum-pinned `scripts/fetch_win_cross.sh` dependencies (SDL2 2.32.10, wgpu-native 29.0.1.1 and llvm-mingw 20260908). The Windows live compiler is llvm-mingw 20260908, archive SHA-256 `1bcf74d06b724aeecaa6412ca85f5b26fb1da770e7cdcefa9263c9c5c3ad34b6`. Its extracted toolchain is local and separate from the original files. Build and experiment artifacts are in `/home/vaurvik/bml3-native-boot/` and `extracted/interactive/`.

The existing clean framework checkout is `/home/vaurvik/bml3-native-boot/framework`; its separate `framework-input` worktree has the committed patch applied and shares the ignored `third_party` dependencies. The translator-generated game units are in `generated/`. Reconfigure or rebuild that already-prepared worktree in WSL with:

```sh
bml3_root=$HOME/bml3-native-boot
cmake -S "$bml3_root/framework-input" -B "$bml3_root/build-windows-input" -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$bml3_root/framework-input/cmake/mingw-cross.cmake" \
  -DPS2_MINGW_ROOT="$bml3_root/framework/third_party/llvm-mingw" \
  -DCMAKE_BUILD_TYPE=Release -DPS2_GENERATED="$bml3_root/generated" \
  -DPS2_WGPU_DIR="$bml3_root/framework/third_party/wgpu-native-win" \
  -DCMAKE_PREFIX_PATH="$bml3_root/framework/third_party/sdl2"
cmake --build "$bml3_root/build-windows-input" --target ps2run ps2padtest -j 4
```

For a new environment, first check out the pinned commit, apply `tools/interactive/controller-deadzone.patch` to a separate worktree, prepare those pinned cross dependencies and the game-specific generated units as described in [native boot analysis](NATIVE_BOOT_ANALYSIS.md), then provide the Windows-hosted compiler above for runtime translation. Copy the resulting `ps2run.exe` and `SDL2.dll` into `extracted/interactive/runtime-patched/`. Generated code, cached DLLs, game files and saves are private artifacts. Do not overwrite a running executable or the user's caches.

The unpatched Windows window presented through WebGPU/Vulkan, detected the Xbox controller, and reached 500 bounded frames including successful on-demand translation. The patched Windows runner reached five headless frames with the existing scripted `--press` option; the added dead-zone unit checks passed on Windows and Linux. The SDL virtual-pad test passed 62/62 checks on Linux, including simulated button release, hot-plug, two ports, and rumble. On Windows that test reported 58/62 with four two-controller/port checks failing under the tested virtual-device configuration; this is unresolved and does not establish real multiplayer support. Windows keyboard fallback, physical disconnection, multiple physical gamepads, and directional gameplay remain unverified.

To reproduce the dead-zone checks on WSL against the patched checkout:

```sh
bash tools/interactive/test-deadzone.sh /home/vaurvik/bml3-native-boot/framework-input/host
```

Linux desktop can use the same SDL2 input design, but a windowed Linux playtest has not been validated here. ARM64 builds require an appropriate compiler, compatible wgpu backend and native dependencies; the x86-64 generated binary and cached DLLs cannot simply be reused. R36S hardware, its exact firmware, SDL2 availability, controller device mappings, graphics drivers, performance and memory have not been checked; no handheld compatibility is claimed.

## Experimental broader AOT build

For a local test, double-click [Play Bomberman AOT.cmd](../Play%20Bomberman%20AOT.cmd). The new runner compiles more observed game code ahead of time and keeps live EE and VU translation as fallback. It has passed bounded startup and ship-checkpoint comparisons, but has not been validated through the full game or a physical input session; see [AOT analysis](AOT_COMPILATION.md). The ordinary `Play Bomberman.cmd` still starts the previous runner.

The experimental launcher creates `extracted/interactive/playtest/card-aot.ps2` by copying the current `card.ps2` only on its first launch, and it uses separate `ee-live-aot` and `vu-live-aot` caches initialized from completed files in the normal caches. Subsequent saves in the two versions are separate. It does not overwrite existing experimental files. To recreate the ignored executable, see the build instructions in the AOT analysis; copying the newly built executable and SDL2 DLL to `extracted/interactive/aot-observed-197/` is a separate local step.
