@echo off
REM Business Agent Chat - Easy Installer
REM Double-click this file to install all prerequisites

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                                                            ║
echo ║      Business Agent Chat - Easy Installer                 ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo This will install:
echo   - PowerShell 7
echo   - GitHub CLI
echo   - GitHub Copilot extension
echo.
echo Installation may take 5-10 minutes.
echo.
pause

REM Check if PowerShell 7 is available
where pwsh >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Using PowerShell 7...
    pwsh -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
) else (
    echo PowerShell 7 not found. Using Windows PowerShell...
    echo Note: The installer will upgrade you to PowerShell 7.
    powershell -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
)

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✓ Installation completed successfully!
    echo.
    echo You can now launch the app by double-clicking:
    echo   - The desktop shortcut "Business Agent Chat"
    echo   - Or RUN.bat in this folder
    echo.
) else (
    echo.
    echo ✗ Installation encountered errors.
    echo Please contact IT support for assistance.
    echo.
)

pause
