@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Lantern Traveler 10. Keep the editor profile and the portable profile separate.
set "GAME=%~dp0."
if /i "%~1"=="--showcase" goto gallery
if /i "%~1"=="--planner" goto planner
if /i "%~1"=="--standalone" goto portable
if not defined GODOT set "GODOT=D:\Godot\Godot_v4.7.2-stable_win64.exe"
if not defined GODOT_CONSOLE set "GODOT_CONSOLE=D:\Godot\Godot_v4.7.2-stable_win64_console.exe"
set "CONSOLE=%GODOT_CONSOLE%"
if /i "%~1"=="--prepare" goto prepare
if not exist "%GODOT%" goto missing
if not exist "%GAME%\.godot\uid_cache.bin" goto prepare
if not exist "%GAME%\.godot\imported\ten_bandstand.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\ten_scribe.png-*.ctex" goto prepare
if not exist "%GAME%\.godot\imported\ten_pages.ogg-*.oggvorbisstr" goto prepare
if not exist "%GAME%\.godot\imported\ten_ray.png-*.ctex" goto prepare
if not exist "%GAME%\.godot\imported\ten_tune5.ogg-*.oggvorbisstr" goto prepare
if not exist "%GAME%\.godot\imported\ten_levels.png-*.ctex" goto prepare
if not exist "%GAME%\.godot\imported\ten_compass.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\nine_land.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\nine_cairn.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\nine_pennant.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\mainland.png-*.ctex" goto prepare
if not exist "%GAME%\.godot\imported\six_breeze.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\seven_harbor.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\seven_ridge.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\seven_owl.png-*.ctex" goto prepare
if not exist "%GAME%\.godot\imported\seven_lanterns.ogg-*.oggvorbisstr" goto prepare
if not exist "%GAME%\.godot\imported\eight_smith.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\eight_seam.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\eight_dial.glb-*.scn" goto prepare
if not exist "%GAME%\.godot\imported\eight_Ridge.png-*.ctex" goto prepare
if not exist "%GAME%\.godot\imported\stars.png-*.ctex" goto prepare
if not exist "%GAME%\.godot\imported\eight_forge.wav-*.sample" goto prepare
goto ready
:prepare
if not exist "%CONSOLE%" goto missing
echo Importing Lantern Traveler 10 assets with Godot 4.7.2...
"%CONSOLE%" --headless --path "%GAME%" --import
if errorlevel 1 goto failed
:ready
if /i "%~1"=="--prepare" exit /b 0
start "" "%GODOT%" --path "%GAME%"
exit /b %errorlevel%
:planner
if not exist "%GAME%\checks\eight\planner.html" goto missingplanner
start "" "%GAME%\checks\eight\planner.html"
exit /b %errorlevel%
:missingplanner
echo Generate the offline build planner from the repository root with
echo python -B checks/eight.py tables --headless eight_tables
echo python -B checks/eight_planner.py
exit /b 3
:gallery
if not exist "%GAME%\checks\ten\showcase.html" goto missinggallery
start "" "%GAME%\checks\ten\showcase.html"
exit /b %errorlevel%
:missinggallery
echo Open README.md for screenshots or generate the offline v10 gallery with checks/ten_gallery.py.
exit /b 3
:portable
rem Use the exact Chinese filename on both legacy and UTF-8 consoles.
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; $name=-join [char[]](0x63D0,0x706F,0x65C5,0x4EBA); $dir=Join-Path $env:GAME ('..\ForestRPG-Win64-10\release\'+$name+' 10'); $app=Join-Path $dir ($name+' 10.exe'); if(-not (Test-Path -LiteralPath $app -PathType Leaf)){exit 4}; Start-Process -FilePath $app -WorkingDirectory $dir -WindowStyle Normal"
if not errorlevel 1 exit /b 0
echo Extract Lantern-Traveler-10-Windows-x64.zip and start the game from the extracted folder.
exit /b 4
:missing
echo Open project.godot with Godot 4.7.2 or update the engine paths in this launcher.
if /i not "%~1"=="--prepare" pause
exit /b 2
:failed
echo Godot could not import ForestRPG. Review the output above.
if /i not "%~1"=="--prepare" pause
exit /b 1
