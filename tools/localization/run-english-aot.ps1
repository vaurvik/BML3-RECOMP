param([Parameter(Mandatory=$true)][string]$Runner,[Parameter(Mandatory=$true)][string]$RunDirectory,[int]$Frames=1600)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$exe=Join-Path $root 'extracted/interactive/english-aot-01/extracted/SLPM_626.43'
$iso=Join-Path $root 'extracted/interactive/english-aot-01/english.iso'
$dll=Join-Path $root 'extracted/interactive/runtime-patched/SDL2.dll'
$compiler=Join-Path $root 'extracted/interactive/llvm-mingw-20260908-ucrt-x86_64/bin/clang++.exe'
if ((Get-FileHash $exe -Algorithm SHA256).Hash -ne '4FF1711A5717FDCF97B9612D73E4799C5BE791EE814A9BDC1C2B92A944BB84FF') { throw 'Unexpected English ELF' }
if ((Get-FileHash $iso -Algorithm SHA256).Hash -ne '6F92649C20ABDF9EB5DBACD510B4FFC41F2AFDE68C6CF7AAE6401F184A458EF5') { throw 'Unexpected English ISO' }
if (Test-Path -LiteralPath $RunDirectory) { throw 'Choose a new isolated run directory' }
New-Item -ItemType Directory -Path $RunDirectory | Out-Null
$out=(Resolve-Path $RunDirectory).Path
New-Item -ItemType Directory -Path "$out/runtime","$out/frames","$out/ee-live","$out/vu-live" | Out-Null
Copy-Item -LiteralPath $Runner -Destination "$out/runtime/ps2run.exe"
Copy-Item -LiteralPath $dll -Destination "$out/runtime/SDL2.dll"
@{ elf = '4FF1711A5717FDCF97B9612D73E4799C5BE791EE814A9BDC1C2B92A944BB84FF'; runner = (Get-FileHash "$out/runtime/ps2run.exe" -Algorithm SHA256).Hash } | ConvertTo-Json | Set-Content -Encoding ascii "$out/provenance.json"
$env:PS2_EE_LIVE="$out/ee-live"; $env:PS2_VU_LIVE="$out/vu-live"; $env:PS2_VU_CXX=$compiler
$env:PS2_EE_LIVE_BG='0'; $env:PS2_EE_LIVE_JOBS='2'; $env:PS2_VU_LIVE_JOBS='2'
$env:PS2_GPU_BACKEND='vulkan'; $env:PS2_RECORD='0'; $env:PS2_TIME='1400,150'; $env:PS2_IOP_LOAD='1'
Remove-Item Env:BML3_LOCALIZATION_CATALOG,Env:BML3_LOCALIZATION_SETTINGS -ErrorAction SilentlyContinue
$q={param($s) '"'+$s+'"'}
$a=@((&$q $exe),'--disc',(&$q $iso),'--memcard',(&$q "$out/card.ps2"),'--window','--no-record','--frames',[string]$Frames,'--frames-dir',(&$q "$out/frames"),'--frame-at','120','--frame-at','480','--frame-at','800','--frame-at','1100','--frame-at','1400','--frame-at','1500','--save-state',(&$q "1500:$out/checkpoint.state"),'--press','480:circle:15','--press','560:circle:15','--press','675:up:12','--press','710:circle:15','--press','1050:start:15','--press','1350:circle:12')
$p=Start-Process -FilePath "$out/runtime/ps2run.exe" -ArgumentList $a -WorkingDirectory $out -WindowStyle Normal -RedirectStandardOutput "$out/stdout.log" -RedirectStandardError "$out/stderr.log" -PassThru
$handle=$p.Handle
if(-not $p.WaitForExit(600000)){Stop-Process -Id $p.Id; throw "Run timed out; logs in $out"}
"exit=$($p.ExitCode)" | Set-Content "$out/outcome.txt"
if($p.ExitCode -ne 0){throw "Run failed; logs in $out"}
Write-Host "Run finished; inspect $out/stderr.log for the frame limit and errors."
