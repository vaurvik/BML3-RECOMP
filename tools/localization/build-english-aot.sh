#!/usr/bin/env bash
# Build a private experimental English runner. It contains translated game code.
set -euo pipefail
[ "$#" -eq 2 ] || { echo 'Usage: build-english-aot.sh PATCHED_ELF NEW_OUTPUT_DIRECTORY' >&2; exit 2; }
elf=$(realpath "$1")
out=$2
root=${BML3_NATIVE_ROOT:-"$HOME/bml3-native-boot"}
repo=$(cd "$(dirname "$0")/../.." && pwd)
revision=157e1781de61c1b338986a8f6350024838c048f1
[ "$(sha256sum "$elf" | cut -d ' ' -f1)" = 4ff1711a5717fdcf97b9612d73e4799c5be791ee814a9bdc1c2b92a944bb84ff ] || { echo 'Unexpected English ELF' >&2; exit 1; }
[ "$(git -C "$root/framework-input" rev-parse HEAD)" = "$revision" ] || { echo 'Unexpected framework revision' >&2; exit 1; }
[ "$(git -C "$root/framework-input" diff --binary | sha256sum | cut -d ' ' -f1)" = "$(sha256sum "$repo/tools/interactive/controller-deadzone.patch" | cut -d ' ' -f1)" ] || { echo 'Unexpected framework modifications' >&2; exit 1; }
[ "$(git -C "$root/framework-input" ls-files --others --exclude-standard)" = third_party ] || { echo 'Unexpected untracked framework files' >&2; exit 1; }
[ ! -e "$out" ] || { echo 'Output exists' >&2; exit 1; }
mkdir -p "$out/generated"
out=$(realpath "$out")
# The manifest contains observed addresses only; all native code is generated from the English ELF.
cp "$repo/tools/localization/english-observed-ee-entries.txt" "$out/entries.txt"
/usr/bin/time -v "$root/build/eerecomp" "$elf" --entries "$out/entries.txt" --out "$out/generated" > "$out/translate.log" 2>&1
cmake -S "$root/framework-input" -B "$out/build" -G Ninja \
 -DCMAKE_TOOLCHAIN_FILE="$root/framework-input/cmake/mingw-cross.cmake" \
 -DPS2_MINGW_ROOT="$root/framework/third_party/llvm-mingw" \
 -DCMAKE_BUILD_TYPE=Release -DPS2_GENERATED="$out/generated" \
 -DPS2_WGPU_DIR="$root/framework/third_party/wgpu-native-win" \
 -DCMAKE_PREFIX_PATH="$root/framework/third_party/sdl2" > "$out/configure.log" 2>&1
/usr/bin/time -v cmake --build "$out/build" --target ps2run -j 4 > "$out/build.log" 2>&1
printf 'Private English runner: %s/build/ps2run.exe\n' "$out"
