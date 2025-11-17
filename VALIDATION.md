# Business Agent Chat - Validation Checklist

Use this checklist to verify your Business Agent Chat installation and configuration.

## Pre-Deployment Validation

### ✓ File Structure Verification

Verify all required files exist:

```powershell
# Core application files
Test-Path agentchat.ps1          # ✓ Main application
Test-Path setup.ps1              # ✓ Auto-installer
Test-Path build.ps1              # ✓ Build script
Test-Path config.json            # ✓ Configuration file

# Documentation
Test-Path README.md              # ✓ Main documentation
Test-Path BUSINESS_USER_GUIDE.md # ✓ User guide
Test-Path IT_ADMIN_GUIDE.md      # ✓ Admin guide
Test-Path QUICK_START.md         # ✓ Quick start

# Batch launchers
Test-Path INSTALL.bat            # ✓ Easy installer
Test-Path RUN.bat                # ✓ Easy launcher
Test-Path BUILD.bat              # ✓ Easy build

# Scripts
Test-Path scripts/mcp-query.ps1  # ✓ MCP query tool

# Agent configuration
Test-Path .github/agents/        # ✓ Agent definitions
Test-Path .github/instructions/  # ✓ Agent instructions

# Other files
Test-Path .gitignore             # ✓ Git ignore rules
```

### ✓ Configuration Validation

```powershell
# Load and validate config
$config = Get-Content config.json -Raw | ConvertFrom-Json

# Check required fields
$config.mcp.mode                 # Should be "mock" or "real"
$config.agent.name               # Should match your agent name
$config.ui.window_width          # Should be a number (800)
$config.updates.auto_update      # Should be true or false
```

### ✓ PowerShell Syntax Validation

```powershell
# Verify no syntax errors
pwsh -NoProfile -Command "& { . .\agentchat.ps1; exit 0 }" -Syntax
pwsh -NoProfile -Command "& { . .\setup.ps1; exit 0 }" -Syntax
pwsh -NoProfile -Command "& { . .\build.ps1; exit 0 }" -Syntax
pwsh -NoProfile -Command "& { . .\scripts\mcp-query.ps1; exit 0 }" -Syntax
```

## Installation Validation

### ✓ Prerequisites Check

```powershell
# PowerShell 7
$ps7Version = pwsh --version
Write-Host "PowerShell 7: $ps7Version"  # Should be 7.0 or higher

# GitHub CLI
$ghVersion = gh --version
Write-Host "GitHub CLI: $ghVersion"     # Should be 2.0 or higher

# Git
$gitVersion = git --version
Write-Host "Git: $gitVersion"           # Should be 2.30 or higher

# GitHub authentication
gh auth status                           # Should show "Logged in"

# Copilot extension
gh extension list | Select-String copilot  # Should show gh-copilot
```

### ✓ Auto-Installer Test

```powershell
# Run installer in test mode
.\setup.ps1 -Verbose

# Verify it completed without errors
# Check for success messages
```

### ✓ Directory Creation

```powershell
# Verify logs directory was created
Test-Path logs                   # Should be $true

# Verify it's writable
New-Item -Path logs/test.txt -Force
Remove-Item logs/test.txt        # Should succeed
```

## Application Validation

### ✓ Configuration Loading

```powershell
# Test config loading (check logs/app.log after running)
pwsh -File agentchat.ps1
# Close the app immediately
# Check logs/app.log for "Configuration loaded" message
```

### ✓ MCP Query Script Test

```powershell
# Test in mock mode
.\scripts\mcp-query.ps1 -Report sales -Period today
# Should display mock sales data

.\scripts\mcp-query.ps1 -Inventory "TEST-123"
# Should display mock inventory

.\scripts\mcp-query.ps1 -Customer "CUST-456"
# Should display mock customer data

# If using real mode:
# Edit config.json: "mode": "real"
# Test with real queries
.\scripts\mcp-query.ps1 -Report sales -Period today
# Should connect to real MCP server
```

### ✓ Agent Configuration Test

```powershell
# Verify agent file exists and is valid
$agentFile = ".github/agents/myagent.agent.md"
Test-Path $agentFile             # Should be $true

# Test agent directly with gh CLI
gh copilot chat --agent myagent -p "Hello, can you hear me?"
# Should get a response from the agent
```

### ✓ Git Auto-Update Test

```powershell
# If in a git repo:
git status                       # Should show clean working tree

# Test git operations
git fetch                        # Should succeed
git status                       # Should show if behind remote

# Launch app and check status bar
# Should see "Checking for updates..." then "Ready"
```

### ✓ Chat History Test

