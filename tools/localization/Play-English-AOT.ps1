param([ValidateSet('Vulkan','Auto','D3D12')][string]$Backend='Vulkan',[ValidateRange(0,3600)][int]$Frames=0)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$private=Join-Path $root 'extracted/interactive'
$runner=Join-Path $private 'english-aot-broad-01/ps2run.exe'
$elf=Join-Path $private 'english-aot-01/extracted/SLPM_626.43'
$disc=Join-Path $private 'english-aot-01/english.iso'
$compiler=Join-Path $private 'llvm-mingw-20260908-ucrt-x86_64/bin/clang++.exe'
foreach($p in @($runner,$elf,$disc,$compiler,(Join-Path $private 'english-aot-broad-01/SDL2.dll'))){if(-not (Test-Path -LiteralPath $p -PathType Leaf)){throw "Missing $p; see docs/LOCALIZATION_ARCHITECTURE.md."}}
if ((Get-FileHash $elf -Algorithm SHA256).Hash -ne '4FF1711A5717FDCF97B9612D73E4799C5BE791EE814A9BDC1C2B92A944BB84FF') {throw 'Unexpected English ELF'}
if ((Get-FileHash $disc -Algorithm SHA256).Hash -ne '6F92649C20ABDF9EB5DBACD510B4FFC41F2AFDE68C6CF7AAE6401F184A458EF5') {throw 'Unexpected English disc'}
$play=Join-Path $private 'english-playtest'; $logs=Join-Path $play 'logs-launcher'
New-Item -ItemType Directory -Force $play,$logs | Out-Null
foreach($cache in @('ee-live','vu-live')){
 $dest=Join-Path $play $cache
 if(-not (Test-Path -LiteralPath $dest)){
  New-Item -ItemType Directory $dest | Out-Null
  foreach($seedRun in @('english-aot-broad-run-01','english-aot-run-09')){
   $seedRoot=Join-Path $private $seedRun; $record=Join-Path $seedRoot 'provenance.json'; $seed=Join-Path $seedRoot $cache
   if((Test-Path -LiteralPath $record -PathType Leaf) -and (Test-Path -LiteralPath $seed -PathType Container)){
    $provenance=Get-Content $record -Raw | ConvertFrom-Json
    $seedRunner=Join-Path $seedRoot 'runtime/ps2run.exe'
    if($provenance.elf -eq '4FF1711A5717FDCF97B9612D73E4799C5BE791EE814A9BDC1C2B92A944BB84FF' -and (Test-Path -LiteralPath $seedRunner -PathType Leaf) -and $provenance.runner -eq (Get-FileHash $seedRunner -Algorithm SHA256).Hash){
     Get-ChildItem -LiteralPath $seed -File | Where-Object { $_.Extension -in '.dll','.mark' } | ForEach-Object { if(-not (Test-Path -LiteralPath (Join-Path $dest $_.Name))) { Copy-Item -LiteralPath $_.FullName -Destination $dest } }
     Write-Host "Prepared English $cache cache from $seedRun."
    }
   }
  }
 }
}
$env:PS2_EE_LIVE=Join-Path $play 'ee-live'; $env:PS2_VU_LIVE=Join-Path $play 'vu-live'; $env:PS2_VU_CXX=$compiler
$env:PS2_EE_LIVE_BG='0'; $env:PS2_EE_LIVE_JOBS='2'; $env:PS2_VU_LIVE_JOBS='2'; $env:PS2_PAD_DEADZONE='4096'; $env:PS2_RECORD='0'
Remove-Item Env:PS2_TIME,Env:PS2_IOP_LOAD,Env:BML3_LOCALIZATION_CATALOG,Env:BML3_LOCALIZATION_SETTINGS -ErrorAction SilentlyContinue
if($Backend -eq 'Auto'){Remove-Item Env:PS2_GPU_BACKEND -ErrorAction SilentlyContinue}elseif($Backend -eq 'D3D12'){$env:PS2_GPU_BACKEND='dx12'}else{$env:PS2_GPU_BACKEND='vulkan'}
$db=Join-Path $private 'gamecontrollerdb.txt'; if(Test-Path -LiteralPath $db){$env:SDL_GAMECONTROLLERCONFIG_FILE=$db}
$id='{0}_{1}' -f (Get-Date -Format 'yyyyMMdd_HHmmss'),([guid]::NewGuid().ToString('N').Substring(0,8))
$stdout=Join-Path $logs "$id.stdout.log"; $stderr=Join-Path $logs "$id.stderr.log"
$q={param($s) '"'+$s+'"'}
$arguments=@((&$q $elf),'--disc',(&$q $disc),'--memcard',(&$q (Join-Path $play 'card.ps2')),'--window','--no-record')
if($Frames -gt 0){$arguments += @('--frames',[string]$Frames)}
Write-Host 'Starting the experimental English build. Saves and caches are separate from Japanese mode.'
Write-Host 'New code or VU programs can still pause the game. Press F1 for settings; close the game window to exit.'
Write-Host "Log: $stderr"
$p=Start-Process -FilePath $runner -ArgumentList $arguments -WorkingDirectory $play -WindowStyle Normal -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
$handle=$p.Handle; $p.WaitForExit()
if($p.ExitCode -ne 0){throw "Game exited with code $($p.ExitCode); inspect $stderr"}
if((Get-Content $stderr -Raw) -match '\[ee\] halted: missing code'){throw "Game stopped on missing code; inspect $stderr"}
