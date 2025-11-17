@echo off
REM Business Agent Chat - Quick Launcher
REM Double-click this file to launch the application

REM Check if .exe exists
if exist "%~dp0BusinessAgentChat.exe" (
    echo Launching Business Agent Chat...
    start "" "%~dp0BusinessAgentChat.exe"
    exit
)

REM If no .exe, try running the PowerShell script directly
echo Executable not found. Launching PowerShell version...

REM Check if PowerShell 7 is available
where pwsh >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    pwsh -ExecutionPolicy Bypass -File "%~dp0agentchat.ps1"
) else (
    echo.
    echo ERROR: PowerShell 7 not found.
    echo.
    echo Please run INSTALL.bat first to install prerequisites.
    echo.
    pause
    exit /b 1
)