```powershell
# Run app, send a test message, close app
# Then verify chat history was saved

$latestChat = Get-ChildItem logs/chat_*.txt |
              Sort-Object LastWriteTime -Descending |
              Select-Object -First 1

if ($latestChat) {
    Write-Host "✓ Chat history saved: $($latestChat.Name)"
    Get-Content $latestChat
} else {
    Write-Host "✗ No chat history found"
}
```

### ✓ Logging Test

```powershell
# Run app briefly and check logs
Test-Path logs/app.log           # Should be $true

# View recent logs
Get-Content logs/app.log -Tail 20

# Look for:
# - "Starting Business Agent Chat application..."
# - "Configuration loaded"
# - "Application UI loaded successfully"
```

## Build Validation

### ✓ PS2EXE Module

```powershell
# Check if PS2EXE is installed
Get-Module -ListAvailable PS2EXE

# If not, install it
Install-Module PS2EXE -Scope CurrentUser -Force
```

### ✓ Build Process

```powershell
# Run the build
.\build.ps1 -Force

# Verify executable was created
Test-Path BusinessAgentChat.exe  # Should be $true

# Check file size (should be ~10-20 MB)
$exeSize = (Get-Item BusinessAgentChat.exe).Length / 1MB
Write-Host "Executable size: $([Math]::Round($exeSize, 2)) MB"

# Verify it's a valid PE file
$header = Get-Content BusinessAgentChat.exe -Encoding Byte -TotalCount 2
if ($header[0] -eq 0x4D -and $header[1] -eq 0x5A) {
    Write-Host "✓ Valid Windows executable"
} else {
    Write-Host "✗ Invalid executable format"
}
```

### ✓ Desktop Shortcut

```powershell
# Check if shortcut was created
$desktopPath = [Environment]::GetFolderPath("Desktop")
$shortcutPath = Join-Path $desktopPath "Business Agent Chat.lnk"
Test-Path $shortcutPath          # Should be $true
```

### ✓ Executable Launch Test

```powershell
# Launch the executable (will open GUI)
Start-Process BusinessAgentChat.exe

# Verify it launches without errors
# Check that:
# 1. Window appears
# 2. No error messages
# 3. Status bar shows "Ready"
# 4. Welcome message appears

# Close the app and check logs
Get-Content logs/app.log -Tail 10
```

## Integration Validation

### ✓ GitHub Copilot Integration

```powershell
# Test Copilot chat manually
gh copilot chat --agent myagent

# Type a test message:
# "What can you help me with?"

# Verify you get a response
# Exit with Ctrl+C
```

### ✓ End-to-End User Flow

1. **Installation**
   - [ ] Run INSTALL.bat
   - [ ] All prerequisites installed
   - [ ] No errors shown

2. **First Launch**
   - [ ] Double-click desktop shortcut
   - [ ] App launches successfully
   - [ ] Welcome message appears
   - [ ] Status bar shows "Ready"

3. **Send Message**
   - [ ] Type: "Show me today's sales report"
   - [ ] Press Ctrl+Enter
   - [ ] Status changes to "Agent is thinking..."
   - [ ] Response appears
   - [ ] Status returns to "Ready"

4. **Chat History**
   - [ ] Close the app
   - [ ] Check logs folder
   - [ ] Find chat_*.txt file
   - [ ] Open and verify conversation was saved

5. **Restart**
   - [ ] Launch app again
   - [ ] New session starts
   - [ ] Old history preserved
   - [ ] Can send new messages

## Security Validation

### ✓ File Permissions

```powershell
# Check that config.json is not world-writable
$acl = Get-Acl config.json
# Review permissions - should be restricted to admins

# Check logs folder permissions
$acl = Get-Acl logs
# Should allow user writes for chat history
```

### ✓ Network Connectivity

```powershell
# Test GitHub connectivity
Test-NetConnection api.github.com -Port 443

# Test MCP server (if using real mode)
Test-NetConnection mcp.internal.acme.local -Port 443

# Test with actual request
Invoke-RestMethod -Uri "https://api.github.com" -Method Get
```

### ✓ Authentication

```powershell
# Verify GitHub auth token exists and is valid
gh auth status

# Test Copilot access
gh copilot explain "print hello world"

# Should return a response
```

## Performance Validation

### ✓ Startup Time

```powershell
# Measure startup time
Measure-Command {
    $proc = Start-Process BusinessAgentChat.exe -PassThru
    Start-Sleep -Seconds 3
    $proc.Kill()
}

# Should be under 5 seconds
```

### ✓ Response Time

Launch the app and send a test message:
- Simple query: Should respond in 2-5 seconds
- Complex query: Should respond in 5-15 seconds
- Timeout: Should fail after 60 seconds (configurable)

### ✓ Resource Usage

