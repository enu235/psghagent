# Quick Start Guide

## For First-Time Users

### Step 1: Install (One Time Only)

**Option A: Double-Click Method** (Easiest)
1. Double-click `INSTALL.bat`
2. Click "Yes" if asked for administrator permission
3. Wait 5-10 minutes for installation to complete
4. Press any key when done

**Option B: Manual Method**
1. Right-click `setup.ps1`
2. Select "Run with PowerShell"
3. Follow the prompts

### Step 2: Launch the Application

**Option A: Desktop Shortcut**
- Look for "Business Agent Chat" on your desktop
- Double-click to launch

**Option B: Batch File**
- Double-click `RUN.bat` in this folder

**Option C: Direct Launch**
- Double-click `BusinessAgentChat.exe`

### Step 3: Start Using

1. The chat window will open
2. Type your question in the box at the bottom
3. Press `Ctrl+Enter` or click "Send"
4. Wait for the agent's response
5. Continue the conversation!

## Example Questions

```
Show me today's sales report
```

```
Check inventory for product SKU-12345
```

```
Look up customer information for CUST-67890
```

## Need Help?

- **User Guide**: See [BUSINESS_USER_GUIDE.md](BUSINESS_USER_GUIDE.md)
- **Full Documentation**: See [README.md](README.md)
- **IT Support**: Contact your IT help desk

## For IT Administrators

### Quick Setup

```powershell
# 1. Run installer
.\setup.ps1

# 2. Build executable (optional)
.\build.ps1

# 3. Deploy to users
# Copy folder to network share or use SCCM/GPO
```

### Quick Configuration

Edit `config.json`:
- Set `"mode": "real"` for production MCP server
- Set `"mode": "mock"` for testing
- Update `"server_url"` with your MCP server address
- Change `"name"` to match your agent configuration

### Documentation

- **Technical Guide**: [IT_ADMIN_GUIDE.md](IT_ADMIN_GUIDE.md)
- **User Guide**: [BUSINESS_USER_GUIDE.md](BUSINESS_USER_GUIDE.md)
- **Main README**: [README.md](README.md)

## Troubleshooting

| Problem | Solution |
|---------|----------|
| Won't install | Run as Administrator |
| Won't launch | Run `INSTALL.bat` first |
| Shows error | Check `logs/app.log` |
| No desktop icon | Run `setup.ps1` again |

## File Reference

### For Users
- **INSTALL.bat** - Double-click to install
- **RUN.bat** - Double-click to launch
- **BUSINESS_USER_GUIDE.md** - Simple user guide

### For IT
- **setup.ps1** - Installation script
- **build.ps1** - Build executable
- **BUILD.bat** - Easy build launcher
- **IT_ADMIN_GUIDE.md** - Technical documentation
- **config.json** - Application configuration

### Generated Files
- **BusinessAgentChat.exe** - The application (created by build.ps1)
- **logs/** - Chat history and application logs
- **logs/app.log** - Diagnostic log file

---

**That's it!** You're ready to use Business Agent Chat.
