---
name: claude-code-notify
description: macOS 原生通知 — Claude Code 任务完成 / 需要确认时弹出右上角横幅
---

# Claude Code Notify

让 Claude Code 在任务完成或需要确认时，通过 macOS 原生通知提醒你。

## 安装

```bash
bash install.sh
```

## 依赖

- macOS（无需 Homebrew，无需 terminal-notifier）
- osascript（系统自带）

## 触发条件

- `Stop` — 每次回复完成后
- `Notification` — 需要用户确认时
- `SubagentStop` — 后台子 Agent 完成时

## 配置方式

安装脚本会自动在 `~/.claude/settings.json` 中添加 hooks 配置。
