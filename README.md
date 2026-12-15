<div align="center">

# yy-claude

A portable **Windows launcher for Claude Code** built on top of [Claude Dock](https://github.com/carroxaitech/claude-dock) — bundles isolated API profiles, preset models, instant pure-local startup, and optional mobile/IM remote control.

[![Release](https://img.shields.io/github/v/release/carroxaitech/yy-claude?style=flat-square)](https://github.com/carroxaitech/yy-claude/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=flat-square)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20x64-lightgrey?style=flat-square)](#installation)

**English** | [简体中文](./README.zh-CN.md)

</div>

---

## Features

- **Isolated Session Configs**: Renders temporary settings per session without polluting global `~/.claude`, and automatically clears conflicting proxy environment variables.
- **Pinned Default Model & Quick Switching**: Starts cleanly with your default model every time, while allowing in-session switching via `/model`.
- **Optional Mobile & IM Remote Control**: Connect to a self-hosted Claude Dock Hub to monitor progress, approve actions, and exchange files from Mobile Web (E2EE), Feishu (Lark), or Telegram — including proactive `send_file` and interactive 2×4 keypad cards for Claude Code `/` commands (`/model`, `/usage`, `/resume`).
- **Smart Noise Reduction**: Stays quiet while you work on desktop/web; switches sessions in Telegram/Feishu with automatic last-2-Q&A history sync and `/close` support, plus native Telegram command menu.
- **Dual-Track Self-Updates**: Update the core engine (`claude-dock`) and product config (`yy-claude`) independently without overwriting your API key, Hub token, workspaces, or chat credentials. Uses authenticated Hub relay when configured, or auto-detects Windows system proxy otherwise.

## Installation

*(No GitHub login required)*

**Option 1: One-line PowerShell install (Recommended)**

```powershell
irm https://raw.githubusercontent.com/carroxaitech/yy-claude/main/install.ps1 | iex
```

Need bundled portable Windows Terminal Preview (`-wt`)?

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/carroxaitech/yy-claude/main/install.ps1))) -Dir D:\yy-claude -WithTerminal
```

**Option 2: Manual download**

Download `yy-claude-v*-win-x64.zip` (or `-wt.zip`) from [Releases](https://github.com/carroxaitech/yy-claude/releases/latest) and extract.

## Setup & Usage

Releases only include `.example` templates. First launch automatically initializes real config files, and future updates never overwrite them. See [docs/CONFIG.md](docs/CONFIG.md) for full options.

1. **Configure API credentials (Required)**: Edit `profiles/yy-claude.cfg` with your API endpoint and key:
   ```ini
   url   = https://api.example.com
   key   = your-api-key
   model = yy-claude
   ```
2. **Configure remote Hub (Optional, for Mobile Web)**:
   - Double-click `start.bat`, press `h` to enter your self-hosted Hub URL (e.g., `wss://dock.example.com/agent`) and device token, or edit `data/config.json`.
   - **Instant Pure-Local Mode**: If neither Hub nor IM bots are configured, `start.bat` skips daemon startup and blocking update checks — launching the menu instantly with zero background processes left behind.
3. **Launch & Stop**: Double-click `start.bat`, pick a working directory with arrow keys or numbers and press Enter. To stop background services before moving or deleting the folder, double-click **`stop.bat`**.

## Menu Hotkeys

| Key | Action |
| --- | --- |
| `c` | Continue the last session in the highlighted directory (`--continue`) |
| `u` | Check and apply updates for core (`claude-dock`) or product config (`yy-claude`) |
| `m` | Bind IM apps (configure Telegram / Feishu bot & bind code) |
| `q` | Show mobile Web pairing QR code |
| `r` | Rotate mobile pairing link (immediately invalidates old links) |
| `h` | Configure remote Hub URL, device token, or update mirror prefix |
| `s` | Toggle Windows Startup autostart |
| `d` | Run environment and connectivity diagnostics |

## Auto-Updates

Updates are checked in the background on launch and shown in the top banner. Press `u` in the menu or run via CLI:

```powershell
.\core\yy-agent.exe update --check    # Check only
.\core\yy-agent.exe update --all      # Update both core and product config
.\core\yy-agent.exe update --core     # Update claude-dock core engine only
.\core\yy-agent.exe update --product  # Update yy-claude templates/models only
```

## License

[MIT](LICENSE)
