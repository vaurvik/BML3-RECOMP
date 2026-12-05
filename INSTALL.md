# Install and play the Windows Alpha 1.0.0 AOT candidate

Bomberman Land 3 Recomp is an experimental project that translates the Japanese PlayStation 2 game into a native Windows program. The AOT (ahead-of-time) version translates more of the game during the build to reduce pauses during play. This is an **alpha candidate**, not a finished release; some scenes or hardware may still have problems.

**The repository does not include the original game, its assets, or a prebuilt game executable.** You must provide your own disc image and build the program. Do not share the disc image, extracted game files, generated game code, or caches. Installation reads your original image and creates separate working files; it does not change the BIN or CUE.

## What you need

- A 64-bit Windows PC with a Vulkan-capable graphics driver, several gigabytes of free disk space for downloads, build files and game data, and an internet connection for setup.
- A legally obtained copy of **Bomberman Land 3 (Japan)** and a way to make a raw MODE2/2352 BIN/CUE image from your own disc. A drive capable of reading the disc and disc-imaging software that supports raw BIN/CUE are needed. This project does not provide a disc dumper or game download.
- [Git for Windows](https://git-scm.com/install/win) and [Python for Windows](https://www.python.org/downloads/windows/). After installing them, open a new PowerShell window and check `git --version` and `python --version`. Windows `tar.exe` is also used below.
- WSL 2 with Ubuntu 24.04. This builds the Windows program; the finished game runs as a Windows application. If you do not have WSL, open PowerShell **as administrator** and run:

  ```powershell
  wsl.exe --install -d Ubuntu-24.04
  ```

  Restart Windows if asked, open Ubuntu, and create its Linux username and password. See [Microsoft's WSL instructions](https://learn.microsoft.com/en-us/windows/wsl/install) if needed. The tested build uses Ubuntu 24.04 on an x86-64 PC.

An Xbox controller, an SDL2-recognized PlayStation or generic controller, or a keyboard can be used. An Xbox One S controller has been tested; PlayStation and generic controllers are expected to work but have not been tested here. No PS2 BIOS is required by this native prototype.

## 1. Download the project

Open **Windows PowerShell** (not the Ubuntu terminal) and run:

```powershell
cd $HOME
git clone --branch dev https://github.com/vaurvik/BML3-RECOMP.git BML3-RECOMP
cd "$HOME\BML3-RECOMP"
```

If you already cloned it, open PowerShell in your existing project folder instead and check that you are on `dev` with `git status -sb`. The remaining PowerShell commands assume that folder is the current folder. If `BML3-RECOMP` already exists, do not overwrite it; use the existing checkout or choose a different destination.

## 2. Put your own game image in place

Use your own disc and suitable imaging software to create a **raw MODE2/2352 BIN/CUE** image. Follow the software's instructions for reading your disc; do not download an image from the internet. Place the two files together under the project folder, with these exact names:

```text
BML3-RECOMP\
  original\
    Bomberman Land 3 (Japan)\
      Bomberman Land 3 (Japan).bin
      Bomberman Land 3 (Japan).cue
```

The CUE should refer to `Bomberman Land 3 (Japan).bin`. Preserve both originals. The current launcher accepts only the tested game data: the BIN must have SHA-256 `8FFB468C087C61FD5E8FDDD63FE68C26F84BE6F52F6D8FCEDA70531FADF6ACB7`. Other editions or dumps have not been validated and may not work. A differently formatted CUE does not necessarily imply different game data.

From PowerShell in the project folder, check that both files exist and verify the BIN:

```powershell
$bin = 'original\Bomberman Land 3 (Japan)\Bomberman Land 3 (Japan).bin'
$cue = 'original\Bomberman Land 3 (Japan)\Bomberman Land 3 (Japan).cue'
if (!(Test-Path -LiteralPath $bin) -or !(Test-Path -LiteralPath $cue)) { throw 'Place both BIN and CUE files in the directory shown above.' }
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $bin).Hash -ne '8FFB468C087C61FD5E8FDDD63FE68C26F84BE6F52F6D8FCEDA70531FADF6ACB7') { throw 'BIN hash differs from the tested image; stop here.' }
Write-Host 'Game image matches the tested BIN.'
```

## 3. Create the working ISO and executable copy

In the same PowerShell window, run the following. It creates an ISO view and extracts only `SLPM_626.43` into the ignored `extracted` folder. The converter refuses to overwrite an existing ISO; on a retry, first inspect any existing output and use the troubleshooting section below.

```powershell
New-Item -ItemType Directory -Force extracted, extracted\filesystem | Out-Null
python tools\disc\raw_mode2_to_iso.py $bin extracted\disc-view.iso
if ($LASTEXITCODE -ne 0) { throw 'ISO conversion failed. Stop; the output may be incomplete.' }
if ((Get-FileHash -Algorithm SHA256 extracted\disc-view.iso).Hash -ne 'A0C61C34236486BC694A6A1E37E2BC75B67C1A13F96B25AE30691C4322B9DC22') { throw 'ISO hash does not match; stop here.' }
if (Test-Path -LiteralPath extracted\filesystem\SLPM_626.43) { throw 'SLPM_626.43 already exists; verify it before continuing.' }
tar -xf extracted\disc-view.iso -C extracted\filesystem SLPM_626.43
if ($LASTEXITCODE -ne 0) { throw 'Executable extraction failed.' }
if ((Get-FileHash -Algorithm SHA256 extracted\filesystem\SLPM_626.43).Hash -ne '7D74A69C5DD7841D39F1B92DA137031C6C2131208157DA25524C5091FF499C2D') { throw 'Extracted executable hash does not match; stop here.' }
Write-Host 'Game files are ready for the build.'
```

## 4. Install the Windows runtime compiler

The game may encounter code that was not translated during the build. Its existing live-translation fallback needs the Windows-hosted compiler below, even though Ubuntu builds the main executable. From PowerShell in the project folder:

```powershell
New-Item -ItemType Directory -Force extracted\interactive | Out-Null
$zip = 'extracted\interactive\llvm-mingw-win.zip'
$uri = 'https://github.com/mstorsjo/llvm-mingw/releases/download/20260908/llvm-mingw-20260908-ucrt-x86_64.zip'
Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $zip
if ((Get-FileHash -Algorithm SHA256 $zip).Hash -ne '1BCF74D06B724AEECAA6412CA85F5B26FB1DA770E7CDCEFA9263C9C5C3AD34B6') { throw 'Compiler download hash does not match; do not extract it.' }
Expand-Archive -LiteralPath $zip -DestinationPath extracted\interactive
if (!(Test-Path -LiteralPath 'extracted\interactive\llvm-mingw-20260908-ucrt-x86_64\bin\clang++.exe')) { throw 'Windows compiler was not found after extraction.' }
```

The archive is about 191 MB. `Expand-Archive` expects the compiler directory not to exist already; if it exists, check it instead of overwriting it.

## 5. Build the AOT Windows executable in Ubuntu

From **PowerShell in the project folder**, start Ubuntu in that same folder:

```powershell
wsl.exe -d Ubuntu-24.04 --cd $PWD.Path
```

The prompt changes to Ubuntu. The following commands are **Ubuntu shell commands**, not PowerShell commands. Keep the Ubuntu window open through the build. Install the build tools (Ubuntu will ask for the Linux user's password):

```bash
sudo apt update
sudo apt install -y git clang build-essential cmake ninja-build curl unzip xz-utils
```

Prepare the pinned framework and Windows cross-build dependencies. The framework's dependency script downloads SDL2, wgpu-native, and the Linux-hosted Windows cross-compiler and checks their pinned hashes. The commands below expect a fresh `~/bml3-native-boot` directory; if you already have one, do not overwrite it. The build can take several minutes and needs significant disk space.

```bash
repo="$PWD"
root="$HOME/bml3-native-boot"
if [ -e "$root" ]; then echo "Already exists: $root; see troubleshooting."; else
  mkdir -p "$root"
  git clone https://github.com/exoteric33/ps2-native-recomp.git "$root/framework" &&
  git -C "$root/framework" checkout --detach 157e1781de61c1b338986a8f6350024838c048f1 &&
  git -C "$root/framework" worktree add --detach "$root/framework-input" 157e1781de61c1b338986a8f6350024838c048f1 &&
  git -C "$root/framework-input" apply "$repo/tools/interactive/controller-deadzone.patch" &&
  sh "$root/framework/scripts/fetch_win_cross.sh" &&
  ln -s "$root/framework/third_party" "$root/framework-input/third_party" &&
  cmake -S "$root/framework" -B "$root/build" -G Ninja -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_BUILD_TYPE=Release &&
  cmake --build "$root/build" --target eerecomp -j 4 &&
  echo 'Framework preparation complete.'
fi
```

If the directory already exists, or any command reports an error, stop and read the build-failure section; do not continue as if preparation succeeded. With preparation complete, run the repository's AOT build script:

```bash
BML3_NATIVE_ROOT="$root" bash "$repo/tools/interactive/build-observed-ee.sh" \
  "$repo/extracted/filesystem/SLPM_626.43" "$root/aot"
```

The script checks the game executable and framework revision and refuses to overwrite an existing output directory. It writes `translate.log`, `configure.log`, and `build.log` inside `~/bml3-native-boot/aot`. After it reports success, copy the **newly built** runner and SDL2 library into the Windows project folder:

```bash
destination="$repo/extracted/interactive/aot-observed-197"
if [ -e "$destination" ]; then
  echo "Already exists: $destination; inspect it before copying."
else
  mkdir -p "$destination" &&
  cp "$root/aot/build/ps2run.exe" "$destination/ps2run.exe" &&
  cp "$root/framework/third_party/sdl2/bin/SDL2.dll" "$destination/SDL2.dll"
fi
```

Enter `exit` to return to PowerShell. The build output and game-derived files stay on your computer and are ignored by Git.

## 6. Launch and play

In File Explorer, open your `BML3-RECOMP` folder and double-click **Play Bomberman AOT.cmd**. Connect your controller before starting if possible. Close the game window to exit. The AOT version reduces the measured first-use EE compilation pauses, but unknown code can still compile on first use, so some pauses remain possible.

Alternatively, from PowerShell in the project folder:

```powershell
& '.\Play Bomberman AOT.cmd'
```

The game uses Japanese menus. Scripted tests used **Circle** to confirm on several screens. An Xbox controller maps **B** to Circle. At an initial memory-card prompt you may need to select an option to continue.

## 7. Controls and settings

The runtime uses SDL2's game-controller mappings. Xbox One S input has been manually confirmed in the project; recognition of a device does not guarantee that every game action works. PlayStation and other SDL2-recognized gamepads should use corresponding physical button positions, but their behavior has not been verified here.

| Xbox | Virtual PS2 button | PlayStation equivalent |
| --- | --- | --- |
| A / B / X / Y | Cross / Circle / Square / Triangle | Cross / Circle / Square / Triangle |
| LB / RB | L1 / R1 | L1 / R1 |
| LT / RT | L2 / R2 | L2 / R2 |
| D-pad / sticks / stick clicks | D-pad / analog sticks / L3 and R3 | D-pad / sticks / L3 and R3 |
| Menu / View | Start / Select | Start / Select equivalents |

Keyboard fallback maps **arrow keys** to the D-pad, **W/A/S/D** to the left stick, **I/J/K/L** to the right stick, **E** to Circle, **Space or Enter** to Cross, **Escape** to Start, and **Tab** to Select. Keyboard fallback is provided by the runtime but was not physically verified in the documented Windows test.

Press **F1** while the game window is focused to open the framework's quick settings menu. The framework also reserves Select followed by Start on a controller for this menu. Keyboard bindings can be edited in `extracted\interactive\playtest\keys.ini`. See [interactive playtest details](docs/INTERACTIVE_PLAYTEST.md) for dead-zone and device-mapping options.

## Saves, caches, and logs

All paths below are inside the project folder and are ignored by Git:

- `extracted\interactive\playtest\card-aot.ps2`: the AOT version's virtual memory card. On its first launch, if the older `card.ps2` exists, the launcher copies it to `card-aot.ps2`. After that, the two cards are separate; progress is not automatically shared.
- `extracted\interactive\playtest\ee-live-aot` and `vu-live-aot`: persistent translated-code caches. They can help make revisited content smoother. Caches are local native code: do not use untrusted cache files.
- `extracted\interactive\playtest\launcher-logs`: separate stdout and stderr logs for each launch. The launcher prints the stderr log path.
- `extracted\interactive\playtest\keys.ini`: keyboard settings.

Back up your virtual memory card if you want to keep your progress. Do not remove or overwrite the original BIN/CUE.

## Troubleshooting

**A file is missing or a game hash does not match.** Check the exact names and locations in sections 2–4. The launcher expects `extracted\disc-view.iso`, `extracted\filesystem\SLPM_626.43`, `extracted\interactive\aot-observed-197\ps2run.exe`, `SDL2.dll` beside it, and `extracted\interactive\llvm-mingw-20260908-ucrt-x86_64\bin\clang++.exe`. A different game edition or image cannot be assumed compatible. A failed converter may leave an incomplete `extracted\disc-view.iso`; after confirming it is only that generated output, move it aside and repeat section 3. Never change the originals.

**Vulkan or graphics initialization fails.** Install an up-to-date graphics driver from your GPU vendor and check that the GPU supports Vulkan. As an unverified fallback, try `& '.\Play Bomberman AOT.cmd' -Backend Auto` or `& '.\Play Bomberman AOT.cmd' -Backend D3D12` in PowerShell. These alternatives have not been validated for this game. See the newest stderr file in `extracted\interactive\playtest\launcher-logs` for the reported GPU and error.

**The Ubuntu build fails.** Check that Ubuntu 24.04 finished installing, the apt command succeeded, and PowerShell started WSL from the project folder. In Ubuntu, `pwd` should show the project path under `/mnt/c/`, and `ls tools/interactive/build-observed-ee.sh` should find the script. The upstream dependency fetch requires network access and checks downloads; retry or investigate a reported hash error instead of bypassing it. Read `~/bml3-native-boot/aot/translate.log`, `configure.log`, or `build.log` if present. The AOT script refuses an existing output directory; choose a **new** output directory for a retry. If framework preparation stopped midway, inspect the existing `~/bml3-native-boot` directory and replace the `root="$HOME/bml3-native-boot"` line in section 5 with a different, unused directory such as `root="$HOME/bml3-native-boot-retry"`; do not delete unknown files.

**A controller is not detected.** Check that Windows sees it, reconnect it, and restart the game. SDL2-recognized PlayStation and generic controllers are expected to work but have not been tested here. The keyboard is a fallback. For more detail, launch with `& '.\Play Bomberman AOT.cmd' -InputLog` and inspect the printed log path.

For detailed build and compatibility evidence, see [AOT compilation](docs/AOT_COMPILATION.md) and [native boot analysis](docs/NATIVE_BOOT_ANALYSIS.md).
