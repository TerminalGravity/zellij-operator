# Layout Reference

## Included layouts

### `dev.kdl`
A three-column development workspace:
- **files** (20%) — File listing / tree
- **editor** (55%) — Main working area (focused)
- **terminal + output** (25%) — Stacked terminal and output pane

### `monitoring.kdl`
Multi-log monitoring workspace:
- **app-logs** — Primary application logs
- **error-logs** — Error-specific log stream
- **status** — Service status (e.g., `watch docker ps`)
- **secondary-logs** — Additional log stream
- **shell** — Interactive shell (focused)

### `deploy.kdl`
Three-stage deployment workflow:
- **Stage 1 (30%)**: migrations + health checks
- **Stage 2 (40%)**: backend + frontend deployment
- **Stage 3 (30%)**: post-deploy verification + control shell

## Creating custom layouts

### Quick reference

```kdl
layout {
    // Status bar
    pane size=1 borderless=true {
        plugin location="compact-bar"
    }

    // Vertical split (side by side)
    pane split_direction="vertical" {
        pane name="left" size="50%"
        pane name="right" size="50%"
    }
}
```

### Pane properties

| Property | Values | Description |
|---|---|---|
| `name` | `"string"` | Pane label shown in Zellij UI |
| `size` | `"50%"` or `1` | Percentage or fixed lines/cols |
| `split_direction` | `"vertical"`, `"horizontal"` | How children are arranged |
| `focus` | `true` | Initial focus target |
| `borderless` | `true` | Remove pane border |
| `command` | `"cmd"` | Command to run |
| `args` | `"arg1" "arg2"` | Command arguments |
| `cwd` | `"/path"` | Working directory |
| `stacked` | `true` | Accordion-style stacking |

### Tips

- Always name your panes — makes the UI readable and helps Claude Code identify them
- Use percentage sizes for responsive layouts
- Set `focus=true` on the pane where the user should start
- Add a `compact-bar` plugin pane at the top for session info
- Commands with `exec bash` at the end keep the pane open after the command runs

### Saving the current layout

```bash
zellij action dump-layout > my-layout.kdl
```

This captures your current session's layout, including pane sizes and positions. You can edit the output and reuse it.

### Installing layouts permanently

Copy to the Zellij config directory:

```bash
cp my-layout.kdl ~/.config/zellij/layouts/
```

Then launch with:

```bash
zellij --layout my-layout
```
