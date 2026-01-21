# Claude Code Notify

Get macOS notifications when Claude Code needs your attention in the terminal.

## Install

```bash
git clone https://github.com/slava-dvc/claude-code-notify.git
cd claude-code-notify
./install.sh
```

## What You Get

Notifications when Claude Code:
- **Finishes a task** - "Ready for next instruction"
- **Needs permission** - "Claude needs permission to continue"
- **Is waiting for input** - "Claude is idle and waiting for input"
- **Has a question** - Shows the question text

## Customize

Change the notification sound:
```bash
export CLAUDE_NOTIFY_SOUND="Ping"  # or Blow, Bottle, Frog, etc.
```

Temporarily disable:
```bash
export CLAUDE_NOTIFY_DISABLED=1
```

Add to your `~/.zshrc` or `~/.bashrc` to persist.

## Uninstall

```bash
cd claude-code-notify
./uninstall.sh
```

## How It Works

Uses [Claude Code hooks](https://docs.anthropic.com/en/docs/claude-code/hooks) to trigger a script on `Stop` and `Notification` events. The script parses the event and sends a native macOS notification via `osascript`.

## Requirements

- macOS
- Python 3 (pre-installed on macOS)
- Claude Code CLI

## License

MIT
