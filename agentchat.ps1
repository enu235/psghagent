#Requires -Version 7.0
<#
.SYNOPSIS
    Business Agent Chat - User-friendly GitHub Copilot CLI interface
.DESCRIPTION
    Provides a Windows Forms chat interface for business users to interact with GitHub Copilot agents
    Features: Auto-update, chat history, loading indicators, error handling, configurable settings
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ═══════════════════════════════════════════════════════════
# Configuration Loading
# ═══════════════════════════════════════════════════════════

$Script:RepoPath = $PSScriptRoot
$Script:ConfigPath = Join-Path $RepoPath "config.json"
$Script:LogsPath = Join-Path $RepoPath "logs"
$Script:ChatHistoryPath = $LogsPath
$Script:CurrentSessionFile = $null

# Load configuration
function Load-Configuration {
    try {
        if (Test-Path $Script:ConfigPath) {
            $config = Get-Content $Script:ConfigPath -Raw | ConvertFrom-Json
            return $config
        } else {
            Write-Warning "Configuration file not found. Using defaults."
            return Get-DefaultConfig
        }
    } catch {
        Write-Warning "Error loading configuration: $_. Using defaults."
        return Get-DefaultConfig
    }
}

function Get-DefaultConfig {
    return @{
        version = "1.0.0"
        mcp = @{
            mode = "mock"
            server_url = "https://mcp.internal.acme.local"
            use_windows_sso = $true
            timeout_seconds = 30
        }
        ui = @{
            theme = "dark"
            window_width = 800
            window_height = 700
            font_name = "Consolas"
            font_size = 10
            center_window = $true
        }
        updates = @{
            auto_update = $true
            check_on_startup = $true
            git_remote = "origin"
            git_branch = "main"
        }
        agent = @{
            name = "myagent"
            timeout_seconds = 60
            max_retries = 3
        }
        chat_history = @{
            enabled = $true
            save_location = "logs"
            max_history_files = 30
            include_timestamp = $true
        }
        logging = @{
            enabled = $true
            level = "INFO"
            log_file = "logs/app.log"
        }
    } | ConvertTo-Json -Depth 10 | ConvertFrom-Json
}

$Script:Config = Load-Configuration

# Ensure logs directory exists
if (-not (Test-Path $Script:LogsPath)) {
    New-Item -ItemType Directory -Path $Script:LogsPath -Force | Out-Null
}

# ═══════════════════════════════════════════════════════════
# Logging Functions
# ═══════════════════════════════════════════════════════════

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("INFO", "WARNING", "ERROR", "DEBUG")]
        [string]$Level = "INFO"
    )

    if ($Script:Config.logging.enabled) {
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $logMessage = "[$timestamp] [$Level] $Message"
        $logFile = Join-Path $Script:RepoPath $Script:Config.logging.log_file

        try {
            Add-Content -Path $logFile -Value $logMessage -ErrorAction SilentlyContinue
        } catch {
            # Silently fail if logging doesn't work
        }
    }
}

# ═══════════════════════════════════════════════════════════
# Chat History Functions
# ═══════════════════════════════════════════════════════════

function Start-ChatSession {
    if ($Script:Config.chat_history.enabled) {
        $timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
        $Script:CurrentSessionFile = Join-Path $Script:ChatHistoryPath "chat_$timestamp.txt"

        $header = @"
═══════════════════════════════════════════════════════════
Business Agent Chat Session
Started: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
Agent: $($Script:Config.agent.name)
═══════════════════════════════════════════════════════════

"@
        Set-Content -Path $Script:CurrentSessionFile -Value $header
        Write-Log "Started new chat session: $Script:CurrentSessionFile"
    }
}

function Save-ChatMessage {
    param(
        [string]$Speaker,
        [string]$Message
    )

    if ($Script:Config.chat_history.enabled -and $Script:CurrentSessionFile) {
        $timestamp = Get-Date -Format "HH:mm:ss"
        $entry = "[$timestamp] ${Speaker}: ${Message}`n"
        try {
            Add-Content -Path $Script:CurrentSessionFile -Value $entry
        } catch {
            Write-Log "Failed to save chat message: $_" -Level "ERROR"
        }
    }
}

