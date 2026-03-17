# zellij-operator

Give Claude Code full control of your Zellij terminal sessions.

Monitor panes, spawn commands, apply layouts, and orchestrate multi-pane workflows — all from a single Claude Code conversation.

## What it does

**zellij-operator** is a Claude Code plugin that bridges the gap between AI coding agents and terminal multiplexers. When Claude Code runs inside a Zellij session, this plugin lets it:

- **Monitor** — Read the contents of any named pane. Watch logs, check build output, scrape test results.
- **Layout** — Create and apply Zellij layouts dynamically. Spin up a monitoring dashboard, a dev environment, or a custom workspace in one command.
- **Orchestrate** — Spawn processes in new panes, send input to running panes, and coordinate multi-step terminal workflows across your entire session.

No WASM. No Rust compilation. Just shell scripts and Claude Code skills that work out of the box.

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) (latest)
- [Zellij](https://zellij.dev/) 0.40+
- Claude Code must be running **inside** a Zellij session

## Install

```bash
# Add the marketplace (one-time)
/plugin marketplace add TerminalGravity/zellij-operator

# Install the plugin
/plugin install zellij-operator@terminal-gravity
```

Or install directly from GitHub:

```bash
/plugin install gh:TerminalGravity/zellij-operator
```

## Skills

### `/zj-monitor` — Read pane contents

Ask Claude Code to read what's happening in other panes:

```
Read the backend-logs pane and tell me if there are any errors
```

```
Summarize what's in all visible panes
```

```
Watch the test-runner pane and let me know when tests finish
```

### `/zj-layout` — Manage layouts

Create and apply Zellij layouts from natural language:

```
Create a layout with three panes: docker logs on top, shell on bottom-left, htop on bottom-right
```

```
Apply the dev-server layout
```

```
Save the current layout as "monitoring"
```

### `/zj-orchestrate` — Multi-pane workflows

Coordinate commands across panes:

```
Start the backend in one pane, frontend in another, and tail both logs in a third
```

```
Run the test suite and if it fails, open the failing test file in a new pane
```

```
Deploy to staging: run migrations in one pane, deploy backend in another, deploy frontend in a third, and monitor all three
```

## How it works

zellij-operator uses Zellij's CLI action API (`zellij action`) to control the session from within. No WASM plugins, no external daemons — just the `zellij` binary that's already on your PATH.

| Capability | Mechanism |
|---|---|
| Read pane contents | `zellij action dump-screen` |
| Navigate panes | `zellij action move-focus`, `focus-next-pane` |
| Send input to panes | `zellij action write-chars` |
| Spawn new panes | `zellij action new-pane -- <command>` |
| Apply layouts | `zellij action new-tabs-with-layout` |
| List pane info | `zellij action dump-layout` |

### Detection

The plugin's scripts check for the `ZELLIJ` and `ZELLIJ_SESSION_NAME` environment variables. If Claude Code isn't running inside Zellij, the skills will tell you and suggest how to start.

## Layouts

The `layouts/` directory includes starter layouts you can use or customize:

- `dev.kdl` — Editor + terminal + file tree
- `monitoring.kdl` — Multi-log viewer with status bar
- `deploy.kdl` — Three-stage deployment workflow

See [docs/layouts.md](docs/layouts.md) for the full reference.

## Scripts

All shell scripts live in `scripts/` and can be used standalone:

| Script | Purpose |
|---|---|
| `zj-detect.sh` | Check if running in Zellij, report session info |
| `zj-dump-panes.sh` | Dump all pane contents to files |
| `zj-list-panes.sh` | List all panes with names and IDs |
| `zj-spawn.sh` | Spawn a command in a new pane |
| `zj-write-to.sh` | Send input to a specific pane by name |
| `zj-apply-layout.sh` | Apply a KDL layout file |

## Contributing

This is an open source project and contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

### Areas we need help with

- **More layouts** — Share your Zellij layouts for common workflows
- **Better pane targeting** — Zellij's CLI doesn't support direct pane-by-name addressing yet; workarounds welcome
- **Integration tests** — Testing Claude Code plugins inside Zellij sessions
- **Documentation** — Tutorials, screencasts, examples
- **Language support** — If Zellij adds non-Rust plugin SDKs, we could build a native WASM bridge

### Development

```bash
git clone https://github.com/TerminalGravity/zellij-operator.git
cd zellij-operator

# Test locally with Claude Code
/plugin marketplace add ./
/plugin install zellij-operator@zellij-operator
```

## License

MIT — see [LICENSE](LICENSE).
