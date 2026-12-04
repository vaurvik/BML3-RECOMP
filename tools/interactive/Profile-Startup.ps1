param(
    [Parameter(Mandatory=$true)][ValidateSet('Cold','Warm','Seed')][string]$Mode,
    [string]$Runner = ''
)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$private = Join-Path $project 'extracted\interactive'
$run = Join-Path $private ('profiles\' + $Mode.ToLowerInvariant() + '_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '_' + [guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path $run -Force | Out-Null
$cache = Join-Path $run 'ee-live'
if ($Mode -in @('Warm', 'Seed')) {
    $source = if ($Mode -eq 'Seed') { Join-Path $private 'cache-seed\ee-live' } else { Join-Path $private 'playtest\ee-live' }
    if (-not (Test-Path -LiteralPath $source -PathType Container)) { throw 'No learned Windows cache exists yet.' }
    Copy-Item -LiteralPath $source -Destination $cache -Recurse
}
$env:PS2_VU_CXX = Join-Path $private 'llvm-mingw-20260908-ucrt-x86_64\bin\clang++.exe'
$env:PS2_EE_LIVE = $cache
$env:PS2_EE_LIVE_BG = '0'
$env:PS2_EE_LIVE_JOBS = '2'
$env:PS2_VU_LIVE = '0'
$env:PS2_GPU_BACKEND = 'vulkan'
$env:PS2_PAD_DEADZONE = '4096'
$env:PS2_PAD_LOG = '0'
$env:PS2_RECORD = '0'
$env:PS2_TIME = '300,150'
$env:PS2_IOP_LOAD = '1'
$env:PS2_GPU_WGPU_TIME = '100'
$env:PS2_HITCH_LOG = '100'
$env:PS2_PROFILE = Join-Path $run 'cpu-profile.txt'
$env:PS2_PROFILE_FROM = '300'
$env:PS2_PROFILE_TO = '450'
$exe = if ($Runner) { (Resolve-Path -LiteralPath $Runner).Path } else { Join-Path $private 'runtime-patched\ps2run.exe' }
$elf = Join-Path $project 'extracted\filesystem\SLPM_626.43'
$disc = Join-Path $project 'extracted\disc-view.iso'
$quote = { param($s) '"' + $s.Replace('"', '\"') + '"' }
$arguments = @((& $quote $elf), '--disc', (& $quote $disc), '--memcard', (& $quote (Join-Path $run 'card.ps2')), '--window', '--no-record', '--frames', '500')
"mode=$Mode`nPS2_TIME=300,150`nPS2_IOP_LOAD=1`nPS2_GPU_WGPU_TIME=100`nPS2_HITCH_LOG=100`nPS2_PROFILE_FROM=300`nPS2_PROFILE_TO=450`nPS2_EE_LIVE_BG=0`nPS2_EE_LIVE_JOBS=2`nPS2_VU_LIVE=0`nPS2_PAD_LOG=0`nbackend=vulkan`ncache=$cache`nrunner=$exe`nrunner_sha256=$((Get-FileHash -Algorithm SHA256 -LiteralPath $exe).Hash)" | Set-Content -LiteralPath (Join-Path $run 'config.txt')
$p = Start-Process -FilePath $exe -ArgumentList $arguments -WorkingDirectory $run -WindowStyle Normal -RedirectStandardOutput (Join-Path $run 'stdout.log') -RedirectStandardError (Join-Path $run 'stderr.log') -PassThru
$handle = $p.Handle
$clock = [Diagnostics.Stopwatch]::StartNew()
$peakSampledBytes = 0L
while (-not $p.WaitForExit(1000)) {
    $p.Refresh()
    $peakSampledBytes = [Math]::Max($peakSampledBytes, $p.WorkingSet64)
    if ($clock.Elapsed.TotalSeconds -gt 180) {
        Stop-Process -Id $p.Id
        'timeout' | Set-Content (Join-Path $run 'outcome.txt')
        throw "Profiling timed out: $run"
    }
}
"peak_sampled_runner_working_set_bytes=$peakSampledBytes`nsampling_interval_seconds=1" | Set-Content (Join-Path $run 'memory.txt')
$log = Get-Content -LiteralPath (Join-Path $run 'stderr.log') -Raw
if ($p.ExitCode -ne 0 -or $log -notmatch 'stopped after 500 frames.*frame limit reached') { throw "Profiling did not reach the frame limit; inspect $run" }
"exit=$($p.ExitCode)`noutcome=frame_limit" | Set-Content (Join-Path $run 'outcome.txt')
Write-Output $run
