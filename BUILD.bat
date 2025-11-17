@echo off
REM Business Agent Chat - Build Script Launcher
REM For IT administrators to build the executable

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                                                            ║
echo ║      Business Agent Chat - Build Executable               ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo This will compile agentchat.ps1 to BusinessAgentChat.exe
echo.

REM Check if PowerShell 7 is available
where pwsh >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: PowerShell 7 is required for building.
    echo Please run INSTALL.bat first.
    echo.
    pause
    exit /b 1
)

echo Building executable...
echo.
pwsh -ExecutionPolicy Bypass -File "%~dp0build.ps1" %*

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✓ Build completed successfully!
    echo.
) else (
    echo.
    echo ✗ Build failed. Check error messages above.
    echo.
)

pause
