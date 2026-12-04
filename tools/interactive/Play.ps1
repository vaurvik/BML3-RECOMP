param(
    [ValidateSet('Vulkan', 'Auto', 'D3D12')]
    [string]$Backend = 'Vulkan',
    [ValidateRange(0, 32767)]
    [int]$Deadzone = 4096,
    [switch]$InputLog
)

$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$private = Join-Path $project 'extracted\interactive'
$runner = Join-Path $private 'runtime-patched\ps2run.exe'
$compiler = Join-Path $private 'llvm-mingw-20260908-ucrt-x86_64\bin\clang++.exe'
$elf = Join-Path $project 'extracted\filesystem\SLPM_626.43'
$disc = Join-Path $project 'extracted\disc-view.iso'
foreach ($path in @($runner, $compiler, $elf, $disc)) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Required file not found: $path. See docs/INTERACTIVE_PLAYTEST.md." }
}
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $elf).Hash -ne '7D74A69C5DD7841D39F1B92DA137031C6C2131208157DA25524C5091FF499C2D') {
    throw 'The extracted ELF does not match the tested game. No game was launched.'
}
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $disc).Hash -ne 'A0C61C34236486BC694A6A1E37E2BC75B67C1A13F96B25AE30691C4322B9DC22') {
    throw 'The extracted disc image does not match the tested game. No game was launched.'
}
$play = Join-Path $private 'playtest'
$logDir = Join-Path $play 'launcher-logs'
New-Item -ItemType Directory -Force -Path $play, $logDir | Out-Null
$id = '{0}_{1}' -f (Get-Date -Format 'yyyyMMdd_HHmmss'), ([guid]::NewGuid().ToString('N').Substring(0,8))
$stdout = Join-Path $logDir "$id.stdout.log"
$stderr = Join-Path $logDir "$id.stderr.log"
$env:PS2_VU_CXX = $compiler
$env:PS2_EE_LIVE = Join-Path $play 'ee-live'
$seed = Join-Path $private 'cache-seed\ee-live'
if (-not (Test-Path -LiteralPath $env:PS2_EE_LIVE) -and (Test-Path -LiteralPath $seed -PathType Container)) {
    Copy-Item -LiteralPath $seed -Destination $env:PS2_EE_LIVE -Recurse
    Write-Host 'Prepared the tested startup cache.'
}
$env:PS2_EE_LIVE_BG = '0'
$env:PS2_EE_LIVE_JOBS = '2'
$env:PS2_VU_LIVE = Join-Path $play 'vu-live'
$vuSeed = Join-Path $private 'cache-seed\vu-live'
if (-not (Test-Path -LiteralPath $env:PS2_VU_LIVE) -and (Test-Path -LiteralPath $vuSeed -PathType Container)) {
    Copy-Item -LiteralPath $vuSeed -Destination $env:PS2_VU_LIVE -Recurse
    Write-Host 'Prepared the tested VU cache.'
}
$env:PS2_VU_LIVE_JOBS = '2'
$env:PS2_PAD_LOG = if ($InputLog) { '1' } else { '0' }
$env:PS2_PAD_DEADZONE = [string]$Deadzone
$env:PS2_RECORD = '0'
if ($Backend -eq 'Auto') { Remove-Item Env:PS2_GPU_BACKEND -ErrorAction SilentlyContinue }
elseif ($Backend -eq 'D3D12') { $env:PS2_GPU_BACKEND = 'dx12' }
else { $env:PS2_GPU_BACKEND = 'vulkan' }
$controllerDb = Join-Path $private 'gamecontrollerdb.txt'
if (Test-Path -LiteralPath $controllerDb -PathType Leaf) { $env:SDL_GAMECONTROLLERCONFIG_FILE = $controllerDb }
$card = Join-Path $play 'card.ps2'
$quote = { param($s) '"' + $s.Replace('"', '\"') + '"' }
$arguments = @((& $quote $elf), '--disc', (& $quote $disc), '--memcard', (& $quote $card), '--window', '--no-record')
Write-Host 'Opening Bomberman Land 3. Close the game window to exit.'
Write-Host 'First-time code translation can pause the game for a while; please leave the window open.'
Write-Host "Game log: $stderr"
$process = Start-Process -FilePath $runner -ArgumentList $arguments -WorkingDirectory $play -WindowStyle Normal -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
$handle = $process.Handle
$process.WaitForExit()
if ($process.ExitCode -ne 0) { throw "Game exited with code $($process.ExitCode); inspect $stderr" }
$log = Get-Content -LiteralPath $stderr -Raw
if ($log -match '\[ee\] halted: missing code') { throw "Game stopped on missing translated code; inspect $stderr" }
Write-Host "Game closed. Inspect the log if the game stopped unexpectedly: $stderr"
