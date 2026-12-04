#!/usr/bin/env bash
# Experimental local-only Windows build. The output contains game-derived code.
set -euo pipefail
if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
  echo "Usage: $0 /absolute/path/to/SLPM_626.43 /absolute/new/output-directory [entries.txt]" >&2
  exit 2
fi
elf=$(realpath "$1")
out=$2
root=${BML3_NATIVE_ROOT:-"$HOME/bml3-native-boot"}
repo=$(cd "$(dirname "$0")/../.." && pwd)
expected_elf=7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d
expected_revision=157e1781de61c1b338986a8f6350024838c048f1
[ "$(sha256sum "$elf" | cut -d ' ' -f 1)" = "$expected_elf" ] || { echo 'Unexpected ELF hash' >&2; exit 1; }
[ "$(git -C "$root/framework-input" rev-parse HEAD)" = "$expected_revision" ] || { echo 'Unexpected framework revision' >&2; exit 1; }
[ ! -e "$out" ] || { echo 'Output already exists; choose a new directory' >&2; exit 1; }
mkdir -p "$out/generated"
out=$(realpath "$out")
entries=${3:-"$repo/tools/interactive/observed-main-ee-entries.txt"}
cp "$entries" "$out/entries.txt"
/usr/bin/time -v "$root/build/eerecomp" "$elf" --entries "$out/entries.txt" --out "$out/generated" > "$out/translate.log" 2>&1
cmake -S "$root/framework-input" -B "$out/build" -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$root/framework-input/cmake/mingw-cross.cmake" \
  -DPS2_MINGW_ROOT="$root/framework/third_party/llvm-mingw" \
  -DCMAKE_BUILD_TYPE=Release -DPS2_GENERATED="$out/generated" \
  -DPS2_WGPU_DIR="$root/framework/third_party/wgpu-native-win" \
  -DCMAKE_PREFIX_PATH="$root/framework/third_party/sdl2" > "$out/configure.log" 2>&1
/usr/bin/time -v cmake --build "$out/build" --target ps2run -j 4 > "$out/build.log" 2>&1
echo "Experimental runner built in $out/build; it is not installed into the launcher."
