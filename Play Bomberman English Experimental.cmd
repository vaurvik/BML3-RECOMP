@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\localization\Play-English-AOT.ps1"
if errorlevel 1 pause
