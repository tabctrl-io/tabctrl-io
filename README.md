# MCP Tab Control

An incredibly fast Chrome tab manager with an embedded AI Assistant, plus an optional local daemon for developers using the Model Context Protocol (MCP).

## Installation

### 1. The Chrome Extension (For Everyone)
Get the powerful visual dashboard and the built-in AI Assistant. This requires no technical setup.
👉 [Install from the Chrome Web Store](#) *(Link coming soon)*

### 2. Local MCP Daemon (macOS Beta - For Developers)
Want to control Chrome using Claude Desktop, Cursor, or the Gemini CLI? Install our local Go daemon to bridge your browser to the Model Context Protocol.

**Install the router (macOS only):**
```bash
curl -fsSL https://raw.githubusercontent.com/tabctrl-io/tabctrl-io/main/scripts/install.sh | bash
```

**Connect your agent:**
Add the tool to your AI agent's MCP configuration:
```json
{
  "mcpServers": {
    "mcp-tab-control": {
      "command": "mcp-tab-control",
      "args": ["stdio"]
    }
  }
}
```

## Feedback & Support
*   🐛 **Bugs:** The easiest way to report a bug is via the "Support & Feedback" section in the Extension Options. You can optionally attach sanitized logs to help us fix it faster. Alternatively, open an Issue here.
*   💡 **Ideas:** Have a feature request? Join the Discussions tab.