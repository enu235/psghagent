# GitHub Copilot Agent Specification

This document describes the correct format and structure for GitHub Copilot agents in this repository.

## Agent File Format

The agent definition file (`.github/agents/myagent.agent.md`) follows the GitHub Copilot agent specification with YAML frontmatter:

```yaml
---
name: Business Data Assistant
model: gpt-4-turbo
scope:
  - "**/*.ps1"
  - "**/*.json"
  - "**/*.md"
  - "**/*.bat"
  - ".github/**/*"
  - "scripts/**/*"
  - "logs/**/*.txt"
  - "logs/**/*.log"
tools:
  - name: mcp-query
    description: Query the MCP server for sales reports, inventory status, and customer information
    script: scripts/mcp-query.ps1
  - name: bash
    description: Execute shell commands for file operations and system tasks
  - name: gh
    description: GitHub CLI for repository operations, issues, and pull requests
---

# Agent Instructions Follow...
```

### YAML Frontmatter Fields

#### `name` (required)
The display name of the agent shown in the GitHub Copilot interface.

**Example**: `Business Data Assistant`

#### `model` (required)
The AI model to use for this agent. Options:
- `gpt-4-turbo` - Latest GPT-4 Turbo (recommended for most use cases)
- `gpt-4` - Standard GPT-4
- `gpt-3.5-turbo` - Faster, less capable

**Current Setting**: `gpt-4-turbo`

#### `scope` (required)
File patterns that define what files this agent can access and work with. Uses glob patterns.

**Current Scope**:
- `**/*.ps1` - All PowerShell scripts
- `**/*.json` - Configuration files
- `**/*.md` - Documentation files
- `**/*.bat` - Batch files
- `.github/**/*` - All GitHub configuration files
- `scripts/**/*` - All files in scripts directory
- `logs/**/*.txt` - Chat history files
- `logs/**/*.log` - Application log files

**Pattern Syntax**:
- `**` - Match any number of directories
- `*` - Match any characters in a filename
- `*.ext` - Match files with specific extension
- `dir/**/*` - Match all files in a directory recursively

