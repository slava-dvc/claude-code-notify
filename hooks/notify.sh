#!/bin/bash
# Claude Code Notification Hook
# Sends macOS notifications when Claude needs attention

# Skip if notifications disabled
[[ "$CLAUDE_NOTIFY_DISABLED" == "1" ]] && exit 0

# Read input from stdin
input=$(cat)

# Parse JSON without jq (bash-only)
get_json_value() {
    echo "$input" | grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | sed 's/.*: *"\([^"]*\)".*/\1/' | head -1
}

# Escape special characters for AppleScript
escape_for_applescript() {
    echo "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

event=$(get_json_value "hook_event_name")
notification_type=$(get_json_value "notification_type")
message=$(get_json_value "message")

# Default sound (configurable via CLAUDE_NOTIFY_SOUND)
sound="${CLAUDE_NOTIFY_SOUND:-Glass}"

case "$event" in
  "Stop")
    title="Claude Finished"
    body="Ready for next instruction"
    ;;
  "Notification")
    case "$notification_type" in
      "permission_prompt")
        title="Permission Needed"
        body="${message:-Claude needs permission to continue}"
        ;;
      "idle_prompt")
        title="Waiting for You"
        body="Claude is idle and waiting for input"
        ;;
      "elicitation_dialog")
        title="Input Needed"
        body="${message:-Claude has a question}"
        ;;
      "auth_success")
        title="Auth Complete"
        body="Authentication successful"
        ;;
      *)
        title="Claude Code"
        body="${message:-Notification}"
        ;;
    esac
    ;;
  *)
    title="Claude Code"
    body="${message:-Needs attention}"
    ;;
esac

# Escape for safe AppleScript execution
title=$(escape_for_applescript "$title")
body=$(escape_for_applescript "$body")
sound=$(escape_for_applescript "$sound")

# Send macOS notification
osascript -e "display notification \"$body\" with title \"$title\" sound name \"$sound\"" 2>/dev/null

exit 0
