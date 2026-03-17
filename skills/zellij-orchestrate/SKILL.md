---
description: Orchestrate multi-pane terminal workflows in Zellij — spawn processes, send commands, coordinate across panes
---

# Zellij Orchestrate

Coordinate multi-pane terminal workflows from Claude Code.

## Prerequisites

Must be running inside a Zellij session. Check with:

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-detect.sh
```

## Capabilities

### Spawn a command in a new pane

```bash
# Basic — opens to the right by default
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh -- docker logs -f my-container

# Named pane
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --name "backend-logs" -- docker logs -f backend

# Floating pane
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --floating --name "quick-check" -- htop

# Specific direction
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --direction down --name "tests" -- npm test

# With working directory
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --cwd /home/user/project -- make build

# Close when done
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --close-on-exit -- ./run-migration.sh
```

### Send input to another pane

```bash
# Send text to pane in a direction
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-write-to.sh --direction right -- "npm run build"

# Send text + Enter (execute the command)
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-write-to.sh --direction right --enter -- "npm run build"

# Navigate by pane index
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-write-to.sh --pane-index 2 --enter -- "docker restart backend"
```

### Read output from another pane

Use the monitor skill or directly:

```bash
# Navigate, dump, return
zellij action move-focus right
zellij action dump-screen /tmp/right-pane.txt
zellij action move-focus left
cat /tmp/right-pane.txt
```

### Close a pane

```bash
# Close the focused pane
zellij action close-pane

# Navigate to a pane first, then close it
zellij action move-focus down
zellij action close-pane
```

### Toggle pane fullscreen

```bash
zellij action toggle-fullscreen
```

### Toggle floating

```bash
zellij action toggle-floating-panes
```

## Multi-step workflow pattern

For complex workflows that span multiple panes:

1. **Plan** — Determine what panes are needed and what commands they run
2. **Layout** — Either create a layout or spawn panes individually
3. **Execute** — Send commands to each pane
4. **Monitor** — Periodically dump pane contents to check progress
5. **React** — If errors appear, take corrective action
6. **Report** — Summarize results to the user

### Example: Deploy workflow

```bash
# 1. Spawn three panes for deployment stages
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --direction right --name "migrations" -- bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --direction down --name "backend" -- bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --direction down --name "frontend" -- bash

# 2. Send commands to each (with --enter to execute)
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-write-to.sh --direction right --enter -- "cd /app && python manage.py migrate"

# 3. Wait and check progress
sleep 10
zellij action move-focus right
zellij action dump-screen /tmp/migration-output.txt
zellij action move-focus left
grep -q "OK" /tmp/migration-output.txt && echo "Migrations complete"

# 4. Continue to next stage...
```

### Example: Parallel test runner

```bash
# Spawn test runners in parallel
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --name "unit-tests" --direction right -- npm run test:unit
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --name "integration" --direction down -- npm run test:integration
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-spawn.sh --name "e2e" --direction down -- npm run test:e2e

# Monitor all three
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-dump-panes.sh --full --output-dir /tmp/test-results
```

## Tips

- Always return focus to your own pane after navigating
- Use `--close-on-exit` for one-shot commands you don't need to inspect
- Use `--floating` for temporary inspections that shouldn't disrupt the layout
- Name your panes — it makes the Zellij UI readable for the user
- When orchestrating many panes, create a layout first rather than spawning individually
- Check `zj-detect.sh` at the start to ensure you're in a Zellij session

## Limitations

- No direct pane-by-name write support in Zellij CLI (must navigate first)
- `write-chars` sends to the focused pane only
- Race conditions possible when rapidly switching panes and writing
- Add small `sleep` delays between navigation and write operations
