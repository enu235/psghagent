# Business Agent Chat - User Guide

> A Simple Guide for Non-Technical Users

## What Is This?

Business Agent Chat is like having a smart assistant on your computer. You can ask it questions about sales, inventory, customers, and more - just like chatting with a colleague, but faster!

## Getting Started

### Step 1: Installation (One-Time Setup)

Your IT department should have provided you with an installation package. Here's what to do:

1. **Find the folder** with the application files
2. **Right-click** on `setup.ps1`
3. **Select** "Run with PowerShell"
4. **Wait** while it installs (about 5-10 minutes)
5. **Click OK** when you see "Setup Complete!"

**Note**: The installer may ask for administrator permissions - this is normal and safe.

### Step 2: First Time Launch

After installation:

1. Look for **"Business Agent Chat"** on your desktop
2. **Double-click** the icon to open it
3. Wait a few seconds while it starts up
4. You'll see a chat window appear

## Using the Application

### The Chat Window

When you open the app, you'll see:

```
┌─────────────────────────────────────────────┐
│ Business Agent Chat - myagent               │
├─────────────────────────────────────────────┤
│                                             │
│  [Chat messages appear here]                │
│                                             │
│                                             │
│                                             │
│                                             │
│                                             │
├─────────────────────────────────────────────┤
│ Type your message here...                   │
│                                             │
├─────────────────────────────────────────────┤
│                              [Send Button]  │
└─────────────────────────────────────────────┘
```

### How to Ask Questions

