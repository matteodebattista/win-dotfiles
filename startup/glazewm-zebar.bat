@echo off
start "" "C:\Program Files\glzr.io\GlazeWM\glazewm.exe"
timeout /t 3 /nobreak >nul
rem Watchdog: avvia Zebar e lo rilancia se va in crash, finche' GlazeWM e' in esecuzione.
start "" /min powershell -NoProfile -WindowStyle Hidden -Command "while (Get-Process glazewm -ErrorAction SilentlyContinue) { if (-not (Get-Process zebar -ErrorAction SilentlyContinue)) { Start-Process 'C:\Program Files\glzr.io\Zebar\zebar.exe' }; Start-Sleep -Seconds 3 }"
exit
