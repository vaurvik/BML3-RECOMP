# Alpha 1.0.1: Experimental English AOT playtest

This prerelease adds a separate Windows AOT build for the English fan translation. The repository does **not** contain a game executable, disc image, game assets, or the English patch. You need your own verified Japanese disc image, the separately supplied [English patch v1.2](https://github.com/GuiAugusti/bomberman-land-3-english/releases/tag/v1.2), and a local build. Do not share the patched image or game-derived build output.

English translation and patch by [GuiAugusti](https://github.com/GuiAugusti/bomberman-land-3-english), AI-assisted. The upstream project distributes its own patch; see its README for credits, font licenses, and terms. The patcher code's MIT license does not automatically establish redistribution rights for every translated asset.

The English build has been tested through startup, the main menu, and the Bomberman Land submenu. Scripted input and same-variant save-state restoration worked in those checks. Kart character selection was reached, but racing and changed overlay execution remain unverified. Battle Mode loaded a separate executable and showed a black screen at the bounded checkpoint. New code and graphics programs can still cause pauses. Physical controller input has not yet been retested in the English build.

## 1. Prepare the original game and tools

Follow sections 1–5 of [INSTALL.md](INSTALL.md) to place and verify your own BIN/CUE, create `extracted\disc-view.iso`, install the Windows compiler, and prepare the pinned Ubuntu framework and dependencies. The English build uses the same prerequisites. Do not overwrite your original files. If the Japanese AOT build is already available, keep it: the English build has separate saves and caches.

## 2. Download the English patch and its applier

In PowerShell, from this repository folder:

```powershell
$ref = 'extracted\interactive\english-upstream-reference'
if (Test-Path -LiteralPath $ref) { throw 'The reference folder already exists; inspect it before continuing.' }
git clone https://github.com/GuiAugusti/bomberman-land-3-english.git $ref
if ($LASTEXITCODE -ne 0) { throw 'Clone failed.' }
git -C $ref checkout --detach f18956b36ca57a4a495bc514b909dca731c8bb66
if ($LASTEXITCODE -ne 0) { throw 'Checkout failed.' }
$patch = "$ref\BL3_EN-v1.2.bl3p"
Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/GuiAugusti/bomberman-land-3-english/releases/download/v1.2/BL3_EN.bl3p' -OutFile $patch
if ((Get-FileHash -Algorithm SHA256 $patch).Hash -ne 'EA50E827CF0F0A3105F2C4417A352837087273A2C00BF49112E9D946F094047B') { throw 'Patch hash mismatch; stop.' }
```

## 3. Create separate English game files

These commands check the original image and patch, make an English BIN/CUE in `extracted`, construct a separate ISO, and extract a verified English ELF. The upstream patcher may take several minutes; it writes a new image and recomputes sector checks. The tools refuse existing outputs. Never use the original folder for the output.

```powershell
$bin = 'original\Bomberman Land 3 (Japan)\Bomberman Land 3 (Japan).bin'
$ref = 'extracted\interactive\english-upstream-reference'
$patch = "$ref\BL3_EN-v1.2.bl3p"
$applier = "$ref\patch\bl3_apply_patch.py"
$out = 'extracted\interactive\english-aot-01'
if (Test-Path -LiteralPath $out) { throw 'English output exists; inspect it before continuing.' }
New-Item -ItemType Directory -Path $out | Out-Null
python $applier $bin $patch "$out\english.bin"
if ($LASTEXITCODE -ne 0) { throw 'English patch failed.' }
python tools\localization\create-english-iso.py --raw $bin --iso extracted\disc-view.iso --patch $patch --applier $applier --out "$out\english.iso"
if ($LASTEXITCODE -ne 0) { throw 'English ISO creation failed.' }
python tools\localization\verify_raw_iso.py "$out\english.bin" "$out\english.iso"
if ($LASTEXITCODE -ne 0) { throw 'Patched BIN and ISO differ.' }
New-Item -ItemType Directory -Path "$out\extracted" | Out-Null
python tools\localization\extract-english-elf.py --raw "$out\english.bin" --applier $applier --out "$out\extracted\SLPM_626.43"
if ($LASTEXITCODE -ne 0) { throw 'English ELF extraction failed.' }
```

## 4. Build the English AOT program

From PowerShell in the repository, open Ubuntu:

```powershell
wsl.exe -d Ubuntu-24.04 --cd $PWD.Path
```

In Ubuntu, with the pinned framework prepared by the installation guide:

```bash
repo="$PWD"
root="$HOME/bml3-native-boot"
BML3_NATIVE_ROOT="$root" bash "$repo/tools/localization/build-english-aot.sh" \
  "$repo/extracted/interactive/english-aot-01/extracted/SLPM_626.43" "$root/english-aot-broad"
```

The build refuses an existing output directory. If it succeeds, copy the generated executable and SDL2 to the English-only launcher directory:

```bash
destination="$repo/extracted/interactive/english-aot-broad-01"
if [ -e "$destination" ]; then
  echo "Already exists: $destination; inspect it before copying."
else
  mkdir -p "$destination" &&
  cp "$root/english-aot-broad/build/ps2run.exe" "$destination/ps2run.exe" &&
  cp "$root/framework/third_party/sdl2/bin/SDL2.dll" "$destination/SDL2.dll"
fi
```

Type `exit` to return to PowerShell. Keep the generated files private and out of Git.

## 5. Play

Double-click **Play Bomberman English Experimental.cmd** in the repository folder. Connect your controller first; keyboard controls and F1 settings are described in [INSTALL.md](INSTALL.md). There is no F1 language selector. Close the game window to exit.

English saves, settings, logs, and caches are under `extracted\interactive\english-playtest\`, separate from the Japanese launcher. Do not exchange save states between versions. A first visit to a scene can still pause for code or graphics compilation; later visits may be faster. The broad AOT build reduced measured startup stalls, but performance and correctness across the entire game are not established.

If setup fails, check the error and the logs in `~/bml3-native-boot/english-aot-broad/`, plus the troubleshooting section of [INSTALL.md](INSTALL.md). For exact tested results and limitations see [localization architecture](docs/LOCALIZATION_ARCHITECTURE.md).