1. **Click** in the text box at the bottom
2. **Type** your question (use plain English!)
3. **Press** `Ctrl + Enter` (or click the blue "Send" button)
4. **Wait** for the agent to respond (you'll see "Agent is thinking...")
5. **Read** the response in the chat window

### Example Questions You Can Ask

#### Sales Reports
```
Show me today's sales

What were our sales for the last week?

Give me a sales summary for November
```

#### Inventory Checks
```
Check inventory for product SKU-12345

How many units do we have of PROD-67890?

What's our stock level for Widget Pro?
```

#### Customer Information
```
Look up customer CUST-12345

Show me information for Acme Corporation

What's the status of customer ABC-999?
```

#### General Questions
```
What data can you access?

Help me understand our inventory system

Explain the sales report format
```

## Tips for Best Results

### Do's ✓

- **Be specific**: "Show me today's sales" is better than "sales"
- **Use complete sentences**: The agent understands natural language
- **Ask follow-up questions**: You can continue the conversation
- **Be patient**: Some queries take a few seconds

### Don'ts ✗

- **Don't use technical commands**: No need for SQL or code
- **Don't click Send multiple times**: Wait for the first response
- **Don't close the window immediately**: Let queries complete
- **Don't share sensitive credentials**: The app already has access

## Understanding the Interface

### Status Bar (Bottom of Window)

The status bar shows what's happening:

- **"Ready"** - The app is waiting for your input
- **"Checking for updates..."** - Getting the latest features
- **"Agent is thinking..."** - Processing your question
- **"MCP: MOCK"** or **"MCP: REAL"** - Which data source is active

### Loading Indicators

When you send a message, you'll see:
```
Agent: [Processing your request...]
```

This means the agent is working on your query. Please wait.

### Chat History

All your conversations are automatically saved:

- Find them in the `logs` folder (same folder as the app)
- Files are named like: `chat_2025-11-16_14-30-00.txt`
- You can open them with Notepad to review past conversations
- The app keeps your last 30 chat sessions

## Common Situations

### "The app won't start"

1. Make sure you double-clicked the right icon ("Business Agent Chat")
2. If nothing happens, contact IT support
3. They may need to run the installer again

### "I got an error message"

1. **Read the error** - it might tell you what to do
2. **Try again** - Many errors are temporary
3. **Contact IT** if it keeps happening
4. **Save the error message** to show your IT team

### "The agent is taking a long time"

- Some complex queries take 30-60 seconds
- You'll see "Agent is thinking..." while it works
- If it takes more than 2 minutes, something might be wrong
- Close the app and try again

### "I want to start a new conversation"

- Just keep typing! Each time you open the app, you get a new chat session
- Or close the app and open it again for a completely fresh start
- Old conversations are saved automatically

### "How do I save my conversation?"

- **You don't need to!** The app saves everything automatically
- Find your chat history in: `logs/chat_[date]_[time].txt`
- You can copy and paste from these files into emails or reports

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl + Enter` | Send your message |
| `Alt + F4` | Close the application |

## What NOT to Do

- **Don't modify any files** in the application folder (except config.json with IT approval)
- **Don't delete the logs folder** - it's needed for the app to work
- **Don't share your login credentials** - the app uses your Windows login automatically
- **Don't run multiple copies** - One instance is enough

## Privacy & Data

### What Gets Saved?

- Your conversations are saved in the `logs` folder on your computer
- These files never leave your computer unless you share them
- The app logs technical information for troubleshooting

### What Gets Sent?

- Your questions go to GitHub Copilot (an AI service)
- Business data comes from your company's internal servers
- Everything uses your company's secure network

### Is It Safe?

Yes! The app:
- Uses your Windows login automatically
- Doesn't store passwords
- Only accesses data you already have permission to see
- Follows your company's security policies

## Getting Help

### Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| App won't start | Restart your computer, try again |
| Error messages | Take a screenshot, contact IT |
| Slow responses | Check your internet connection |
| Can't find the app | Look for "Business Agent Chat" on your desktop |

### Who to Contact

1. **Check this guide first** - Many questions are answered here
2. **Ask a colleague** - They might have seen the same issue
3. **Contact IT Support** - They can help with technical issues

When contacting IT, provide:
- What you were trying to do
- The exact error message (take a screenshot!)
- The date and time it happened
- Your chat log file from the `logs` folder

## Frequently Asked Questions

### Q: Do I need to be connected to the internet?

**A:** Yes, the app needs internet access to use GitHub Copilot.

### Q: Can I use this from home?

**A:** That depends on your company's policy. Check with IT.

### Q: Will this work on Mac or Linux?

**A:** Currently, this app is Windows-only.

### Q: Can I change the colors or size?

**A:** Yes! Ask your IT administrator to edit the `config.json` file for you.

### Q: What if I make a typo?

**A:** Just send a correction! The agent understands context.

### Q: Can I export chat history?

**A:** Yes! The files in the `logs` folder are plain text. You can:
- Open them with Notepad
- Copy and paste into emails
- Attach them to reports

### Q: Does this replace our other systems?

**A:** No, it's a convenient way to query existing systems through conversation.

### Q: How often does it update?

**A:** Automatically every time you start the app (if connected to your company network).

## Example Walkthrough

Let's do a complete example:

1. **Open the app** (double-click "Business Agent Chat")
2. **Wait** for it to load (you'll see "Ready" at the bottom)
3. **Click** in the message box at the bottom
4. **Type**: `Show me today's sales report`
5. **Press** `Ctrl + Enter`
6. **See** the agent thinking: `Agent: [Processing your request...]`
7. **Read** the response with your sales data
8. **Ask a follow-up**: `What about yesterday?`
9. **Press** `Ctrl + Enter` again
10. **Review** both responses in the chat window

When you're done, just close the window - your conversation is saved automatically!

## Tips from Power Users

- **Use complete sentences** for best results
- **Be specific with dates** - "last Tuesday" works better than "recently"
- **Ask for clarification** if you don't understand the response
- **Experiment** - the agent is smart and understands many question formats
- **Keep the app open** - No need to close it between questions

## What Makes This Different?

Unlike traditional business software:

- **No commands to memorize** - Just ask in plain English
- **Natural conversation** - Ask follow-up questions naturally
- **Always updated** - Gets smarter with new features automatically
- **Easy to learn** - If you can send an email, you can use this

## Your Feedback Matters!

If you have suggestions for improvement:

1. Note what feature you'd like
2. Explain how it would help you
3. Share with your IT administrator
4. They can submit feature requests

---

## Quick Reference Card

**To send a message:**
1. Type in the box at the bottom
2. Press `Ctrl + Enter`

**To find old conversations:**
- Look in the `logs` folder

**To get help:**
- Read this guide
- Contact IT support

**Common questions:**
- "Show me today's sales"
- "Check inventory for [product]"
- "Look up customer [name/ID]"

---

**Remember**: This tool is here to make your job easier. Don't be afraid to experiment and ask questions. The agent is designed to be helpful and forgiving!

**Enjoy using Business Agent Chat!**
