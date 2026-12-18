@echo off
REM Double-click launcher for stock-query GUI.
REM Uses -NoProfile for faster startup; -WindowStyle Hidden hides the console window
REM (the WPF window is the visible UI).
start "" powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0gui.ps1"
