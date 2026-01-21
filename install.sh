#!/bin/bash
set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "Installing Claude Code Notifications..."

# Check macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo -e "${RED}Error: This tool only works on macOS${NC}"
    exit 1
fi

# Paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

# Create directories
mkdir -p "$HOOKS_DIR"

# Copy hook script
cp "$SCRIPT_DIR/hooks/notify.sh" "$HOOKS_DIR/notify.sh"
chmod +x "$HOOKS_DIR/notify.sh"
echo -e "${GREEN}✓${NC} Installed notify.sh to $HOOKS_DIR"

# Configure hooks in settings.json
if [[ -f "$SETTINGS_FILE" ]]; then
    # Backup existing settings
    cp "$SETTINGS_FILE" "$SETTINGS_FILE.backup"
    echo -e "${GREEN}✓${NC} Backed up existing settings to settings.json.backup"

    # Check if hooks already configured
    if grep -q "notify.sh" "$SETTINGS_FILE" 2>/dev/null; then
        echo -e "${YELLOW}!${NC} Hooks already configured in settings.json"
    else
        # Merge hooks into existing settings
        python3 << 'PYTHON' || { echo -e "${RED}Error: Failed to update settings.json${NC}"; exit 1; }
import json
import os
import sys

settings_file = os.path.expanduser("~/.claude/settings.json")

try:
    with open(settings_file, 'r') as f:
        settings = json.load(f)
except json.JSONDecodeError as e:
    print(f"Error: settings.json has invalid JSON syntax: {e}")
    print("Fix the syntax error or restore from settings.json.backup")
    sys.exit(1)
except Exception as e:
    print(f"Error reading settings.json: {e}")
    sys.exit(1)

hook_entry = {
    "hooks": [{"type": "command", "command": "bash ~/.claude/hooks/notify.sh"}]
}

if "hooks" not in settings:
    settings["hooks"] = {}

for event in ["Stop", "Notification"]:
    if event not in settings["hooks"]:
        settings["hooks"][event] = []

    # Check if already exists
    exists = any("notify.sh" in str(h) for h in settings["hooks"][event])
    if not exists:
        settings["hooks"][event].append(hook_entry)

try:
    with open(settings_file, 'w') as f:
        json.dump(settings, f, indent=2)
        f.write('\n')
except Exception as e:
    print(f"Error writing settings.json: {e}")
    sys.exit(1)
PYTHON
        echo -e "${GREEN}✓${NC} Added notification hooks to settings.json"
    fi
else
    # Create new settings.json
    cat > "$SETTINGS_FILE" << 'EOF'
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/notify.sh"
          }
        ]
      }
    ],
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/notify.sh"
          }
        ]
      }
    ]
  }
}
EOF
    echo -e "${GREEN}✓${NC} Created settings.json with notification hooks"
fi

# Test notification
echo ""
echo "Sending test notification..."
osascript -e 'display notification "Installation successful!" with title "Claude Code Notify" sound name "Glass"'
echo -e "${GREEN}✓${NC} Test notification sent"

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo "You'll now get notifications when Claude Code:"
echo "  - Finishes a task"
echo "  - Needs permission"
echo "  - Is waiting for input"
echo ""
echo "Tips:"
echo "  - Change sound: export CLAUDE_NOTIFY_SOUND=\"Ping\""
echo "  - Disable temporarily: export CLAUDE_NOTIFY_DISABLED=1"
echo "  - Uninstall: ./uninstall.sh"
