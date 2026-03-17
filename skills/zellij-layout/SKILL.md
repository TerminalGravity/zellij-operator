---
description: Create, apply, and manage Zellij layouts — build terminal workspaces from natural language descriptions
---

# Zellij Layout

Create and apply Zellij layouts dynamically within the current session.

## Prerequisites

Must be running inside a Zellij session. Check with:

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-detect.sh
```

## Layout format

Zellij uses KDL (KDL Document Language) for layouts. Here's the structure:

```kdl
layout {
    pane split_direction="vertical" {
        pane name="editor" size="60%" {
            cwd "/path/to/project"
        }
        pane split_direction="horizontal" size="40%" {
            pane name="terminal" focus=true
            pane name="logs" {
                command "tail"
                args "-f" "/var/log/syslog"
            }
        }
    }
}
```

### Key elements

- `pane` — A terminal pane. Can contain a command or be an interactive shell.
- `name="X"` — Give the pane a label (shown in Zellij UI).
- `split_direction="vertical|horizontal"` — How child panes are arranged.
- `size="60%"` or `size=1` — Pane size as percentage or fixed lines/columns.
- `focus=true` — Which pane gets initial focus.
- `command "cmd"` + `args "arg1" "arg2"` — Run a command in the pane.
- `cwd "/path"` — Set working directory.
- `borderless=true` — Remove pane borders.
- `stacked=true` — Stack panes (accordion style).

### Status bar

```kdl
pane size=1 borderless=true {
    plugin location="compact-bar"
}
```

### Floating panes

```kdl
floating_panes {
    pane name="quick-terminal" {
        x "10%"
        y "10%"
        width "80%"
        height "80%"
    }
}
```

## Applying layouts

### As a new tab in the current session

Write the layout to a temp file, then apply:

```bash
cat > /tmp/my-layout.kdl << 'KDL'
layout {
    pane split_direction="vertical" {
        pane name="left"
        pane name="right"
    }
}
KDL
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-apply-layout.sh /tmp/my-layout.kdl
```

### Using built-in layouts

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/zj-apply-layout.sh --name default
```

### Starter layouts included with this plugin

The `layouts/` directory contains ready-to-use layouts:

- `${CLAUDE_PLUGIN_ROOT}/layouts/dev.kdl` — Editor + terminal + file browser
- `${CLAUDE_PLUGIN_ROOT}/layouts/monitoring.kdl` — Multi-log viewer with status
- `${CLAUDE_PLUGIN_ROOT}/layouts/deploy.kdl` — Three-stage deployment workflow

### Save current layout

```bash
zellij action dump-layout > /tmp/saved-layout.kdl
```

## Workflow

When the user asks for a layout:

1. Understand what panes they need and how they should be arranged
2. Generate valid KDL layout syntax
3. Write it to a temp file
4. Apply it with `zj-apply-layout.sh`
5. Optionally save it to `~/.config/zellij/layouts/` for reuse

## Common patterns

### Side-by-side with logs
```kdl
layout {
    pane split_direction="vertical" {
        pane name="work" size="60%" focus=true
        pane name="logs" size="40%" {
            command "tail"
            args "-f" "app.log"
        }
    }
}
```

### Three-column
```kdl
layout {
    pane split_direction="vertical" {
        pane name="left" size="33%"
        pane name="center" size="34%" focus=true
        pane name="right" size="33%"
    }
}
```

### Grid (2x2)
```kdl
layout {
    pane split_direction="vertical" {
        pane split_direction="horizontal" size="50%" {
            pane name="top-left"
            pane name="bottom-left"
        }
        pane split_direction="horizontal" size="50%" {
            pane name="top-right"
            pane name="bottom-right"
        }
    }
}
```