function Cleanup-OldChatHistory {
    if ($Script:Config.chat_history.enabled) {
        try {
            $maxFiles = $Script:Config.chat_history.max_history_files
            $chatFiles = Get-ChildItem -Path $Script:ChatHistoryPath -Filter "chat_*.txt" |
                         Sort-Object LastWriteTime -Descending

            if ($chatFiles.Count -gt $maxFiles) {
                $filesToDelete = $chatFiles | Select-Object -Skip $maxFiles
                foreach ($file in $filesToDelete) {
                    Remove-Item $file.FullName -Force
                    Write-Log "Deleted old chat history: $($file.Name)"
                }
            }
        } catch {
            Write-Log "Error cleaning up old chat history: $_" -Level "WARNING"
        }
    }
}

# ═══════════════════════════════════════════════════════════
# Git Auto-Update Functions
# ═══════════════════════════════════════════════════════════

function Update-AgentRepository {
    param([System.Windows.Forms.Label]$StatusLabel)

    if (-not $Script:Config.updates.auto_update) {
        return $true
    }

    Set-Location $Script:RepoPath

    try {
        if ($StatusLabel) {
            $StatusLabel.Text = "Checking for updates..."
            $StatusLabel.Refresh()
        }

        Write-Log "Checking for repository updates..."

        # Check if we're in a git repo
        $isGitRepo = Test-Path (Join-Path $Script:RepoPath ".git")
        if (-not $isGitRepo) {
            Write-Log "Not a git repository. Skipping update." -Level "WARNING"
            if ($StatusLabel) {
                $StatusLabel.Text = "Ready (not a git repo)"
            }
            return $true
        }

        # Fetch latest
        $fetchResult = git fetch --quiet 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Log "Git fetch failed: $fetchResult" -Level "WARNING"
            if ($StatusLabel) {
                $StatusLabel.Text = "Update check failed (continuing anyway)"
            }
            return $true # Don't block the app
        }

        # Check if updates are available
        $remote = $Script:Config.updates.git_remote
        $branch = $Script:Config.updates.git_branch
        $diff = git diff --name-only HEAD "$remote/$branch" 2>&1

        if ($diff -and $LASTEXITCODE -eq 0) {
            Write-Log "Updates found. Pulling latest changes..."
            if ($StatusLabel) {
                $StatusLabel.Text = "Downloading updates..."
                $StatusLabel.Refresh()
            }

            $pullResult = git pull --quiet 2>&1
            if ($LASTEXITCODE -eq 0) {
                Write-Log "Repository updated successfully"
                if ($StatusLabel) {
                    $StatusLabel.Text = "Updated successfully"
                }
                Start-Sleep -Milliseconds 1000
            } else {
                Write-Log "Git pull failed: $pullResult" -Level "WARNING"
                if ($StatusLabel) {
                    $StatusLabel.Text = "Update failed (continuing anyway)"
                }
            }
        } else {
            Write-Log "Repository is up to date"
            if ($StatusLabel) {
                $StatusLabel.Text = "Up to date"
            }
        }

        return $true
    } catch {
        Write-Log "Error during repository update: $_" -Level "ERROR"
        if ($StatusLabel) {
            $StatusLabel.Text = "Update error (continuing anyway)"
        }
        return $true # Don't block the app
    } finally {
        if ($StatusLabel) {
            Start-Sleep -Milliseconds 500
            $StatusLabel.Text = "Ready"
        }
    }
}

# ═══════════════════════════════════════════════════════════
# UI Creation
# ═══════════════════════════════════════════════════════════

Write-Log "Starting Business Agent Chat application..."

# Create main form
$Form = New-Object System.Windows.Forms.Form
$Form.Text = "Business Agent Chat - $($Script:Config.agent.name)"
$Form.Size = New-Object System.Drawing.Size($Script:Config.ui.window_width, $Script:Config.ui.window_height)
$Form.MinimumSize = New-Object System.Drawing.Size(600, 400)

if ($Script:Config.ui.center_window) {
    $Form.StartPosition = "CenterScreen"
}

# Set icon if available
$iconPath = Join-Path $Script:RepoPath "app-icon.ico"
if (Test-Path $iconPath) {
    $Form.Icon = New-Object System.Drawing.Icon($iconPath)
}

