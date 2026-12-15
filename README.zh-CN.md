<div align="center">

# yy-claude

基于 [Claude Dock](https://github.com/carroxaitech/claude-dock) 核心构建的 **Claude Code Windows 便携启动器** — 将隔离 API 配置、预置模型列表、纯本地秒开与可选远程控制封装在一起，解包填好 Key 即可使用。

[![Release](https://img.shields.io/github/v/release/carroxaitech/yy-claude?style=flat-square)](https://github.com/carroxaitech/yy-claude/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=flat-square)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20x64-lightgrey?style=flat-square)](#首次获取无需登录-github)

[English](./README.md) | **简体中文**

</div>

---

## 核心特性

- **隔离配置**：每个会话独立渲染临时 settings，不污染全局 `~/.claude` 配置，自动清除本地代理变量。
- **固定默认模型与快捷切换**：每次启动强制回到默认模型，会话内输入 `/model` 可在预置列表间切换。
- **手机与聊天软件远程接管**：接入自托管 Claude Dock Hub 后，可在手机浏览器（端到端加密）、飞书或 Telegram 查看进展、审批操作、双向收发文件，并可直接在聊天里让 Claude 查找并发送本机文件；发送任意 Claude Code 原生 `/` 命令（如 `/model`、`/usage`、`/resume`）时自动转为可交互终端卡片操控。
- **按活跃端静默降噪**：在电脑或网页工作时自动静默，飞书/Telegram 通过 `/list` 切换会话自动拉取最近 2 轮问答并支持 `/close` 直接关闭会话，Telegram 静音落盘最终回复并自动注册原生命令菜单。
- **双轨自更新**：核心引擎（`claude-dock`）与产品配置（`yy-claude`）支持分别检查和热更新，更新过程不覆盖本地 Key、Hub 令牌、工作目录与聊天凭据；已接入自托管 Hub 时自动优先经 Hub 中转拉取，未配 Hub 时自动识别 Windows 系统代理。

## 首次获取（无需登录 GitHub）

**方式一：PowerShell 一行安装（推荐）**

```powershell
irm https://raw.githubusercontent.com/carroxaitech/yy-claude/main/install.ps1 | iex
```

若本机未安装 Windows Terminal，可拉取自带便携终端的 `-wt` 版本：

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/carroxaitech/yy-claude/main/install.ps1))) -Dir D:\yy-claude -WithTerminal
```

**方式二：手动下载**

打开 [Releases](https://github.com/carroxaitech/yy-claude/releases/latest) 下载 `yy-claude-v*-win-x64.zip`（或 `-wt.zip`）并解压。

## 配置与启动

仓库和发布包只包含 `.example` 配置模板，首次运行会自动复制生成实际文件，后续更新不会覆盖。完整字段说明见 [docs/CONFIG.md](docs/CONFIG.md)。

1. **填写 API 配置（必需）**：打开 `profiles/yy-claude.cfg`，填入你的 API 地址与 Key：
   ```ini
   url   = https://api.example.com
   key   = your-api-key
   model = yy-claude
   ```
2. **填写远程服务配置（可选，用于手机浏览器）**：
   - 双击 `start.bat` 后按 `h` 交互录入自托管 Hub 地址（如 `wss://dock.example.com/agent`）与设备令牌，或直接编辑 `data/config.json`。
   - **纯本地秒开**：不填远程 Hub 且不启用聊天软件时，启动时不会拉起后台守护进程、也不阻塞检查更新，双击 `start.bat` 秒进菜单，关窗零残留。
3. **启动与停止后台**：双击 `start.bat`，用方向键或数字选择工作目录并回车；若开启了远程功能后需要移动或删除程序目录，双击 **`stop.bat`** 即可一键停止后台服务。

## 菜单功能键

| 键 | 作用 |
| --- | --- |
| `c` | 继续当前高亮目录的上一次会话（`--continue`） |
| `u` | 检查并更新核心引擎（`claude-dock`）或产品配置（`yy-claude`） |
| `m` | 绑定应用（配置 Telegram / 飞书机器人与绑定码） |
| `q` | 显示手机配对二维码 |
| `r` | 轮换手机访问链接（旧链接立即失效） |
| `h` | 配置远程 Hub 地址、设备令牌或更新镜像前缀 |
| `s` | 开启 / 关闭开机自启后台服务 |
| `d` | 环境与连通性诊断 |

## 自动更新

启动菜单时会在后台检查新版本，有更新会在顶部提示。按 `u` 或命令行执行：

```powershell
.\core\yy-agent.exe update --check    # 仅检查
.\core\yy-agent.exe update --all      # 更新核心与产品配置
.\core\yy-agent.exe update --core     # 仅更新 claude-dock 核心引擎
.\core\yy-agent.exe update --product  # 仅更新 yy-claude 模型与配置模板
```

## License

[MIT](LICENSE)
