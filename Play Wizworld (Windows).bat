@echo off
rem Starts Wizworld on Windows. Put the Godot 4.5.1 program (Godot_v4.5.1-stable_win64.exe) in this folder, next to this file.
setlocal
cd /d "%~dp0"
set "GODOT="
for %%F in (Godot*win64.exe) do set "GODOT=%%~fF"
if not defined GODOT for %%F in (Godot*.exe) do set "GODOT=%%~fF"
if not defined GODOT goto missing
echo Getting the pictures and sounds ready. The first time takes a little longer.
"%GODOT%" --headless --path "%~dp0game" --import >nul 2>&1
start "" "%GODOT%" --path "%~dp0game"
exit /b 0
:missing
echo Godot is not in this folder yet.
echo Get Godot 4.5.1 for Windows (the Standard one, not .NET) from godotengine.org/download/archive
echo Unzip it, put the .exe file next to this one, and try again.
pause
exit /b 1
