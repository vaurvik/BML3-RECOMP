@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\interactive\Play.ps1" -ExperimentalAot %*
if errorlevel 1 pause
