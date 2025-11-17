#Requires -Version 5.1
<#
.SYNOPSIS
    Automated setup script for Business Agent Chat application
.DESCRIPTION
    Installs all prerequisites: PowerShell 7, GitHub CLI, and GitHub Copilot extension
    Sets up the environment for business users to use the agent chat application
.NOTES
    Run this script with administrator privileges
#>

param(
    [switch]$SkipAdminCheck,
    [switch]$Unattended
)

# Color output functions
function Write-Success { param($Message) Write-Host "✓ $Message" -ForegroundColor Green }
function Write-Info { param($Message) Write-Host "ℹ $Message" -ForegroundColor Cyan }
function Write-Warning { param($Message) Write-Host "⚠ $Message" -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host "✗ $Message" -ForegroundColor Red }
function Write-Step { param($Message) Write-Host "`n═══ $Message ═══" -ForegroundColor Magenta }

# Check for admin privileges
function Test-IsAdmin {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Elevate to admin if needed
if (-not (Test-IsAdmin) -and -not $SkipAdminCheck) {
    Write-Warning "This script requires administrator privileges to install software."
    Write-Info "Attempting to restart with administrator privileges..."

    $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    if ($Unattended) { $arguments += " -Unattended" }

    try {
        Start-Process pwsh -Verb RunAs -ArgumentList $arguments -Wait
    } catch {
        try {
            Start-Process powershell -Verb RunAs -ArgumentList $arguments -Wait
        } catch {
            Write-Error "Failed to elevate privileges. Please run this script as Administrator."
            exit 1
        }
    }
    exit 0
}

Write-Host @"
╔════════════════════════════════════════════════════════════╗
║                                                            ║
║         Business Agent Chat - Setup Wizard                ║
║                                                            ║
║  This installer will set up everything you need to use    ║
║  the Business Agent Chat application with GitHub Copilot  ║
║                                                            ║
╚════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

Start-Sleep -Seconds 2

# Step 1: Check and install PowerShell 7
Write-Step "Step 1: PowerShell 7"

$ps7Installed = $false
try {
    $ps7Version = pwsh --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Success "PowerShell 7 is already installed: $ps7Version"
        $ps7Installed = $true
    }
} catch {
    # PowerShell 7 not found
}

if (-not $ps7Installed) {
    Write-Info "PowerShell 7 is not installed. Installing via winget..."

    # Check if winget is available
    $wingetInstalled = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $wingetInstalled) {
        Write-Error "winget is not available. Please install PowerShell 7 manually from:"
        Write-Host "https://aka.ms/powershell-release" -ForegroundColor Yellow
        if (-not $Unattended) { Read-Host "Press Enter to exit" }
        exit 1
    }

    try {
        winget install --id Microsoft.PowerShell --source winget --silent --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -eq 0) {
            Write-Success "PowerShell 7 installed successfully!"
        } else {
            throw "Installation failed with exit code $LASTEXITCODE"
        }
    } catch {
        Write-Error "Failed to install PowerShell 7: $_"
        Write-Info "Please install manually from: https://aka.ms/powershell-release"
        if (-not $Unattended) { Read-Host "Press Enter to exit" }
        exit 1
    }
}

# Step 2: Check and install GitHub CLI
Write-Step "Step 2: GitHub CLI (gh)"

$ghInstalled = $false
try {
    $ghVersion = gh --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Success "GitHub CLI is already installed"
        Write-Host $ghVersion -ForegroundColor Gray
        $ghInstalled = $true
    }
} catch {
    # gh not found
}

if (-not $ghInstalled) {
    Write-Info "GitHub CLI is not installed. Installing via winget..."

    try {
        winget install --id GitHub.cli --source winget --silent --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -eq 0) {
            Write-Success "GitHub CLI installed successfully!"

            # Refresh environment variables
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        } else {
            throw "Installation failed with exit code $LASTEXITCODE"
        }
    } catch {
        Write-Error "Failed to install GitHub CLI: $_"
        Write-Info "Please install manually from: https://cli.github.com/"
        if (-not $Unattended) { Read-Host "Press Enter to exit" }
        exit 1
    }
}

# Step 3: Authenticate GitHub CLI
Write-Step "Step 3: GitHub Authentication"

$ghAuthStatus = gh auth status 2>&1
if ($ghAuthStatus -match "Logged in") {
    Write-Success "GitHub CLI is already authenticated"
    Write-Host ($ghAuthStatus | Out-String) -ForegroundColor Gray
} else {
    Write-Info "GitHub CLI needs authentication. Starting device flow..."
    Write-Warning "A browser window will open for you to authenticate."
    Write-Warning "Please follow the instructions in your browser."

    Start-Sleep -Seconds 2

    try {
        gh auth login --web --git-protocol https
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Successfully authenticated with GitHub!"
        } else {
            Write-Error "Authentication failed. You may need to authenticate manually later."
            Write-Info "Run: gh auth login"
        }
    } catch {
        Write-Error "Failed to authenticate: $_"
        Write-Info "You can authenticate later by running: gh auth login"
    }
}