# Status bar
$StatusStrip = New-Object System.Windows.Forms.StatusStrip
$StatusLabel = New-Object System.Windows.Forms.ToolStripStatusLabel
$StatusLabel.Text = "Initializing..."
$StatusLabel.Spring = $true
$StatusLabel.TextAlign = "MiddleLeft"
$StatusStrip.Items.Add($StatusLabel) | Out-Null

$ModeLabel = New-Object System.Windows.Forms.ToolStripStatusLabel
$ModeLabel.Text = "MCP: $($Script:Config.mcp.mode.ToUpper())"
$ModeLabel.BorderSides = "Left"
$StatusStrip.Items.Add($ModeLabel) | Out-Null

$Form.Controls.Add($StatusStrip)

# Chat display area (RichTextBox)
$ChatBox = New-Object System.Windows.Forms.RichTextBox
$ChatBox.Dock = "Fill"
$ChatBox.ReadOnly = $true
$ChatBox.Font = New-Object System.Drawing.Font($Script:Config.ui.font_name, $Script:Config.ui.font_size)
$ChatBox.BorderStyle = "None"
$ChatBox.ScrollBars = "Vertical"

if ($Script:Config.ui.theme -eq "dark") {
    $ChatBox.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#1E1E1E")
    $ChatBox.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#D4D4D4")
    $Form.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#2D2D30")
} else {
    $ChatBox.BackColor = [System.Drawing.Color]::White
    $ChatBox.ForeColor = [System.Drawing.Color]::Black
}

$Form.Controls.Add($ChatBox)

# Input panel
$InputPanel = New-Object System.Windows.Forms.Panel
$InputPanel.Dock = "Bottom"
$InputPanel.Height = 100
$InputPanel.Padding = New-Object System.Windows.Forms.Padding(5)
$Form.Controls.Add($InputPanel)

# Input text box
$InputBox = New-Object System.Windows.Forms.TextBox
$InputBox.Dock = "Fill"
$InputBox.Multiline = $true
$InputBox.Font = New-Object System.Drawing.Font($Script:Config.ui.font_name, $Script:Config.ui.font_size)
$InputBox.ScrollBars = "Vertical"
$InputPanel.Controls.Add($InputBox)

# Send button
$SendBtn = New-Object System.Windows.Forms.Button
$SendBtn.Dock = "Right"
$SendBtn.Width = 100
$SendBtn.Text = "Send"
$SendBtn.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#007ACC")
$SendBtn.ForeColor = [System.Drawing.Color]::White
$SendBtn.FlatStyle = "Flat"
$SendBtn.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$InputPanel.Controls.Add($SendBtn)

# ═══════════════════════════════════════════════════════════
# Helper Functions for Chat Display
# ═══════════════════════════════════════════════════════════

function Append-ColoredText {
    param(
        [string]$Text,
        [string]$Color = "#D4D4D4"
    )

    $ChatBox.SelectionStart = $ChatBox.TextLength
    $ChatBox.SelectionLength = 0
    $ChatBox.SelectionColor = [System.Drawing.ColorTranslator]::FromHtml($Color)
    $ChatBox.AppendText($Text)
    $ChatBox.SelectionColor = $ChatBox.ForeColor
    $ChatBox.ScrollToCaret()
}

# ═══════════════════════════════════════════════════════════
# Message Sending Logic
# ═══════════════════════════════════════════════════════════

$Script:IsProcessing = $false

