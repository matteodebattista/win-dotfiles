@echo off
rem Doppio click per applicare i dotfiles su questo PC.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
pause
