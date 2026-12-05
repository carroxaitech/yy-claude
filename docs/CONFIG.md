# 配置说明

`yy-claude` 需要两份独立的本机配置文件，均以 `.example` 模板随仓库分发。首次运行或使用 `install.ps1` 时会自动复制生成实际文件；自更新时只会更新 `.example` 模板，不会覆盖你的实际配置。

## 1. API 配置：`profiles/yy-claude.cfg`（必需）

由 `profiles/yy-claude.cfg.example` 复制而来：

```ini
url   = https://api.example.com
key   = your-api-key
model = yy-claude
```

- `url`：兼容 Anthropic 协议的 API Base URL（不要带末尾 `/v1`）。
- `key`：你的 API Key（未填写或保留示例值时启动器会阻止运行）。
- `model`：每次启动默认指定的模型 ID。

如需增减 `/model` 可切换的模型列表，编辑 `templates/claudecode.tpl.json` 中的 `availableModels` 与 `modelPicker.options` 即可。

## 2. 远程服务配置：`data/config.json`（可选）

由 `data/config.json.example` 复制而来，用于接入自托管的 [Claude Dock Hub](https://github.com/carroxaitech/claude-dock/blob/main/docs/DEPLOY_HUB.md)：

```json
{
  "hubUrl": "wss://dock.example.com/agent",
  "deviceToken": "your-hub-device-token",
  "linkedDirs": [
    "D:\\Docs"
  ],
  "updateMirror": ""
}
```

- `hubUrl`：自托管 Hub 的 WebSocket 地址（`wss://<你的域名>/agent`）。
- `deviceToken`：与 Hub 服务端 `DEVICE_TOKEN` 一致的接入令牌；留空时不影响本地启动，仅关闭手机网页远程能力。
- `linkedDirs`：允许手机端「文件」抽屉浏览与下载的外部项目目录，也可在菜单按 `l` 管理。
- `updateMirror`：可选 GitHub 下载镜像前缀（如 `https://mirror.example.com/`）；留空时，已配置有效 Hub 会自动优先经 Hub `/updates/` 鉴权中转拉取，否则直连 GitHub 并自动识别 Windows 系统代理。

推荐直接双击 `start.bat` 按 `h` 交互填入 `hubUrl` 与 `deviceToken`，无需手动编辑 JSON。

## 3. 飞书 / Telegram 通道（可选）

启动菜单按 `m` 按提示完成配置与 6 位绑定码绑定：

- **Telegram**：找 `@BotFather` 创建机器人获取 Token，按 `m` → `1` 填入（国内环境一并填写代理地址），向机器人发送 `/bind <绑定码>`。
- **飞书**：
  1. 在飞书开放平台创建企业自建应用并开启机器人能力，获取 App ID 与 App Secret。
  2. 先在 `start.bat` 按 `m` → `2` 填入凭证（让本机先连上长连接）。
  3. 回到飞书后台：
     - **权限管理**：开通 `im:message:send_as_bot`、`im:message.p2p_msg:readonly`；如需收发图片/文件，再勾选 `im:resource`。
     - **事件与回调**：事件配置选「使用长连接接收事件」，添加 `im.message.receive_v1`（接收消息）与 `im.chat.access_event.bot_p2p_chat_entered_v1`（进入会话自动补齐近 3 轮历史）；回调配置选「使用长连接接收回调」，添加 `card.action.trigger`（卡片按钮交互）。
     - **版本管理与发布**：创建版本并发布。
  4. 在飞书给机器人发送 `/bind <绑定码>`。

常用聊天指令：`/list`（按会话短标题切换会话）、`/new`（新建会话）、`/files` 或 `/f`（拉取产出文件）、`/get <序号或路径>`、`/screen`（手动查看并操控终端界面）、`/menu`（快捷命令面板）、`/esc`（打断或退出弹窗）。

所有 Claude Code 原生 `/` 命令（如 `/model`、`/usage`、`/status`、`/resume` 等）均可直接发送：弹出终端界面时自动转为 2×4 按键卡片原地刷新；界面内输入筛选文字可发 `>关键词`，直接发普通聊天文字会自动 `Esc` 退出界面继续对话。也可以直接用自然语言让 Claude 查找并发送本机文件。