**Why We Don't Use Odd Patterns**:
- ❌ `**/*.cs` - Not relevant (this is a PowerShell project, not C#)
- ❌ `src/**/*` - We don't have a src directory
- ✅ `**/*.ps1` - Matches our PowerShell scripts
- ✅ `scripts/**/*` - Matches our MCP query scripts

#### `tools` (optional)
List of tools the agent can use to accomplish tasks.

**Tool Definition Format**:
```yaml
- name: tool-name
  description: What this tool does
  script: path/to/script.ext  # Optional: for custom scripts
```

**Current Tools**:

1. **mcp-query** - Custom PowerShell script for MCP server queries
   - Script: `scripts/mcp-query.ps1`
   - Purpose: Query sales, inventory, and customer data

2. **bash** - Built-in shell command execution
   - Purpose: File operations, git commands, system tasks

3. **gh** - GitHub CLI
   - Purpose: Repository operations, issues, pull requests

## Instructions File Format

The instructions file (`.github/instructions/agentinstructions.md`) is **plain Markdown** without YAML frontmatter.

**Correct Format**:
```markdown
# Business Context & Agent Instructions

## Company Overview

Content here...
```

**Incorrect Format** (Do NOT use):
```markdown
---
scope:
  - "**/*.cs"  # ❌ DON'T do this in instructions file
---

# Instructions
```

### Purpose of Instructions File

The instructions file provides:
- Company-specific context and business rules
- Detailed MCP server documentation
- Data structures and formats
- Company policies and procedures
- Common workflows and scenarios
- FAQs and troubleshooting guides

This file is **referenced** by the agent but doesn't need its own YAML frontmatter.

## File Structure

```
.github/
├── agents/
│   └── myagent.agent.md          # Agent definition WITH YAML frontmatter
├── instructions/
│   └── agentinstructions.md      # Context document WITHOUT frontmatter
└── AGENT_SPECIFICATION.md        # This file (documentation)
```

## Validation Checklist

### Agent File (`myagent.agent.md`)

- [x] Has YAML frontmatter (between `---` markers)
- [x] Specifies `name` field
- [x] Specifies `model` field (gpt-4-turbo)
- [x] Defines `scope` with relevant file patterns
- [x] Lists available `tools`
- [x] Scope patterns match actual project files (.ps1, .json, .md, .bat)
- [x] No odd patterns like `**/*.cs` for a PowerShell project
- [x] Includes clear agent instructions after frontmatter

### Instructions File (`agentinstructions.md`)

- [x] Plain Markdown format
- [x] No YAML frontmatter
- [x] No scope definitions
- [x] Contains company context and business rules
- [x] Documents MCP server endpoints and formats
- [x] Provides example scenarios and responses

## Testing the Agent

To verify the agent works correctly:

### 1. Test Agent Invocation

```bash
# In GitHub Copilot Chat CLI
gh copilot chat --agent myagent

# Or via the Business Agent Chat app
# Just launch and start chatting
```

### 2. Test Scope

The agent should be able to:
- ✅ Read and analyze PowerShell scripts (*.ps1)
- ✅ Access configuration files (*.json)
- ✅ View documentation (*.md)
- ✅ Reference agent instructions
- ✅ Execute MCP query scripts

The agent should NOT:
- ❌ Try to access C# files (none exist)
- ❌ Reference irrelevant file patterns
- ❌ Access files outside the defined scope

### 3. Test Tools

Verify each tool works:

**mcp-query tool**:
```powershell
# Should execute:
pwsh -File scripts/mcp-query.ps1 -Report sales -Period today
```

**bash tool**:
```bash
# Should execute shell commands:
git status
ls logs/
```

**gh tool**:
```bash
# Should execute GitHub CLI:
gh issue list
gh pr list
```

## Customization Guide

### To Change the AI Model

Edit `myagent.agent.md` frontmatter:

```yaml
model: gpt-4         # Use standard GPT-4
model: gpt-4-turbo   # Use GPT-4 Turbo (current)
model: gpt-3.5-turbo # Use GPT-3.5 (faster, cheaper)
```

### To Add File Patterns to Scope

Add patterns relevant to your project:

```yaml
scope:
  - "**/*.ps1"      # Existing
  - "**/*.psm1"     # Add PowerShell modules
  - "**/*.psd1"     # Add PowerShell data files
  - "config/**/*"   # Add config directory
```

### To Add New Tools

Add to the tools list:

```yaml
tools:
  - name: custom-script
    description: Does something specific
    script: scripts/custom-script.ps1
  - name: another-tool
    description: Another capability
```

### To Modify Agent Behavior

Edit the Markdown content after the frontmatter in `myagent.agent.md`:

- Change personality traits
- Modify response patterns
- Add new example conversations
- Update security guidelines

### To Update Business Context

Edit `agentinstructions.md`:

- Update company information
- Modify MCP server endpoints
- Change business policies
- Add new workflows or scenarios

## Common Issues & Solutions

### Issue: Agent can't access certain files

**Cause**: File patterns not in `scope`

**Solution**: Add the file pattern to the scope list:
```yaml
scope:
  - "**/*.newtype"  # Add new file type
```

### Issue: Agent behavior is inconsistent

**Cause**: Model may be too fast (gpt-3.5-turbo) or too slow (gpt-4)

**Solution**: Adjust the `model` field:
- For better quality: Use `gpt-4-turbo` or `gpt-4`
- For faster responses: Use `gpt-3.5-turbo`

### Issue: Tool doesn't work

**Cause**: Tool script path is incorrect or tool name is wrong

**Solution**: Verify the tool configuration:
```yaml
tools:
  - name: mcp-query
    script: scripts/mcp-query.ps1  # Must be correct path
```

### Issue: Instructions not being followed

**Cause**: Instructions file may not be referenced or too long

**Solution**:
1. Ensure agent references instructions: "See `.github/instructions/agentinstructions.md`"
2. Keep instructions focused and well-organized
3. Use clear headings and examples

## Best Practices

### Scope Definition

✅ **DO**:
- Include file types actually used in the project
- Use specific patterns when possible (`scripts/**/*.ps1`)
- Document why each pattern is included

❌ **DON'T**:
- Add patterns for files that don't exist (`**/*.cs` in a PowerShell project)
- Use overly broad patterns (`**/*`)
- Copy scope from other projects without customizing

### Tool Configuration

✅ **DO**:
- List all tools the agent actually uses
- Provide clear descriptions
- Test each tool independently

❌ **DON'T**:
- List tools the agent doesn't need
- Use placeholder or example tool names
- Forget to update paths when files move

### Instructions File

✅ **DO**:
- Keep content organized with clear sections
- Use examples and scenarios
- Update when business rules change
- Include FAQs and troubleshooting

❌ **DON'T**:
- Add YAML frontmatter (not needed)
- Make it too long (>10,000 lines)
- Include outdated information
- Mix multiple topics without organization

## References

- [GitHub Copilot Agents Documentation](https://docs.github.com/copilot/agents)
- [YAML Syntax Reference](https://yaml.org/spec/1.2/spec.html)
- [Glob Pattern Syntax](https://www.malikbrowne.com/blog/a-beginners-guide-glob-patterns/)

## Version History

- **v2.0** (2025-11-16): Updated to proper GitHub Copilot agent format with YAML frontmatter
  - Added model specification (gpt-4-turbo)
  - Defined proper scope for PowerShell project
  - Documented all available tools
  - Removed incorrect scope patterns

- **v1.0** (2025-11-16): Initial agent configuration
  - Basic agent definition
  - Simple instructions file

---

**Last Updated**: 2025-11-16
**Maintained By**: IT Department
