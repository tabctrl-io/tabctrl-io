# MCP Tab Control

A fast browser tab manager that connects Chrome and Edge to AI assistants via the Model Context Protocol (MCP), supporting both zero-install Cloud MCP and a 100% local open-source Go daemon.

## Architecture

MCP Tab Control offers two ways to connect your browser to AI assistants:

- **Cloud MCP (Zero-Install):** Connect ChatGPT, Claude, or Gemini directly via Google/OIDC sign-in at [tabctrl.io](https://tabctrl.io). Works on any OS with no local daemon required.
- **Local Go Daemon (Apache 2.0):** 100% local, zero-cloud MCP bridge for Cursor, Claude Desktop, and Gemini CLI on macOS & Linux. Source code and binaries live in [tabctrl-io/hub](https://github.com/tabctrl-io/hub).

## Install

### 1. Browser Extension (Chrome & Edge)
Install the MCP Tab Control extension to manage tabs and bridge your browser to Cloud MCP or the Local Go Daemon:
- **Chrome Web Store & Edge Add-ons:** Store listing links will be added here upon store approval.
- **Prebuilt Releases:** Download local daemon binaries from [GitHub Releases](https://github.com/tabctrl-io/tabctrl-io/releases).

### 2. Local Go Daemon (macOS & Linux)
Run the official install script to set up the local Go daemon and Chrome Native Messaging host:
```bash
curl -fsSL https://raw.githubusercontent.com/tabctrl-io/tabctrl-io/main/scripts/install.sh | bash
```

**Connect your agent:**
Add the stdio spoke to your AI agent's MCP configuration (e.g., `claude_desktop_config.json`, Cursor, or Gemini CLI):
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

## Tiered Support Policy
- **Tier 1 (CI-tested, v1.0):** Chrome & Edge extension, Cloud MCP (any OS), Local Go MCP on macOS & Linux.
- **Tier 2 (Planned / Community):** Firefox extension (`wxt -b firefox`), Windows Local Go MCP (named pipes).

## Feedback, Support & Privacy
- **Bug Reports:** Open an issue at [github.com/tabctrl-io/tabctrl-io/issues](https://github.com/tabctrl-io/tabctrl-io/issues) or use the Support & Feedback section in the Extension Options.
- **Privacy Policy:** Read our privacy policy at [tabctrl.io/privacy.html](https://tabctrl.io/privacy.html).
