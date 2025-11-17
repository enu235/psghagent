# Business Agent Chat

> A user-friendly desktop application that brings the power of GitHub Copilot AI to business users through a simple chat interface.

## Overview

Business Agent Chat is a Windows desktop application designed to make AI assistance accessible to non-technical business users. It provides a clean, intuitive chat interface powered by GitHub Copilot, allowing users to:

- Query business data from internal MCP servers
- Get AI-powered assistance with daily tasks
- Access sales reports, inventory information, and customer data
- Interact with business systems without knowing technical commands

## Features

### For Business Users
- **Simple Chat Interface**: Just type your questions and get answers
- **No Technical Knowledge Required**: No need to learn commands or syntax
- **Always Up-to-Date**: Automatically updates agent configurations on startup
- **Chat History**: All conversations are saved for your records
- **Error Recovery**: Automatic retry with helpful error messages
- **Dark Theme**: Easy on the eyes for all-day use

### For IT Administrators
- **Easy Deployment**: One-click installer handles all dependencies
- **Configurable**: JSON-based configuration for all settings
- **Secure**: Supports Windows SSO authentication for MCP servers
- **Mock Mode**: Test and demo without connecting to production systems
- **Logging**: Comprehensive logging for troubleshooting
- **Git Integration**: Auto-updates from your repository

## Quick Start

### For Business Users

1. **Run the Installer**
   - Ask your IT administrator for the installation package
   - Double-click `setup.ps1` (or run it from PowerShell)
   - The installer will automatically install everything you need
   - This may take 5-10 minutes on the first run

2. **Launch the Application**
   - Find "Business Agent Chat" on your desktop
   - Double-click the shortcut to launch
   - The app will check for updates automatically

3. **Start Chatting**
   - Type your question in the box at the bottom
   - Press `Ctrl+Enter` or click the "Send" button
   - Wait for the agent to respond
   - Continue the conversation naturally

### For IT Administrators

See [IT_ADMIN_GUIDE.md](IT_ADMIN_GUIDE.md) for detailed deployment instructions.

## Prerequisites

The installer will automatically install these if missing:

- **Windows 10/11** (or Windows Server 2016+)
- **PowerShell 7**: Cross-platform PowerShell
- **GitHub CLI**: Command-line tool for GitHub
- **GitHub Copilot License**: Required for AI features
- **Git** (optional): For auto-update functionality

## Configuration

The application is configured via `config.json`:

```json
{
  "mcp": {
    "mode": "mock",                               // "mock" or "real"
    "server_url": "https://mcp.internal.acme.local",
    "use_windows_sso": true
  },
  "agent": {
    "name": "myagent",                            // Your agent name
    "timeout_seconds": 60
  },
  "ui": {
    "theme": "dark",                              // "dark" or "light"
    "window_width": 800,
    "window_height": 700
  }
}
```

### Key Settings

- **MCP Mode**: `mock` for testing, `real` for production
- **Agent Name**: Must match your agent configuration in `.github/agents/`
- **Auto Update**: Pulls latest agent configs from git on startup
- **Chat History**: Saved in `logs/` directory

## Example Queries

Business users can ask questions like:

```
Show me today's sales report
```

```
What's the inventory status for product SKU-12345?
```

```
Look up customer information for CUST-67890
```

```
What were our sales for the last 7 days?
```

The agent understands natural language and will query the appropriate systems.

## Chat History

All conversations are automatically saved in the `logs/` directory:

- Files are named: `chat_2025-11-16_14-30-00.txt`
- Each session includes timestamps
- Old history files are automatically cleaned up (keeps last 30)
- You can review past conversations anytime

## Troubleshooting

### Application Won't Start

1. **Check Prerequisites**: Ensure PowerShell 7 is installed
   ```powershell
   pwsh --version
   ```

2. **Re-run Setup**: The installer can safely be run multiple times
   ```powershell
   .\setup.ps1
   ```

