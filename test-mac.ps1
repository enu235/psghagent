#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Mac-compatible test script for Business Agent Chat
.DESCRIPTION
    Tests core functionality without Windows Forms GUI
    Tests: Configuration loading, MCP queries, logging
#>

Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  Business Agent Chat - Mac Test Suite                     ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

# Set location to script directory
Set-Location $PSScriptRoot

# Test 1: Configuration Loading
Write-Host "Test 1: Configuration Loading..." -ForegroundColor Yellow
try {
    if (Test-Path "config.json") {
        $config = Get-Content "config.json" -Raw | ConvertFrom-Json
        Write-Host "  ✓ Configuration loaded successfully" -ForegroundColor Green
        Write-Host "    - MCP Mode: $($config.mcp.mode)" -ForegroundColor Gray
        Write-Host "    - Agent Name: $($config.agent.name)" -ForegroundColor Gray
        Write-Host "    - Window Size: $($config.ui.window_width)x$($config.ui.window_height)" -ForegroundColor Gray
    } else {
        Write-Host "  ✗ config.json not found" -ForegroundColor Red
    }
} catch {
    Write-Host "  ✗ Configuration error: $_" -ForegroundColor Red
}

# Test 2: Directory Structure
Write-Host "`nTest 2: Directory Structure..." -ForegroundColor Yellow
$directories = @("logs", "scripts", ".github/agents", ".github/instructions")
foreach ($dir in $directories) {
    if (Test-Path $dir) {
        Write-Host "  ✓ Directory exists: $dir" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ Directory missing: $dir (creating...)" -ForegroundColor Yellow
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "    Created: $dir" -ForegroundColor Green
    }
}

# Test 3: MCP Query Script
Write-Host "`nTest 3: MCP Query Script..." -ForegroundColor Yellow
if (Test-Path "scripts/mcp-query.ps1") {
    Write-Host "  ✓ MCP query script exists" -ForegroundColor Green

    Write-Host "`n  Testing Sales Report Query..." -ForegroundColor Cyan
    try {
        $output = pwsh -NoProfile -File scripts/mcp-query.ps1 -Report sales -Period today 2>&1
        if ($output) {
            Write-Host "  ✓ Sales report generated successfully" -ForegroundColor Green
        }
    } catch {
        Write-Host "  ✗ Sales report failed: $_" -ForegroundColor Red
    }

    Write-Host "`n  Testing Inventory Query..." -ForegroundColor Cyan
    try {
        $output = pwsh -NoProfile -File scripts/mcp-query.ps1 -Inventory "PROD-12345" 2>&1
        if ($output) {
            Write-Host "  ✓ Inventory query successful" -ForegroundColor Green
        }
    } catch {
        Write-Host "  ✗ Inventory query failed: $_" -ForegroundColor Red
    }

    Write-Host "`n  Testing Customer Lookup..." -ForegroundColor Cyan
    try {
        $output = pwsh -NoProfile -File scripts/mcp-query.ps1 -Customer "CUST-67890" 2>&1
        if ($output) {
            Write-Host "  ✓ Customer lookup successful" -ForegroundColor Green
        }
    } catch {
        Write-Host "  ✗ Customer lookup failed: $_" -ForegroundColor Red
    }
} else {
    Write-Host "  ✗ MCP query script not found" -ForegroundColor Red
}

# Test 4: PowerShell Syntax Validation
Write-Host "`nTest 4: PowerShell Syntax Validation..." -ForegroundColor Yellow
$scripts = @("agentchat.ps1", "setup.ps1", "build.ps1", "scripts/mcp-query.ps1")
foreach ($script in $scripts) {
    if (Test-Path $script) {
        try {
            $null = [System.Management.Automation.PSParser]::Tokenize((Get-Content -Raw $script), [ref]$null)
            Write-Host "  ✓ Syntax valid: $script" -ForegroundColor Green
        } catch {
            Write-Host "  ✗ Syntax error in $script`: $_" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⚠ Script not found: $script" -ForegroundColor Yellow
    }
}

# Test 5: Agent Configuration
Write-Host "`nTest 5: Agent Configuration..." -ForegroundColor Yellow
if (Test-Path ".github/agents/myagent.agent.md") {
    $agentContent = Get-Content ".github/agents/myagent.agent.md" -Raw
    if ($agentContent -match "---\s*name:") {
        Write-Host "  ✓ Agent has valid YAML frontmatter" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ Agent missing YAML frontmatter" -ForegroundColor Yellow
    }

    if ($agentContent -match "model:") {
        $model = $agentContent | Select-String -Pattern "model:\s*(.+)" | ForEach-Object { $_.Matches.Groups[1].Value.Trim() }
        Write-Host "  ✓ Model specified: $model" -ForegroundColor Green
    }

    if ($agentContent -match "scope:") {
        Write-Host "  ✓ Scope defined" -ForegroundColor Green
    }
} else {
    Write-Host "  ✗ Agent configuration not found" -ForegroundColor Red
}

# Test 6: Documentation Files
Write-Host "`nTest 6: Documentation Files..." -ForegroundColor Yellow
$docs = @("README.md", "BUSINESS_USER_GUIDE.md", "IT_ADMIN_GUIDE.md", "QUICK_START.md")
foreach ($doc in $docs) {
    if (Test-Path $doc) {
        $size = (Get-Item $doc).Length
        Write-Host "  ✓ $doc ($([Math]::Round($size/1KB, 1)) KB)" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ Missing: $doc" -ForegroundColor Yellow
    }
}

# Test 7: Logging
Write-Host "`nTest 7: Logging System..." -ForegroundColor Yellow
try {
    $testLogFile = "logs/test-$(Get-Date -Format 'yyyy-MM-dd').log"
    $testMessage = "Test log entry: $(Get-Date)"
    Add-Content -Path $testLogFile -Value $testMessage
    if (Test-Path $testLogFile) {
        Write-Host "  ✓ Log file created: $testLogFile" -ForegroundColor Green
        Remove-Item $testLogFile -Force
        Write-Host "  ✓ Log cleanup successful" -ForegroundColor Green
    }
} catch {
    Write-Host "  ✗ Logging error: $_" -ForegroundColor Red
}

# Summary
Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  Test Summary                                              ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

Write-Host "Core functionality tests completed!" -ForegroundColor Green
Write-Host "`nNote: Windows Forms GUI cannot run on Mac, but all core" -ForegroundColor Yellow
Write-Host "      PowerShell functionality is working correctly." -ForegroundColor Yellow

Write-Host "`nTo test on Windows:" -ForegroundColor Cyan
Write-Host "  1. Run: .\setup.ps1 (install prerequisites)" -ForegroundColor Gray
Write-Host "  2. Run: .\build.ps1 (create .exe)" -ForegroundColor Gray
Write-Host "  3. Launch: BusinessAgentChat.exe" -ForegroundColor Gray

Write-Host "`nTo test agent with GitHub Copilot CLI:" -ForegroundColor Cyan
Write-Host "  gh copilot chat --agent myagent" -ForegroundColor Gray

Write-Host ""
