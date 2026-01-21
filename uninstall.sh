#!/bin/bash
set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "Uninstalling Claude Code Notifications..."

CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

# Remove hook script
if [[ -f "$HOOKS_DIR/notify.sh" ]]; then
    rm "$HOOKS_DIR/notify.sh"
    echo -e "${GREEN}✓${NC} Removed notify.sh"
else
    echo -e "${YELLOW}!${NC} notify.sh not found"
fi

# Remove hooks from settings.json
RED='\033[0;31m'
if [[ -f "$SETTINGS_FILE" ]]; then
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
    print("You may need to manually edit the file to remove notify.sh hooks")
    sys.exit(1)
except Exception as e:
    print(f"Error reading settings.json: {e}")
    sys.exit(1)

if "hooks" in settings:
    for event in ["Stop", "Notification"]:
        if event in settings["hooks"]:
            # Filter out notify.sh hooks
            settings["hooks"][event] = [
                h for h in settings["hooks"][event]
                if "notify.sh" not in str(h)
            ]
            # Remove empty arrays
            if not settings["hooks"][event]:
                del settings["hooks"][event]

    # Remove empty hooks object
    if not settings["hooks"]:
        del settings["hooks"]

try:
    with open(settings_file, 'w') as f:
        json.dump(settings, f, indent=2)
        f.write('\n')
except Exception as e:
    print(f"Error writing settings.json: {e}")
    sys.exit(1)
PYTHON
    echo -e "${GREEN}✓${NC} Removed hooks from settings.json"
fi

echo ""
echo -e "${GREEN}Uninstall complete!${NC}"
