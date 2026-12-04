#!/usr/bin/env bash
set -euo pipefail
project="$(cd "$(dirname "$0")/../.." && pwd)"
host="${1:?pass the patched framework host directory}"
binary="$(mktemp "${TMPDIR:-/tmp}/bml3-deadzone.XXXXXXXX")"
trap 'rm -f -- "$binary"' EXIT
"${CXX:-clang++}" -std=c++20 -I "$host" "$project/tools/interactive/test_deadzone.cpp" -o "$binary"
env PS2_PAD_DEADZONE=4096 "$binary" 0 0 128 128
env PS2_PAD_DEADZONE=4096 "$binary" 4096 0 128 128
env PS2_PAD_DEADZONE=4096 "$binary" 2048 2048 128 128
env PS2_PAD_DEADZONE=4096 "$binary" 8192 0 146 128
env PS2_PAD_DEADZONE=4096 "$binary" 32767 0 255 128
env PS2_PAD_DEADZONE=4096 "$binary" -32768 0 0 128
env PS2_PAD_DEADZONE=0 "$binary" 4096 0 144 128
env PS2_PAD_DEADZONE=invalid "$binary" 4096 0 144 128
env PS2_PAD_DEADZONE=99999 "$binary" 4096 0 144 128
echo 'Dead-zone checks passed.'