3. **Check Logs**: Look in `logs/app.log` for error messages

### "GitHub CLI Not Authenticated"

1. Open PowerShell and run:
   ```powershell
   gh auth login
   ```
2. Follow the browser prompts to authenticate
3. Restart the application

### "Copilot Extension Not Found"

1. Ensure you have a GitHub Copilot license
2. Run the installer again:
   ```powershell
   .\setup.ps1
   ```

### Agent Not Responding

1. **Check Internet Connection**: The app needs internet access
2. **Verify Agent Name**: Check `config.json` has the correct agent name
3. **Check Agent Config**: Ensure `.github/agents/myagent.agent.md` exists
4. **Review Logs**: Check `logs/app.log` for detailed error messages

### Auto-Update Fails

- The app will continue to work even if updates fail
- Ensure you're in a git repository
- Check that you have network access to the git remote
- You can disable auto-update in `config.json`:
  ```json
  "updates": { "auto_update": false }
  ```

## Security & Privacy

- **Local Execution**: The app runs entirely on your computer
- **Windows SSO**: Uses your Windows credentials for internal systems
- **No Data Storage**: GitHub Copilot doesn't retain your business data
- **Chat History**: Stored locally only, never transmitted
- **Logging**: Logs are local and contain no sensitive credentials

## File Structure

```
psghagent/
├── agentchat.ps1              # Main application
├── setup.ps1                  # Installation script
├── build.ps1                  # Build script for creating .exe
├── config.json                # Configuration file
├── README.md                  # This file
├── BUSINESS_USER_GUIDE.md     # Simple user guide
├── IT_ADMIN_GUIDE.md          # Technical deployment guide
├── .github/
│   ├── agents/
│   │   └── myagent.agent.md   # Agent configuration
│   └── instructions/
│       └── agentinstructions.md
├── scripts/
│   └── mcp-query.ps1          # MCP server query tool
└── logs/                      # Chat history and logs
    ├── chat_*.txt             # Session transcripts
    └── app.log                # Application log
```

## Support

### For Business Users

If you encounter issues:

1. **Check this README**: Look in the Troubleshooting section
2. **Review Chat History**: Check `logs/` for error messages
3. **Contact IT Support**: Provide the `logs/app.log` file
4. **Check with Admin**: Your IT team can help with configuration

### For IT Administrators

- Review [IT_ADMIN_GUIDE.md](IT_ADMIN_GUIDE.md) for detailed troubleshooting
- Check application logs in `logs/app.log`
- Verify MCP server connectivity
- Validate agent configurations in `.github/agents/`

## Updating

The application automatically updates itself on startup by pulling from the git repository. This ensures:

- Latest agent configurations
- Bug fixes and improvements
- New features automatically deployed

To manually update:

```powershell
git pull
```

Then restart the application.

## Building from Source

To create the executable:

1. Install PS2EXE:
   ```powershell
   Install-Module PS2EXE -Scope CurrentUser
   ```

2. Run the build script:
   ```powershell
   .\build.ps1
   ```

3. The executable will be created: `BusinessAgentChat.exe`

## License

Internal use only for Acme Corporation employees.

## Contributing

This application is maintained by the IT department. For feature requests or bug reports:

1. Check existing issues in your organization's repository
2. Contact the IT help desk
3. Submit suggestions through your internal ticketing system

## Version History

- **v1.0.0** (2025-11-16): Initial release
  - Windows Forms chat interface
  - Auto-update from git
  - Chat history saving
  - Configurable MCP integration
  - Loading indicators and error handling
  - Comprehensive documentation

## Acknowledgments

- Built with PowerShell and Windows Forms
- Powered by GitHub Copilot
- Uses GitHub CLI for agent interaction

---

**Questions?** See [BUSINESS_USER_GUIDE.md](BUSINESS_USER_GUIDE.md) for a simple getting started guide, or [IT_ADMIN_GUIDE.md](IT_ADMIN_GUIDE.md) for technical details.
