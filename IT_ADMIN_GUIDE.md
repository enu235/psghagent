# Business Agent Chat - IT Administrator Guide

> Technical Documentation for Deployment and Maintenance

## Table of Contents

1. [System Architecture](#system-architecture)
2. [Prerequisites](#prerequisites)
3. [Installation & Deployment](#installation--deployment)
4. [Configuration](#configuration)
5. [Building the Executable](#building-the-executable)
6. [MCP Server Integration](#mcp-server-integration)
7. [Agent Configuration](#agent-configuration)
8. [Security Considerations](#security-considerations)
9. [Troubleshooting](#troubleshooting)
10. [Maintenance](#maintenance)

## System Architecture

### Components

```
┌─────────────────────────────────────────────────────┐
│                   Business User                      │
└──────────────────┬──────────────────────────────────┘
                   │
         ┌─────────▼─────────┐
         │  agentchat.ps1    │  Windows Forms GUI
         │  (PowerShell 7)   │
         └─────────┬─────────┘
                   │
      ┌────────────┼────────────┐
      │            │            │
  ┌───▼───┐  ┌────▼────┐  ┌───▼────┐
  │  Git  │  │ gh CLI  │  │ Config │
  │Update │  │ Copilot │  │ .json  │
  └───────┘  └────┬────┘  └────────┘
                  │
        ┌─────────┼──────────┐
        │                    │
   ┌────▼─────┐      ┌──────▼──────┐
   │  GitHub  │      │ MCP Scripts │
   │  Copilot │      │ (Optional)  │
   │   AI     │      └──────┬──────┘
   └──────────┘             │
                    ┌───────▼───────┐
                    │  MCP Server   │
                    │  (Internal)   │
                    └───────────────┘
```

### Data Flow

1. User types question → Windows Forms GUI
2. GUI → PowerShell subprocess → `gh copilot chat`
3. GitHub CLI → GitHub Copilot API
4. Agent may invoke MCP scripts → Internal MCP server
5. Response → GUI → User

### Technology Stack

- **UI Framework**: .NET Windows Forms (via PowerShell)
- **Runtime**: PowerShell 7.x
- **AI Backend**: GitHub Copilot API
- **CLI Tool**: GitHub CLI (`gh`)
- **Version Control**: Git (for auto-updates)
- **Data Access**: MCP REST API (Windows SSO)
- **Packaging**: PS2EXE (PowerShell to .exe)

## Prerequisites

### Required Software

| Software | Minimum Version | Purpose | Installation |
|----------|----------------|---------|--------------|
| Windows | 10 (build 1809) or 11 | Operating System | N/A |
| PowerShell | 7.0+ | Runtime environment | `winget install Microsoft.PowerShell` |
| GitHub CLI | 2.0+ | Copilot integration | `winget install GitHub.cli` |
| Git | 2.30+ | Auto-updates | `winget install Git.Git` |

### Required Accounts & Licenses

- **GitHub Account**: For all users
- **GitHub Copilot License**: Individual or Business license
- **MCP Server Access**: Internal authentication (Windows SSO)
- **Repository Access**: If using git auto-update

### Network Requirements

- **Outbound HTTPS (443)**: To `api.github.com`, `copilot.github.com`
- **Internal Network**: Access to MCP server (if using real mode)
- **Git Protocol**: HTTPS access to repository (if using auto-update)

### Permissions

- **Users**: Standard user account (for running the app)
- **Installation**: Administrator rights (for setup.ps1)
- **File System**: Read/write to application directory and logs
- **Network**: Access to GitHub APIs and internal MCP server

## Installation & Deployment

### Method 1: Automated Installer (Recommended)

```powershell
# As Administrator
cd /path/to/psghagent
.\setup.ps1
```

The installer will:
1. Check for admin rights (elevate if needed)
2. Install PowerShell 7 (if missing)
3. Install GitHub CLI (if missing)
4. Authenticate GitHub CLI (device flow)
5. Install gh-copilot extension
6. Create logs directory
7. Verify configuration
8. Create desktop shortcut (if .exe exists)

### Method 2: Manual Installation

```powershell
# 1. Install PowerShell 7
winget install --id Microsoft.PowerShell --source winget

# 2. Install GitHub CLI
winget install --id GitHub.cli --source winget

# 3. Authenticate GitHub
gh auth login --web

# 4. Install Copilot extension
gh extension install github/gh-copilot

# 5. Clone repository (or copy files)
git clone <your-repo-url> C:\BusinessAgent

# 6. Create logs directory
New-Item -ItemType Directory -Path C:\BusinessAgent\logs -Force

# 7. Test the application
pwsh -File C:\BusinessAgent\agentchat.ps1
```

### Mass Deployment via GPO/SCCM

1. **Package the application**:
   ```powershell
   .\build.ps1  # Creates BusinessAgentChat.exe
   ```

2. **Create MSI installer** (optional):
   - Use tools like WiX Toolset or Advanced Installer
   - Include: BusinessAgentChat.exe, config.json, agent files
   - Run setup.ps1 as post-install script

3. **Deploy via GPO**:
   - Computer Configuration → Software Settings → Software Installation
   - Deploy to target OUs
   - Configure to run setup.ps1 with admin rights

4. **Deploy via SCCM**:
   - Create application package
   - Set detection method (check for BusinessAgentChat.exe)
   - Configure installation command: `pwsh -ExecutionPolicy Bypass -File setup.ps1 -Unattended`
   - Deploy to device collections

### Network Share Deployment

```powershell
# 1. Copy application to network share
Copy-Item -Path .\psghagent -Destination \\fileserver\apps\BusinessAgent -Recurse

# 2. Create startup script (GPO)
# Script: \\fileserver\scripts\install-business-agent.ps1
$source = "\\fileserver\apps\BusinessAgent"
$dest = "C:\Program Files\BusinessAgent"

if (-not (Test-Path "$dest\BusinessAgentChat.exe")) {
    Copy-Item $source $dest -Recurse -Force
    & "$dest\setup.ps1" -Unattended
}
```

## Configuration

### Configuration File: `config.json`

Full configuration reference:

```json
{
  "version": "1.0.0",

  "mcp": {
    "mode": "mock",                          // "mock" or "real"
    "server_url": "https://mcp.internal.acme.local",
    "use_windows_sso": true,                 // Use Windows credentials
    "timeout_seconds": 30                    // API timeout
  },

  "ui": {
    "theme": "dark",                         // "dark" or "light"
    "window_width": 800,                     // Default width in pixels
    "window_height": 700,                    // Default height in pixels
    "font_name": "Consolas",                 // Monospace font recommended
    "font_size": 10,                         // Font size in points
    "center_window": true                    // Center on screen at startup
  },

  "updates": {
    "auto_update": true,                     // Pull from git on startup
    "check_on_startup": true,                // Check for updates
    "git_remote": "origin",                  // Git remote name
    "git_branch": "main"                     // Git branch to track
  },

  "agent": {
    "name": "myagent",                       // Agent name (must match .github/agents/)
    "timeout_seconds": 60,                   // Agent response timeout
    "max_retries": 3                         // Retry failed requests
  },

  "chat_history": {
    "enabled": true,                         // Save chat sessions
    "save_location": "logs",                 // Relative path
    "max_history_files": 30,                 // Cleanup old files
    "include_timestamp": true                // Timestamp each message
  },

  "logging": {
    "enabled": true,                         // Enable application logging
    "level": "INFO",                         // INFO, WARNING, ERROR, DEBUG
    "log_file": "logs/app.log"              // Log file path
  }
}
```

### Environment-Specific Configurations

Create different configs for dev/test/prod:

```powershell
# Development
{
  "mcp": { "mode": "mock" },
  "updates": { "auto_update": false },
  "logging": { "level": "DEBUG" }
}

# Production
{
  "mcp": {
    "mode": "real",
    "server_url": "https://mcp.acme.local"
  },
  "updates": { "auto_update": true },
  "logging": { "level": "INFO" }
}
```

### Configuration Validation

Test configuration changes:

```powershell
# Validate JSON syntax
Get-Content config.json | ConvertFrom-Json

# Test MCP connectivity
.\scripts\mcp-query.ps1 -Report sales -Period today

# Test agent configuration
gh copilot chat --agent myagent -p "test message"
```

## Building the Executable

### Install PS2EXE

```powershell
Install-Module PS2EXE -Scope CurrentUser
Import-Module PS2EXE
```

### Build Process

The `build.ps1` script automates the build:

```powershell
.\build.ps1
```

Or manually:

```powershell
Invoke-PS2EXE `
    -inputFile ".\agentchat.ps1" `
    -outputFile ".\BusinessAgentChat.exe" `
    -title "Business Agent Chat" `
    -description "AI-powered business assistant" `
    -company "Acme Corporation" `
    -product "Business Agent Chat" `
    -copyright "Copyright (c) 2025 Acme Corp" `
    -version "1.0.0.0" `
    -requireAdmin $false `
    -noConsole $true `
    -noError $false `
    -noOutput $false `
    -sta $true
```

### Build Options

| Option | Value | Purpose |
|--------|-------|---------|
| `-requireAdmin` | `$false` | Run as standard user |
| `-noConsole` | `$true` | Hide console window |
| `-sta` | `$true` | Required for Windows Forms |
| `-noError` | `$false` | Show error messages |

### Icon Customization

To add a custom icon:

```powershell
# 1. Create or obtain app-icon.ico
# 2. Add to build command:
Invoke-PS2EXE ... -iconFile ".\app-icon.ico"
```

### Version Management

Update version in three places:
1. `config.json`: `version` field
2. `build.ps1`: `-version` parameter
3. `README.md`: Version History section

## MCP Server Integration

### Mock Mode (Default)

Mock mode returns simulated data - perfect for:
- Testing and development
- Demos and training
- Offline operation

Configure:
```json
{ "mcp": { "mode": "mock" } }
```

### Real Mode (Production)

Real mode connects to your internal MCP server:

```json
{
  "mcp": {
    "mode": "real",
    "server_url": "https://mcp.internal.acme.local",
    "use_windows_sso": true,
    "timeout_seconds": 30
  }
}
```

### API Endpoints

The MCP query script expects these endpoints:

| Endpoint | Method | Parameters | Purpose |
|----------|--------|------------|---------|
| `/api/reports/sales` | GET | `period` | Sales reports |
| `/api/inventory/check` | GET | `product` | Inventory status |
| `/api/customers/lookup` | GET | `id` | Customer information |

### Authentication

Windows SSO authentication:

```powershell
# The script uses Windows credentials automatically
Invoke-RestMethod -Uri $uri -UseDefaultCredentials
```

For other auth methods, modify `scripts/mcp-query.ps1`:

```powershell
# API Key authentication
$headers = @{
    "Authorization" = "Bearer $apiKey"
}
Invoke-RestMethod -Uri $uri -Headers $headers

# Basic authentication
$cred = Get-Credential
Invoke-RestMethod -Uri $uri -Credential $cred
```

### Testing MCP Connection

```powershell
# 1. Set to real mode in config.json
# 2. Test connectivity
Test-NetConnection mcp.internal.acme.local -Port 443

# 3. Test API endpoint
Invoke-RestMethod -Uri "https://mcp.internal.acme.local/api/reports/sales?period=today" -UseDefaultCredentials

# 4. Test via script
.\scripts\mcp-query.ps1 -Report sales -Period today
```

## Agent Configuration

### Agent Definition File

Location: `.github/agents/myagent.agent.md`

```markdown
# Business Data Assistant

Secure internal business agent for querying sales, inventory, and customer data.

## Capabilities

- Query sales reports via MCP server
- Check inventory levels
- Lookup customer information
- GitHub operations (issues, PRs)

## Available Tools

- `mcp-query.ps1`: Query internal MCP server
- `gh`: GitHub CLI for repo operations

## Security Rules

- Never expose credentials
- Cite company policies when relevant
- Format data as tables
- Confirm before destructive operations
```

### Agent Instructions

Location: `.github/instructions/agentinstructions.md`

Contains:
- Company context
- MCP server details
- Common workflows
- Security policies
- Data retention rules

### Testing Agents

```powershell
# Test agent directly
gh copilot chat --agent myagent -p "Show me today's sales"

# Test with specific instructions
gh copilot chat --agent myagent -p "Check inventory for PROD-123"
```

## Security Considerations

### Access Control

- **File Permissions**: Application folder should be read-only for standard users
- **Log Folder**: Write permissions required for chat history
- **Config File**: Restrict write access to administrators only

### Network Security

- **Firewall Rules**: Allow HTTPS outbound to github.com, copilot.github.com
- **Proxy Support**: Configure in GitHub CLI: `gh config set http_proxy http://proxy:8080`
- **SSL/TLS**: Ensure certificate validation is enabled

### Data Protection

- **Chat History**: Contains business data - ensure proper file permissions
- **Logging**: May contain sensitive queries - rotate and archive appropriately
- **Credentials**: Never store in config - use Windows SSO or secrets management

### Best Practices

1. **Principle of Least Privilege**: Users should only access data they're authorized for
2. **Audit Logging**: Enable logging and monitor for suspicious activity
3. **Regular Updates**: Keep PowerShell, GitHub CLI, and agents updated
4. **Secure Configuration**: Store config.json with restricted permissions
5. **Network Segmentation**: MCP server should be on internal network only

### Compliance

For regulated industries:

```powershell
# Enable audit logging
$config.logging.enabled = $true
$config.logging.level = "INFO"
$config.chat_history.enabled = $true

# Retention policy (keep 90 days)
$config.chat_history.max_history_files = 90

# Disable auto-update for change control
$config.updates.auto_update = $false
```

## Troubleshooting

### Common Issues

#### 1. "PowerShell 7 not found"

```powershell
# Check if installed
pwsh --version

# Install if missing
winget install Microsoft.PowerShell

# Verify installation
(Get-Command pwsh).Source
```

#### 2. "GitHub CLI not authenticated"

```powershell
# Check auth status
gh auth status

# Re-authenticate
gh auth login --web

# Verify token
gh auth token
```

#### 3. "Copilot extension not installed"

```powershell
# List extensions
gh extension list

# Install copilot
gh extension install github/gh-copilot

# Verify
gh copilot --help
```

#### 4. "Agent not found"

```powershell
# Check agent file exists
Test-Path .github/agents/myagent.agent.md

# Verify agent name in config
(Get-Content config.json | ConvertFrom-Json).agent.name

# Test agent directly
gh copilot chat --agent myagent -p "test"
```

#### 5. "MCP server connection failed"

```powershell
# Test network connectivity
Test-NetConnection mcp.internal.acme.local -Port 443

# Test with curl
curl https://mcp.internal.acme.local/api/reports/sales?period=today -UseDefaultCredentials

# Check config
(Get-Content config.json | ConvertFrom-Json).mcp

# Switch to mock mode for testing
# Edit config.json: "mode": "mock"
```

#### 6. "Auto-update fails"

```powershell
# Check git status
git status

# Test git fetch
git fetch

# Check remote configuration
git remote -v

# Disable auto-update if needed
# Edit config.json: "auto_update": false
```

### Diagnostic Commands

```powershell
# Full diagnostic report
@"
=== System Information ===
$(Get-ComputerInfo | Select-Object OsName, OsVersion)

=== PowerShell ===
$($PSVersionTable | Out-String)

=== GitHub CLI ===
$(gh --version 2>&1 | Out-String)
$(gh auth status 2>&1 | Out-String)
$(gh extension list 2>&1 | Out-String)

=== Git ===
$(git --version 2>&1 | Out-String)
$(git remote -v 2>&1 | Out-String)

=== Application ===
$(Test-Path agentchat.ps1)
$(Test-Path config.json)
$(Get-Content config.json | ConvertFrom-Json | ConvertTo-Json)

=== Logs ===
$(Get-Content logs/app.log -Tail 20 -ErrorAction SilentlyContinue | Out-String)
"@ | Out-File diagnostic-report.txt
```

### Log Analysis

```powershell
# View recent errors
Get-Content logs/app.log | Select-String "ERROR"

# View today's activity
Get-Content logs/app.log | Where-Object { $_ -match (Get-Date -Format "yyyy-MM-dd") }

# Count messages by level
Get-Content logs/app.log | ForEach-Object {
    if ($_ -match '\[(INFO|WARNING|ERROR|DEBUG)\]') { $Matches[1] }
} | Group-Object | Select-Object Name, Count
```

## Maintenance

### Regular Tasks

#### Daily
- Monitor logs for errors
- Check disk space (logs folder)

#### Weekly
- Review chat history for usage patterns
- Check for GitHub CLI updates: `gh extension upgrade gh-copilot`

#### Monthly
- Update PowerShell 7: `winget upgrade Microsoft.PowerShell`
- Update GitHub CLI: `winget upgrade GitHub.cli`
- Review and update agent configurations
- Clean up old logs (if not auto-cleaned)

### Update Procedures

#### Application Update

```powershell
# If using git auto-update (users see this automatically)
git pull

# If deploying manually
# 1. Test in dev environment
# 2. Update version in config.json
# 3. Rebuild exe: .\build.ps1
# 4. Deploy to network share or SCCM
```

#### Agent Configuration Update

```powershell
# 1. Edit .github/agents/myagent.agent.md
# 2. Test changes
gh copilot chat --agent myagent -p "test query"

# 3. Commit and push
git add .github/agents/myagent.agent.md
git commit -m "Update agent configuration"
git push

# 4. Users get update automatically on next launch
```

#### Configuration Update

```powershell
# 1. Test config changes in dev
# 2. Validate JSON
Get-Content config.json | ConvertFrom-Json

# 3. Deploy via GPO or manually
Copy-Item config.json \\fileserver\apps\BusinessAgent\

# 4. Notify users to restart app
```

### Backup Strategy

```powershell
# Backup script (run daily)
$backupPath = "\\fileserver\backups\BusinessAgent\$(Get-Date -Format 'yyyy-MM-dd')"
New-Item -ItemType Directory -Path $backupPath -Force

Copy-Item -Path ".\config.json" -Destination $backupPath
Copy-Item -Path ".\.github" -Destination $backupPath -Recurse
Copy-Item -Path ".\logs" -Destination $backupPath -Recurse
```

### Monitoring

Set up monitoring for:
- Application errors (parse logs/app.log)
- Failed authentications
- MCP server connectivity
- Disk space (logs folder)
- User adoption (chat history count)

```powershell
# Example monitoring script
$errors = Get-Content logs/app.log | Select-String "ERROR" | Measure-Object
if ($errors.Count -gt 10) {
    Send-MailMessage -To "admin@acme.com" -Subject "Business Agent Errors" -Body "Found $($errors.Count) errors in logs"
}
```

## Support Contacts

- **Application Issues**: IT Help Desk
- **GitHub Copilot License**: GitHub account admin
- **MCP Server Issues**: Backend team
- **Network Issues**: Network operations
- **Security Questions**: InfoSec team

## Additional Resources

- [PowerShell Documentation](https://docs.microsoft.com/powershell)
- [GitHub CLI Documentation](https://cli.github.com/manual/)
- [GitHub Copilot Documentation](https://docs.github.com/copilot)
- [PS2EXE Documentation](https://github.com/MScholtes/PS2EXE)

---

**Document Version**: 1.0.0
**Last Updated**: 2025-11-16
**Maintained By**: IT Department
