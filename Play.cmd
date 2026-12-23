@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Lantern Traveler 6. Keep the editor profile and the portable profile separate.
set "GAME=%~dp0."
if /i "%~1"=="--showcase" goto gallery
if /i "%~1"=="--standalone" goto portable
if not defined GODOT set "GODOT=D:\Godot\Godot_v4.7.2-stable_win64.exe"
if not defined GODOT_CONSOLE set "GODOT_CONSOLE=D:\Godot\Godot_v4.7.2-stable_win64_console.exe"
set "CONSOLE=%GODOT_CONSOLE%"
if /i "%~1"=="--prepare" goto prepare
if not exist "%GODOT%" goto missing
if exist "%GAME%\.godot\uid_cache.bin" if exist "%GAME%\.godot\imported\six_breeze.glb-*.scn" goto ready
:prepare
if not exist "%CONSOLE%" goto missing
echo Importing Lantern Traveler 6 assets with Godot 4.7.2...
"%CONSOLE%" --headless --path "%GAME%" --import
if errorlevel 1 goto failed
:ready
if /i "%~1"=="--prepare" exit /b 0
start "" "%GODOT%" --path "%GAME%"
exit /b %errorlevel%
:gallery
if not exist "%GAME%\showcase.html" exit /b 3
start "" "%GAME%\showcase.html"
exit /b %errorlevel%
:portable
rem Use the exact Chinese filename on both legacy and UTF-8 consoles.
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; $name=-join [char[]](0x63D0,0x706F,0x65C5,0x4EBA); $dir=Join-Path $env:GAME ('..\ForestRPG-Win64-6\release\'+$name+' 6'); $app=Join-Path $dir ($name+'.exe'); if(-not (Test-Path -LiteralPath $app -PathType Leaf)){exit 4}; Start-Process -FilePath $app -WorkingDirectory $dir -WindowStyle Normal"
if not errorlevel 1 exit /b 0
echo Extract Lantern-Traveler-6-Windows-x64.zip and start the game from the extracted folder.
exit /b 4
:missing
echo Open project.godot with Godot 4.7.2 or update the engine paths in this launcher.
if /i not "%~1"=="--prepare" pause
exit /b 2
:failed
echo Godot could not import ForestRPG. Review the output above.
if /i not "%~1"=="--prepare" pause
exit /b 1