$SendMessage = {
    if ($Script:IsProcessing) {
        [System.Windows.Forms.MessageBox]::Show(
            "Please wait for the current message to complete.",
            "Processing",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
        return
    }

    $msg = $InputBox.Text.Trim()
    if (-not $msg) { return }

    $Script:IsProcessing = $true
    $SendBtn.Enabled = $false
    $InputBox.Enabled = $false
    $InputBox.Clear()

    # Display user message
    Append-ColoredText "You: " "#DCDCAA"
    Append-ColoredText "$msg`n`n" "#D4D4D4"
    Save-ChatMessage "You" $msg

    # Show loading indicator
    $StatusLabel.Text = "Agent is thinking..."
    Append-ColoredText "Agent: " "#6A9955"
    Append-ColoredText "[Processing your request...]`n" "#808080"
    $ChatBox.Refresh()

    Write-Log "User message: $msg"

    # Execute command with retry logic
    $retryCount = 0
    $maxRetries = $Script:Config.agent.max_retries
    $success = $false
    $response = ""

    while (-not $success -and $retryCount -lt $maxRetries) {
        try {
            $agentName = $Script:Config.agent.name
            $cmd = "gh copilot chat --agent $agentName"

            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName = "pwsh"
            $psi.Arguments = "-NoProfile -Command `"$cmd -p '$($msg.Replace("'", "''"))'`""
            $psi.UseShellExecute = $false
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError = $true
            $psi.CreateNoWindow = $true

            $process = [System.Diagnostics.Process]::Start($psi)

            # Set timeout
            $timeoutMs = $Script:Config.agent.timeout_seconds * 1000
            $process.WaitForExit($timeoutMs)

            if (-not $process.HasExited) {
                $process.Kill()
                throw "Agent response timed out after $($Script:Config.agent.timeout_seconds) seconds"
            }

            $stdout = $process.StandardOutput.ReadToEnd()
            $stderr = $process.StandardError.ReadToEnd()

            if ($process.ExitCode -eq 0) {
                $response = $stdout
                $success = $true
                Write-Log "Agent response received successfully"
            } else {
                throw "Agent returned error: $stderr"
            }

        } catch {
            $retryCount++
            Write-Log "Error on attempt $retryCount`: $_" -Level "WARNING"

            if ($retryCount -lt $maxRetries) {
                Start-Sleep -Seconds 1
            } else {
                $response = "Sorry, I encountered an error processing your request:`n`n$_`n`nPlease try again or contact support if the problem persists."
                Write-Log "All retry attempts failed: $_" -Level "ERROR"
            }
        }
    }

    # Remove loading indicator
    $lastLineStart = $ChatBox.Text.LastIndexOf("[Processing")
    if ($lastLineStart -ge 0) {
        $ChatBox.Select($lastLineStart, $ChatBox.TextLength - $lastLineStart)
        $ChatBox.SelectedText = ""
    }

    # Display response
    Append-ColoredText "$response`n`n" "#6A9955"
    Save-ChatMessage "Agent" $response

    Append-ColoredText "─────────────────────────────────────────`n`n" "#4A4A4A"

    $StatusLabel.Text = "Ready"
    $SendBtn.Enabled = $true
    $InputBox.Enabled = $true
    $InputBox.Focus()
    $Script:IsProcessing = $false
}

# ═══════════════════════════════════════════════════════════
# Event Handlers
# ═══════════════════════════════════════════════════════════

$SendBtn.Add_Click($SendMessage)

$InputBox.Add_KeyDown({
    if ($_.KeyCode -eq "Enter" -and $_.Control) {
        $_.SuppressKeyPress = $true
        & $SendMessage
    }
})

$Form.Add_Shown({
    # Initialize chat session
    Start-ChatSession
    Cleanup-OldChatHistory

    # Auto-update repository
    Update-AgentRepository -StatusLabel $StatusLabel

    # Welcome message
    $welcomeMsg = @"
╔═══════════════════════════════════════════════════════════╗
║  Welcome to Business Agent Chat                           ║
║  AI-powered assistant for your business needs             ║
╚═══════════════════════════════════════════════════════════╝

"@
    Append-ColoredText $welcomeMsg "#569CD6"
    Append-ColoredText "Agent: " "#6A9955"
    Append-ColoredText "$($Script:Config.agent.name) is ready to help!`n" "#D4D4D4"
    Append-ColoredText "Type your question below and press Ctrl+Enter or click Send.`n`n" "#808080"
    Append-ColoredText "─────────────────────────────────────────`n`n" "#4A4A4A"

    $InputBox.Focus()
    Write-Log "Application UI loaded successfully"
})

$Form.Add_FormClosing({
    Write-Log "Application closing"
    if ($Script:CurrentSessionFile) {
        $footer = "`n`n═══════════════════════════════════════════════════════════`nSession ended: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n"
        Add-Content -Path $Script:CurrentSessionFile -Value $footer -ErrorAction SilentlyContinue
    }
})

# ═══════════════════════════════════════════════════════════
# Show the Form
# ═══════════════════════════════════════════════════════════

Write-Log "Displaying main window"
$Form.ShowDialog() | Out-Null
