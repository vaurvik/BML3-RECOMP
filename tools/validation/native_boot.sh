#!/usr/bin/env bash
# Reproduce a pinned, isolated PS2-native-recomp boot experiment in WSL.
set -euo pipefail
root="${BML3_EXPERIMENT_ROOT:-$HOME/bml3-native-boot}"
repo="${BML3_PROJECT_ROOT:-/mnt/c/Workspace/Projects/bomberman-land-3-recomp}"
source_dir="$root/framework"
build="$root/build"
generated="$root/generated"
elf="$repo/extracted/filesystem/SLPM_626.43"
disc="$repo/extracted/disc-view.iso"
revision=157e1781de61c1b338986a8f6350024838c048f1
expected=7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d
mkdir -p "$root/logs" "$root/runs"
[[ "$(git -C "$source_dir" rev-parse HEAD)" == "$revision" ]] || { echo 'Unexpected framework revision' >&2; exit 1; }
[[ -z "$(git -C "$source_dir" status --porcelain --untracked-files=no)" ]] || { echo 'Framework tracked files modified' >&2; exit 1; }
printf '%s  %s\n' "$expected" "$elf" | sha256sum -c
case "${1:-}" in
  build)
    [[ ! -e "$build/ps2run" ]] || { echo "Build already exists; choose a new experiment root" >&2; exit 1; }
    { date -u; git -C "$source_dir" rev-parse HEAD; clang++ --version; cmake --version; ninja --version; uname -a; sha256sum "$elf" "$disc"; } > "$root/logs/environment.txt"
    cmake -S "$source_dir" -B "$build" -G Ninja -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_BUILD_TYPE=Release 2>&1 | tee "$root/logs/configure-translator.log"
    cmake --build "$build" --target eerecomp -j 4 2>&1 | tee "$root/logs/build-translator.log"
    "$build/eerecomp" "$elf" --out "$generated" --stats > "$root/logs/translate.log" 2>&1
    if [[ ! -f "$source_dir/third_party/wgpu-native/lib/libwgpu_native.a" ]]; then
      (cd "$source_dir" && sh scripts/fetch_wgpu.sh) 2>&1 | tee "$root/logs/fetch-wgpu.log"
    fi
    sha256sum "$source_dir/third_party/wgpu-native/lib/libwgpu_native.a" >> "$root/logs/environment.txt"
    cmake -S "$source_dir" -B "$build" -G Ninja -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_BUILD_TYPE=Release -DPS2_GENERATED="$generated" 2>&1 | tee "$root/logs/configure-runtime.log"
    cmake --build "$build" --target ps2run -j 4 2>&1 | tee "$root/logs/build-runtime.log"
    ;;
  run)
    frames="${2:?frame count required}"; limit="${3:-60}"
    [[ "$frames" =~ ^[1-9][0-9]*$ && "$limit" =~ ^[1-9][0-9]*$ ]] || { echo 'frames and timeout must be positive integers' >&2; exit 1; }
    tag="${4:-baseline}"
    [[ "$tag" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "invalid run tag" >&2; exit 1; }
    run_dir="$root/runs/frames-$frames-$tag"
    [[ ! -e "$run_dir" ]] || { echo "Refusing to overwrite $run_dir" >&2; exit 1; }
    mkdir -p "$run_dir"
    printf '%s\n' "frames=$frames timeout_seconds=$limit revision=$revision PS2_TRACE_SYS=20,22,2f,40,42,44" > "$run_dir/config.txt"
    extra=()
    trace_env=("PS2_TRACE_SYS=20,22,2f,40,42,44")
    if [[ "$tag" == capture || "$tag" == livecapture ]]; then
      mkdir -p "$run_dir/frames"
      if [[ "$tag" == capture ]]; then
        extra=(--frames-dir "$run_dir/frames" --frame-at 20 --frame-at 40 --frame-at 80 --frame-at 119)
        echo "capture_frames=20,40,80,119 (plus framework defaults)" >> "$run_dir/config.txt"
      else
        extra=(--frames-dir "$run_dir/frames" --frame-at 400 --frame-at 500 --frame-at 599)
        echo "capture_frames=400,500,599 (plus framework defaults)" >> "$run_dir/config.txt"
      fi
      trace_env+=("PS2_TRACE_DISPLAY=1")
      echo "PS2_TRACE_DISPLAY=1" >> "$run_dir/config.txt"
    fi
    if [[ "$tag" == live || "$tag" == livecapture ]]; then
      cache="$run_dir/ee-live"
      if [[ "$tag" == livecapture ]]; then cache="$root/runs/frames-600-live/ee-live"; fi
      trace_env+=("PS2_EE_LIVE=$cache" "PS2_EE_LIVE_BG=0" "PS2_EE_LIVE_JOBS=2" "PS2_EE_LIVE_VERBOSE=1")
      echo "PS2_EE_LIVE=$cache PS2_EE_LIVE_BG=0 PS2_EE_LIVE_JOBS=2 PS2_EE_LIVE_VERBOSE=1" >> "$run_dir/config.txt"
    fi
    # Additional runner arguments follow the tag, e.g. --press 480:circle:15.
    if (( $# > 4 )); then
      printf 'extra_args=' >> "$run_dir/config.txt"
      printf '%q ' "${@:5}" >> "$run_dir/config.txt"
      printf '\n' >> "$run_dir/config.txt"
      extra+=("${@:5}")
    fi
    set +e
    (cd "$run_dir" && env "${trace_env[@]}" timeout --signal=TERM --kill-after=5s "${limit}s" "$build/ps2run" "$elf" --disc "$disc" --memcard "$run_dir/card.ps2" --frames "$frames" --trace-syscalls "${extra[@]}") > "$run_dir/run.log" 2>&1
    rc=$?
    set -e
    echo "$rc" > "$run_dir/exit-code.txt"
    if grep -q "frame limit reached" "$run_dir/run.log"; then outcome=frame_limit
    elif grep -q "missing code at" "$run_dir/run.log"; then outcome=missing_code
    elif [[ "$rc" == 124 ]]; then outcome=timeout
    else outcome=other; fi
    echo "$outcome" > "$run_dir/outcome.txt"
    echo "Run log: $run_dir/run.log (exit $rc, outcome $outcome)"
    if [[ "$rc" -ne 0 ]]; then exit "$rc"; fi
    [[ "$outcome" == frame_limit ]] || exit 3
    ;;
  *) echo "Usage: bash $0 build | run FRAMES [TIMEOUT_SECONDS] [TAG] [RUNNER_ARGS...]" >&2; exit 2 ;;
esac
