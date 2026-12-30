@echo off
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Theme.ps1" -Mode Animated
pause
