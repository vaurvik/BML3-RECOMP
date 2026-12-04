param(
    [Parameter(Mandatory=$true)][ValidateSet('Menu','Ship')][string]$Scene,
    [switch]$VuLive,
    [string]$VuSeed = '',
    [string]$EeSeed = '',
    [switch]$ColdEe,
    [int]$EndFrame = 0,
    [switch]$VuCheck,
    [string]$Runner = ''
)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$private = Join-Path $project 'extracted\interactive'
$name = '{0}_{1}_{2}_{3}' -f $Scene.ToLowerInvariant(), $(if ($VuLive) {'vu-on'} else {'vu-off'}), (Get-Date -Format 'yyyyMMdd_HHmmss'), [guid]::NewGuid().ToString('N').Substring(0,8)
$run = Join-Path $private ('scene-profiles\' + $name)
New-Item -ItemType Directory -Force -Path $run | Out-Null
$cache = Join-Path $run 'ee-live'
if (-not $ColdEe) {
    $source = if ($EeSeed) { $EeSeed } else { Join-Path $private 'playtest\ee-live' }
    if (-not (Test-Path -LiteralPath $source -PathType Container)) { throw 'No learned EE cache exists.' }
    Copy-Item -LiteralPath $source -Destination $cache -Recurse
}
$env:PS2_VU_CXX = Join-Path $private 'llvm-mingw-20260908-ucrt-x86_64\bin\clang++.exe'
$env:PS2_EE_LIVE = $cache
$env:PS2_EE_LIVE_BG = '0'
$env:PS2_EE_LIVE_JOBS = '2'
$vuCache = Join-Path $run 'vu-live'
if ($VuLive) {
    if ($VuSeed) { Copy-Item -LiteralPath $VuSeed -Destination $vuCache -Recurse }
    $env:PS2_VU_LIVE = $vuCache
    $env:PS2_VU_LIVE_JOBS = '2'
} else { $env:PS2_VU_LIVE = '0' }
if ($VuCheck) { $env:PS2_VU_CHECK = '1' } else { Remove-Item Env:PS2_VU_CHECK -ErrorAction SilentlyContinue }
$env:PS2_GPU_BACKEND = 'vulkan'
$env:PS2_PAD_DEADZONE = '4096'
$env:PS2_PAD_LOG = '0'
$env:PS2_RECORD = '0'
$env:PS2_IOP_LOAD = '1'
$env:PS2_GPU_WGPU_TIME = '50'
$env:PS2_PROFILE = Join-Path $run 'cpu-profile.txt'
if ($Scene -eq 'Menu') { $from = 1250; $end = 1450 }
else { $from = 3720; $end = 3920 }
if ($EndFrame -gt 0) { $end = $EndFrame }
$env:PS2_TIME = "$from,150"
$env:PS2_PROFILE_FROM = [string]$from
$env:PS2_PROFILE_TO = [string]($from + 150)
$exe = if ($Runner) { (Resolve-Path -LiteralPath $Runner).Path } else { Join-Path $private 'runtime-patched\ps2run.exe' }
$elf = Join-Path $project 'extracted\filesystem\SLPM_626.43'
$disc = Join-Path $project 'extracted\disc-view.iso'
$quote = { param($s) '"' + $s.Replace('"', '\"') + '"' }
$arguments = @((& $quote $elf), '--disc', (& $quote $disc), '--memcard', (& $quote (Join-Path $run 'card.ps2')), '--window', '--no-record', '--frames', [string]$end)
if ($Scene -eq 'Menu') {
    $arguments += @('--press','480:circle:15','--press','560:circle:15','--press','675:up:12','--press','710:circle:15','--press','1050:start:15')
} else {
    $state = Join-Path $private 'checkpoints\ship-dialogue-3700.state'
    $arguments += @('--load-state', (& $quote $state), '--frames-dir', (& $quote (Join-Path $run 'frames')), '--frame-at', [string]$from)
    New-Item -ItemType Directory -Path (Join-Path $run 'frames') | Out-Null
}
"scene=$Scene`nvu_live=$VuLive`nvu_check=$VuCheck`nvu_seed=$VuSeed`nee_seed=$EeSeed`ncold_ee=$ColdEe`nframes=$from-$($from+150)`nend_frame=$end`nPS2_IOP_LOAD=1`nPS2_GPU_WGPU_TIME=50`nPS2_PROFILE_FROM=$from`nPS2_PROFILE_TO=$($from+150)`nbackend=vulkan`nrunner=$exe`nrunner_sha256=$((Get-FileHash -Algorithm SHA256 -LiteralPath $exe).Hash)" | Set-Content (Join-Path $run 'config.txt')
$p = Start-Process -FilePath $exe -ArgumentList $arguments -WorkingDirectory $run -WindowStyle Normal -RedirectStandardOutput (Join-Path $run 'stdout.log') -RedirectStandardError (Join-Path $run 'stderr.log') -PassThru
$handle = $p.Handle
$clock = [Diagnostics.Stopwatch]::StartNew()
$peakSampledBytes = 0L
while (-not $p.WaitForExit(1000)) {
    $p.Refresh()
    $peakSampledBytes = [Math]::Max($peakSampledBytes, $p.WorkingSet64)
    if ($clock.Elapsed.TotalSeconds -gt 240) {
        Stop-Process -Id $p.Id
        'timeout' | Set-Content (Join-Path $run 'outcome.txt')
        throw "Profile timed out: $run"
    }
}
"peak_sampled_runner_working_set_bytes=$peakSampledBytes`nsampling_interval_seconds=1" | Set-Content (Join-Path $run 'memory.txt')
$log = Get-Content (Join-Path $run 'stderr.log') -Raw
if ($p.ExitCode -ne 0 -or $log -notmatch "stopped after $end frames.*frame limit reached") { throw "Profile did not reach frame limit: $run" }
"exit=$($p.ExitCode)`noutcome=frame_limit" | Set-Content (Join-Path $run 'outcome.txt')
Write-Output $run
