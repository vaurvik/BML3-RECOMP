param([Parameter(Mandatory=$true)][string]$Prior,[Parameter(Mandatory=$true)][string]$RunDirectory)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$prior=(Resolve-Path $Prior).Path
$provenance=Get-Content "$prior/provenance.json" -Raw | ConvertFrom-Json
if ($provenance.elf -ne '4FF1711A5717FDCF97B9612D73E4799C5BE791EE814A9BDC1C2B92A944BB84FF' -or $provenance.runner -ne (Get-FileHash "$prior/runtime/ps2run.exe" -Algorithm SHA256).Hash) { throw 'Prior runner is not the recorded English variant' }
$exe=Join-Path $root 'extracted/interactive/english-aot-01/extracted/SLPM_626.43'
$iso=Join-Path $root 'extracted/interactive/english-aot-01/english.iso'
if ((Get-FileHash $exe -Algorithm SHA256).Hash -ne '4FF1711A5717FDCF97B9612D73E4799C5BE791EE814A9BDC1C2B92A944BB84FF') { throw 'Unexpected English ELF' }
if ((Get-FileHash $iso -Algorithm SHA256).Hash -ne '6F92649C20ABDF9EB5DBACD510B4FFC41F2AFDE68C6CF7AAE6401F184A458EF5') { throw 'Unexpected English ISO' }
if (Test-Path -LiteralPath $RunDirectory) { throw 'Choose a new directory' }
New-Item -ItemType Directory -Path $RunDirectory | Out-Null
$out=(Resolve-Path $RunDirectory).Path
Copy-Item "$prior/runtime" "$out/runtime" -Recurse
Copy-Item "$prior/ee-live" "$out/ee-live" -Recurse
Copy-Item "$prior/vu-live" "$out/vu-live" -Recurse
if (Test-Path "$prior/card.ps2" -PathType Leaf) { Copy-Item "$prior/card.ps2" "$out/card.ps2" }
Copy-Item "$prior/checkpoint.state" "$out/checkpoint.state"
Copy-Item "$prior/provenance.json" "$out/provenance.json"
New-Item -ItemType Directory "$out/frames" | Out-Null
$env:PS2_EE_LIVE="$out/ee-live"; $env:PS2_VU_LIVE="$out/vu-live"
$env:PS2_VU_CXX=Join-Path $root 'extracted/interactive/llvm-mingw-20260908-ucrt-x86_64/bin/clang++.exe'
$env:PS2_EE_LIVE_BG='0'; $env:PS2_EE_LIVE_JOBS='2'; $env:PS2_VU_LIVE_JOBS='2'; $env:PS2_GPU_BACKEND='vulkan'; $env:PS2_RECORD='0'; $env:PS2_IOP_LOAD='1'; $env:PS2_TIME='1600,150'
Remove-Item Env:BML3_LOCALIZATION_CATALOG,Env:BML3_LOCALIZATION_SETTINGS -ErrorAction SilentlyContinue
$q={param($s) '"'+$s+'"'}
$a=@((&$q $exe),'--disc',(&$q $iso),'--memcard',(&$q "$out/card.ps2"),'--window','--no-record','--load-state',(&$q "$out/checkpoint.state"),'--frames','2300','--frames-dir',(&$q "$out/frames"),'--frame-at','1510','--frame-at','1600','--frame-at','1750','--frame-at','1900','--frame-at','2050','--frame-at','2200','--press','1530:start:15','--press','1850:circle:15','--press','2050:circle:15')
$p=Start-Process -FilePath "$out/runtime/ps2run.exe" -ArgumentList $a -WorkingDirectory $out -WindowStyle Normal -RedirectStandardOutput "$out/stdout.log" -RedirectStandardError "$out/stderr.log" -PassThru
$handle=$p.Handle
if(-not $p.WaitForExit(600000)){Stop-Process -Id $p.Id; throw "Run timed out; logs in $out"}
"exit=$($p.ExitCode)" | Set-Content "$out/outcome.txt"
if($p.ExitCode -ne 0){throw "Run failed; logs in $out"}
Write-Host "Run finished; inspect $out/stderr.log."
