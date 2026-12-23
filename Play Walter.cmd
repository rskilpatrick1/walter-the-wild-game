@echo off
setlocal
where.exe godot.exe >nul 2>&1
if errorlevel 1 (
    echo Open project.godot in Godot 4.7 and press F5 to play.
    pause
    exit /b 1
)
start "" godot.exe --path "%~dp0."