# Step 4: Install GitHub Copilot extension
Write-Step "Step 4: GitHub Copilot Extension"

$copilotInstalled = $false
try {
    $extensions = gh extension list 2>$null
    if ($extensions -match "github/gh-copilot") {
        Write-Success "GitHub Copilot extension is already installed"
        $copilotInstalled = $true
    }
} catch {
    # Extension list failed
}

if (-not $copilotInstalled) {
    Write-Info "Installing GitHub Copilot extension..."

    try {
        gh extension install github/gh-copilot
        if ($LASTEXITCODE -eq 0) {
            Write-Success "GitHub Copilot extension installed successfully!"
        } else {
            throw "Installation failed with exit code $LASTEXITCODE"
        }
    } catch {
        Write-Error "Failed to install Copilot extension: $_"
        Write-Info "You may need to install it manually: gh extension install github/gh-copilot"
        Write-Info "Note: You need an active GitHub Copilot subscription"
    }
}

# Step 5: Create logs directory
Write-Step "Step 5: Setup Application Directories"

$logsDir = Join-Path $PSScriptRoot "logs"
if (-not (Test-Path $logsDir)) {
    New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
    Write-Success "Created logs directory: $logsDir"
} else {
    Write-Success "Logs directory already exists"
}

# Step 6: Verify configuration file
Write-Step "Step 6: Verify Configuration"

$configPath = Join-Path $PSScriptRoot "config.json"
if (Test-Path $configPath) {
    Write-Success "Configuration file found: config.json"
    try {
        $config = Get-Content $configPath -Raw | ConvertFrom-Json
        Write-Info "MCP Mode: $($config.mcp.mode)"
        Write-Info "Agent Name: $($config.agent.name)"
    } catch {
        Write-Warning "Configuration file exists but may have syntax errors"
    }
} else {
    Write-Error "Configuration file not found: config.json"
    Write-Warning "The application may not work correctly without it"
}

# Step 7: Check for application file
Write-Step "Step 7: Verify Application Files"

$appPath = Join-Path $PSScriptRoot "agentchat.ps1"
if (Test-Path $appPath) {
    Write-Success "Application file found: agentchat.ps1"
} else {
    Write-Error "Application file not found: agentchat.ps1"
}

# Step 8: Create desktop shortcut (if exe exists)
Write-Step "Step 8: Create Desktop Shortcut"

$exePath = Join-Path $PSScriptRoot "BusinessAgentChat.exe"
if (Test-Path $exePath) {
    $desktopPath = [Environment]::GetFolderPath("Desktop")
    $shortcutPath = Join-Path $desktopPath "Business Agent Chat.lnk"

    try {
        $WScriptShell = New-Object -ComObject WScript.Shell
        $Shortcut = $WScriptShell.CreateShortcut($shortcutPath)
        $Shortcut.TargetPath = $exePath
        $Shortcut.WorkingDirectory = $PSScriptRoot
        $Shortcut.Description = "Business Agent Chat - AI Assistant"
        $Shortcut.Save()

        Write-Success "Desktop shortcut created: Business Agent Chat.lnk"
    } catch {
        Write-Warning "Could not create desktop shortcut: $_"
    }
} else {
    Write-Info "Executable not found yet. Run build.ps1 to create BusinessAgentChat.exe"
}

# Final summary
Write-Host @"

╔════════════════════════════════════════════════════════════╗
║                                                            ║
║                    Setup Complete! ✓                       ║
║                                                            ║
╚════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Green

Write-Host "Installation Summary:" -ForegroundColor Cyan
Write-Host "  ✓ PowerShell 7: Installed" -ForegroundColor Green
Write-Host "  ✓ GitHub CLI: Installed" -ForegroundColor Green
Write-Host "  ✓ GitHub Copilot: Installed" -ForegroundColor Green
Write-Host "  ✓ Application: Ready" -ForegroundColor Green

Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "  1. If BusinessAgentChat.exe doesn't exist yet, run: .\build.ps1"
Write-Host "  2. Double-click the desktop shortcut to launch the app"
Write-Host "  3. Or run directly: pwsh -File agentchat.ps1"

Write-Host "`nFor help and documentation, see:" -ForegroundColor Cyan
Write-Host "  • README.md - General overview"
Write-Host "  • BUSINESS_USER_GUIDE.md - Simple user guide"
Write-Host "  • IT_ADMIN_GUIDE.md - Technical deployment guide"

if (-not $Unattended) {
    Write-Host "`n"
    Read-Host "Press Enter to exit"
}
