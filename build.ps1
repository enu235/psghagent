#Requires -Version 5.1
<#
.SYNOPSIS
    Build script for Business Agent Chat application
.DESCRIPTION
    Compiles agentchat.ps1 to BusinessAgentChat.exe using PS2EXE
    Creates a standalone executable that business users can double-click
.NOTES
    Requires PS2EXE module: Install-Module PS2EXE -Scope CurrentUser
#>

param(
    [string]$OutputName = "BusinessAgentChat.exe",
    [string]$Version = "1.0.0.0",
    [switch]$Force
)

# Color output functions
function Write-Success { param($Message) Write-Host "✓ $Message" -ForegroundColor Green }
function Write-Info { param($Message) Write-Host "ℹ $Message" -ForegroundColor Cyan }
function Write-Warning { param($Message) Write-Host "⚠ $Message" -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host "✗ $Message" -ForegroundColor Red }
function Write-Step { param($Message) Write-Host "`n═══ $Message ═══" -ForegroundColor Magenta }

Write-Host @"
╔════════════════════════════════════════════════════════════╗
║                                                            ║
║      Business Agent Chat - Build Script                   ║
║                                                            ║
╚════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

# Step 1: Check for PS2EXE module
Write-Step "Step 1: Checking Prerequisites"

$ps2exeInstalled = Get-Module -ListAvailable -Name PS2EXE
if (-not $ps2exeInstalled) {
    Write-Warning "PS2EXE module not found"
    Write-Info "Installing PS2EXE module..."

    try {
        Install-Module PS2EXE -Scope CurrentUser -Force -AllowClobber
        Write-Success "PS2EXE module installed successfully"
    } catch {
        Write-Error "Failed to install PS2EXE: $_"
        Write-Info "Please install manually: Install-Module PS2EXE -Scope CurrentUser"
        exit 1
    }
}

# Import the module
try {
    Import-Module PS2EXE -ErrorAction Stop
    Write-Success "PS2EXE module loaded"
} catch {
    Write-Error "Failed to import PS2EXE: $_"
    exit 1
}

# Step 2: Verify source file
Write-Step "Step 2: Verifying Source Files"

$scriptPath = Join-Path $PSScriptRoot "agentchat.ps1"
if (-not (Test-Path $scriptPath)) {
    Write-Error "Source file not found: agentchat.ps1"
    exit 1
}
Write-Success "Found source file: agentchat.ps1"

# Check for icon file
$iconPath = Join-Path $PSScriptRoot "app-icon.ico"
$hasIcon = Test-Path $iconPath
if ($hasIcon) {
    Write-Success "Found icon file: app-icon.ico"
} else {
    Write-Info "No icon file found (app-icon.ico) - using default"
}

# Step 3: Check for existing output
Write-Step "Step 3: Checking Output"

$outputPath = Join-Path $PSScriptRoot $OutputName
if (Test-Path $outputPath) {
    if ($Force) {
        Write-Warning "Overwriting existing file: $OutputName"
        Remove-Item $outputPath -Force
    } else {
        Write-Warning "Output file already exists: $OutputName"
        $response = Read-Host "Overwrite? (y/n)"
        if ($response -ne 'y' -and $response -ne 'Y') {
            Write-Info "Build cancelled"
            exit 0
        }
        Remove-Item $outputPath -Force
    }
}

# Step 4: Build the executable
Write-Step "Step 4: Building Executable"

Write-Info "Compiling PowerShell script to executable..."
Write-Info "This may take 30-60 seconds..."

try {
    $buildParams = @{
        InputFile = $scriptPath
        OutputFile = $outputPath
        NoConsole = $true
        NoError = $false
        NoOutput = $false
        STA = $true
        RequireAdmin = $false
        Title = "Business Agent Chat"
        Description = "AI-powered business assistant using GitHub Copilot"
        Company = "Acme Corporation"
        Product = "Business Agent Chat"
        Copyright = "Copyright (c) 2025 Acme Corporation"
        Version = $Version
        Verbose = $false
    }

    # Add icon if available
    if ($hasIcon) {
        $buildParams.IconFile = $iconPath
    }

    Invoke-PS2EXE @buildParams

    if (Test-Path $outputPath) {
        Write-Success "Executable created successfully!"

        # Get file size
        $fileSize = (Get-Item $outputPath).Length
        $fileSizeMB = [Math]::Round($fileSize / 1MB, 2)

        Write-Info "Output: $outputPath"
        Write-Info "Size: $fileSizeMB MB"
    } else {
        throw "Build completed but output file not found"
    }

} catch {
    Write-Error "Build failed: $_"
    Write-Info "Check that agentchat.ps1 has no syntax errors:"
    Write-Info "  pwsh -File agentchat.ps1"
    exit 1
}

