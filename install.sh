#!/bin/bash
# Claude Code Notify — 一键安装脚本
# 自动配置 macOS 横幅通知，任务完成时弹出提醒

set -e

echo "🔔 Claude Code Notify 安装中..."

# 1. 复制通知脚本
mkdir -p ~/.claude/scripts
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cp "$SCRIPT_DIR/notify.sh" ~/.claude/scripts/notify.sh
chmod +x ~/.claude/scripts/notify.sh
echo "✅ 脚本已安装到 ~/.claude/scripts/notify.sh"

# 2. 配置 settings.json hooks
SETTINGS_FILE="$HOME/.claude/settings.json"

# 检查文件是否存在
if [ ! -f "$SETTINGS_FILE" ]; then
    echo '{}' > "$SETTINGS_FILE"
fi

# 用 Python 合并 hooks 配置（兼容已有配置）
python3 << 'PYEOF'
import json, os

settings_path = os.path.expanduser("~/.claude/settings.json")

with open(settings_path, "r") as f:
    settings = json.load(f)

if "hooks" not in settings:
    settings["hooks"] = {}

new_hooks = {
    "Stop": [{
        "hooks": [{"type": "command", "command": "bash ~/.claude/scripts/notify.sh"}]
    }],
    "Notification": [{
        "hooks": [{"type": "command", "command": "bash ~/.claude/scripts/notify.sh"}]
    }],
    "SubagentStop": [{
        "hooks": [{"type": "command", "command": "bash ~/.claude/scripts/notify.sh"}]
    }]
}

for event, config in new_hooks.items():
    if event not in settings["hooks"]:
        settings["hooks"][event] = config
        print(f"✅ 已添加 {event} hook")
    else:
        print(f"⏭️  {event} hook 已存在，跳过")

with open(settings_path, "w") as f:
    json.dump(settings, f, indent=2, ensure_ascii=False)
PYEOF

# 3. 测试通知
echo ""
echo "🔔 发送测试通知..."
echo '{"hook_event_name":"Stop","last_assistant_message":"安装成功！Claude Code 通知已就绪 🎉"}' | bash ~/.claude/scripts/notify.sh

echo ""
echo "🎉 安装完成！"
echo "   现在每次 Claude Code 回复完，右上角就会弹出通知。"