```powershell
# Monitor while app is running
$proc = Get-Process BusinessAgentChat -ErrorAction SilentlyContinue
if ($proc) {
    [PSCustomObject]@{
        CPU = $proc.CPU
        WorkingSet = "$([Math]::Round($proc.WorkingSet / 1MB, 2)) MB"
        Handles = $proc.Handles
    }
}

# Should be under 200 MB memory usage
```

## Documentation Validation

### ✓ README Completeness

```powershell
# Check README has key sections
$readme = Get-Content README.md -Raw
$readme -match "Quick Start"     # ✓
$readme -match "Configuration"   # ✓
$readme -match "Troubleshooting" # ✓
$readme -match "Support"         # ✓
```

### ✓ Links Verification

All documentation cross-references should work:
- [ ] README.md links to BUSINESS_USER_GUIDE.md
- [ ] README.md links to IT_ADMIN_GUIDE.md
- [ ] QUICK_START.md links work
- [ ] All relative paths are correct

## Deployment Readiness Checklist

Before deploying to users:

- [ ] All files present and validated
- [ ] Configuration tested in target environment
- [ ] MCP server integration tested (if using real mode)
- [ ] Agent responds correctly to test queries
- [ ] Chat history saves properly
- [ ] Logs are created and readable
- [ ] Executable builds successfully
- [ ] Desktop shortcut works
- [ ] Documentation is complete and accurate
- [ ] Security review completed
- [ ] Network connectivity verified
- [ ] User acceptance testing completed
- [ ] Support procedures documented
- [ ] Rollback plan prepared

## Post-Deployment Validation

After deploying to users:

```powershell
# Monitor logs for errors
Get-ChildItem logs/app.log |
    ForEach-Object { Get-Content $_ | Select-String "ERROR" }

# Check chat history growth
Get-ChildItem logs/chat_*.txt |
    Group-Object { $_.LastWriteTime.Date } |
    Select-Object Name, Count

# Monitor for issues
# - Failed authentications
# - MCP connection errors
# - Timeout issues
# - User complaints
```

## Automated Validation Script

```powershell
# Run all validations automatically
function Test-BusinessAgentInstallation {
    $results = @()

    # File existence
    $files = @(
        "agentchat.ps1", "setup.ps1", "build.ps1", "config.json",
        "README.md", "BUSINESS_USER_GUIDE.md", "IT_ADMIN_GUIDE.md",
        "scripts/mcp-query.ps1", ".github/agents/myagent.agent.md"
    )

    foreach ($file in $files) {
        $exists = Test-Path $file
        $results += [PSCustomObject]@{
            Test = "File: $file"
            Result = if ($exists) { "PASS" } else { "FAIL" }
        }
    }

    # Prerequisites
    try {
        $null = pwsh --version
        $results += [PSCustomObject]@{ Test = "PowerShell 7"; Result = "PASS" }
    } catch {
        $results += [PSCustomObject]@{ Test = "PowerShell 7"; Result = "FAIL" }
    }

    try {
        $null = gh --version
        $results += [PSCustomObject]@{ Test = "GitHub CLI"; Result = "PASS" }
    } catch {
        $results += [PSCustomObject]@{ Test = "GitHub CLI"; Result = "FAIL" }
    }

    # Configuration
    try {
        $null = Get-Content config.json | ConvertFrom-Json
        $results += [PSCustomObject]@{ Test = "Config JSON"; Result = "PASS" }
    } catch {
        $results += [PSCustomObject]@{ Test = "Config JSON"; Result = "FAIL" }
    }

    # Display results
    $results | Format-Table -AutoSize

    # Summary
    $passed = ($results | Where-Object Result -eq "PASS").Count
    $total = $results.Count
    Write-Host "`nValidation Summary: $passed/$total passed" -ForegroundColor $(if ($passed -eq $total) { "Green" } else { "Yellow" })
}

# Run the validation
Test-BusinessAgentInstallation
```

---

## Troubleshooting Failed Validations

### If file checks fail:
- Ensure you're in the correct directory
- Re-clone or re-copy the application files

### If prerequisites fail:
- Run `INSTALL.bat` or `setup.ps1`
- Check internet connectivity
- Verify admin rights

### If config validation fails:
- Check JSON syntax: https://jsonlint.com
- Ensure all required fields are present
- Compare with config.json.example (if exists)

### If agent tests fail:
- Verify GitHub Copilot license is active
- Check agent file syntax
- Test `gh copilot` command manually

### If build fails:
- Install PS2EXE: `Install-Module PS2EXE`
- Check PowerShell syntax in source files
- Review build error messages

---

**Document Version**: 1.0.0
**Last Updated**: 2025-11-16
