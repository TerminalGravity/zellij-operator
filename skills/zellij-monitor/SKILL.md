---
description: Read and monitor Zellij pane contents — view logs, check output, watch for errors across all terminal panes
---

# Zellij Monitor

Read the contents of panes in the current Zellij session.

## Prerequisites

You must be running inside a Zellij session. Check with:

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-detect.sh
```

If not inside Zellij, tell the user to start Claude Code inside a Zellij session:
```
zellij --session my-session
# then launch Claude Code inside it
```

## Capabilities

### List all panes

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-list-panes.sh
```

Returns JSON with pane names, commands, and focus state.

### Dump a single pane (focused)

```bash
# Dump the currently focused pane to a file
zellij action dump-screen /tmp/pane-output.txt
cat /tmp/pane-output.txt

# With full scrollback
zellij action dump-screen --full /tmp/pane-output.txt
cat /tmp/pane-output.txt
```

### Dump all panes

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-dump-panes.sh --full
# Returns JSON with output directory path
# Then read individual pane files from that directory
```

### Read a specific pane by navigating to it

Since Zellij doesn't support pane-by-name targeting in the CLI, navigate first:

```bash
# Move to a pane in a specific direction
zellij action move-focus down
zellij action dump-screen /tmp/target-pane.txt
cat /tmp/target-pane.txt

# Return to original pane
zellij action move-focus up
```

### Watch for patterns

To check if a pane contains specific output (errors, completion messages):

```bash
zellij action dump-screen /tmp/check.txt
grep -i "error\|exception\|failed\|panic" /tmp/check.txt
```

## Workflow

1. First, detect if inside Zellij and list available panes
2. Navigate to the target pane or dump all panes
3. Read the dumped content
4. Report findings to the user
5. Always return focus to the pane where Claude Code is running

## Limitations

- Pane targeting is by navigation (direction or index), not by name
- `dump-screen` captures terminal text, not ANSI colors
- Plugin panes (status bar, etc.) cannot be dumped
- Very long scrollback with `--full` may be slow
