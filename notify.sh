#!/bin/bash
# macOS notification for Claude Code hooks (pure osascript — no terminal-notifier needed)
# Clicking the notification activates VS Code window
# Reads event type from stdin JSON (Claude Code sends hook data via stdin)
# IMPORTANT: stdout must be empty for Stop hooks (Claude Code parses stdout as decision JSON)

export PYTHONIOENCODING=utf-8
export LANG=en_US.UTF-8
DEBUG_LOG="/tmp/claude-notify-debug.log"

# Read stdin once and save to variable
STDIN_DATA=$(cat)

# Log raw input
echo "[$(date)] Hook triggered" >> "$DEBUG_LOG" 2>/dev/null

# Parse event type
EVENT=$(echo "$STDIN_DATA" | /usr/bin/python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('hook_event_name','Stop'))" 2>/dev/null || echo "Stop")

# Parse last assistant message, truncate to ~60 chars
LAST_MSG=$(echo "$STDIN_DATA" | /usr/bin/python3 -c "
import sys,json
d=json.load(sys.stdin)
msg = d.get('last_assistant_message','')
if len(msg) > 60:
    msg = msg[:60].rsplit(' ',1)[0].rsplit('，',1)[0].rsplit(',',1)[0] + '…'
print(msg)
" 2>/dev/null || echo "")

echo "[$(date)] Event: $EVENT, MSG: $LAST_MSG" >> "$DEBUG_LOG" 2>/dev/null

if [ "$EVENT" = "Notification" ]; then
    TITLE="Claude Code · 需要确认"
    MSG="${LAST_MSG:-需要你确认或注意}"
    SND="Ping"
    SUBTITLE="点击回到 VS Code"
else
    TITLE="Claude Code · 任务完成"
    MSG="${LAST_MSG:-任务已完成，请查看结果}"
    SND="Glass"
    SUBTITLE="点击回到 VS Code"
fi

# Use osascript for native macOS notifications (no extra permissions needed)
/usr/bin/osascript -e "display notification \"$MSG\" with title \"$TITLE\" subtitle \"$SUBTITLE\" sound name \"$SND\""

echo "[$(date)] osascript sent: $TITLE | $MSG ($SND)" >> "$DEBUG_LOG" 2>/dev/null

# Ensure stdout is completely empty for Claude Code (no decision JSON = allow stop)