# Step 5: Create desktop shortcut
Write-Step "Step 5: Creating Desktop Shortcut"

try {
    $desktopPath = [Environment]::GetFolderPath("Desktop")
    $shortcutPath = Join-Path $desktopPath "Business Agent Chat.lnk"

    $WScriptShell = New-Object -ComObject WScript.Shell
    $Shortcut = $WScriptShell.CreateShortcut($shortcutPath)
    $Shortcut.TargetPath = $outputPath
    $Shortcut.WorkingDirectory = $PSScriptRoot
    $Shortcut.Description = "Business Agent Chat - AI Assistant"
    $Shortcut.Save()

    Write-Success "Desktop shortcut created"
} catch {
    Write-Warning "Could not create desktop shortcut: $_"
    Write-Info "You can create it manually or run setup.ps1"
}

# Step 6: Verify the build
Write-Step "Step 6: Verifying Build"

Write-Info "Running basic verification..."

# Check if file is a valid PE executable
$fileHeader = Get-Content $outputPath -Encoding Byte -TotalCount 2
if ($fileHeader[0] -eq 0x4D -and $fileHeader[1] -eq 0x5A) {
    Write-Success "Valid Windows executable (PE format)"
} else {
    Write-Warning "File may not be a valid executable"
}

# Test execution (won't show GUI in background, but will validate it loads)
Write-Info "Testing executable launch..."
try {
    $testProcess = Start-Process -FilePath $outputPath -PassThru -WindowStyle Hidden -ErrorAction Stop
    Start-Sleep -Seconds 2

    if (-not $testProcess.HasExited) {
        Write-Success "Executable launched successfully"
        $testProcess.Kill()
        Write-Info "Test process terminated"
    } else {
        Write-Warning "Executable started but exited immediately (exit code: $($testProcess.ExitCode))"
        Write-Info "This may be normal for GUI apps - test by double-clicking"
    }
} catch {
    Write-Warning "Could not test launch: $_"
    Write-Info "This is often normal - try running the .exe manually"
}

# Final summary
Write-Host @"

╔════════════════════════════════════════════════════════════╗
║                                                            ║
║                   Build Complete! ✓                        ║
║                                                            ║
╚════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Green

Write-Host "Build Summary:" -ForegroundColor Cyan
Write-Host "  ✓ Executable: $OutputName" -ForegroundColor Green
Write-Host "  ✓ Location: $PSScriptRoot" -ForegroundColor Green
Write-Host "  ✓ Size: $fileSizeMB MB" -ForegroundColor Green
Write-Host "  ✓ Version: $Version" -ForegroundColor Green

if ($hasIcon) {
    Write-Host "  ✓ Icon: Included" -ForegroundColor Green
} else {
    Write-Host "  ℹ Icon: Using default (add app-icon.ico for custom icon)" -ForegroundColor Yellow
}

Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "  1. Test the executable: Double-click $OutputName"
Write-Host "  2. Run the installer: .\setup.ps1 (if not done already)"
Write-Host "  3. Or launch directly from desktop shortcut"

Write-Host "`nDeployment:" -ForegroundColor Cyan
Write-Host "  • Copy $OutputName to network share or distribution folder"
Write-Host "  • Include config.json and .github folder"
Write-Host "  • Users should run setup.ps1 on first use"
Write-Host "  • See IT_ADMIN_GUIDE.md for mass deployment options"

Write-Host "`nTroubleshooting:" -ForegroundColor Cyan
Write-Host "  • If .exe won't run, check Windows Defender/antivirus exclusions"
Write-Host "  • Ensure PowerShell 7 is installed on target machines"
Write-Host "  • Users may need to run setup.ps1 to install dependencies"

Write-Host "`n"
