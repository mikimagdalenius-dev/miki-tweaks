@echo off
rem Prueba de la interfaz nueva (web). La app publicada no cambia.
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0MikiTweaks.ps1" -Web
