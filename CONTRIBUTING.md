# Contributing to zellij-operator

Thanks for your interest in contributing. This project bridges Claude Code and Zellij, and there's a lot of ground to cover.

## How to contribute

1. **Fork** the repository
2. **Create a branch** for your feature or fix
3. **Make your changes** and test them
4. **Submit a pull request** with a clear description

## What we need

### Layouts
Share your Zellij layouts for common workflows. Drop a `.kdl` file in `layouts/` with a comment header explaining what it's for. Good layout contributions:
- Are well-commented
- Use named panes
- Have sensible default sizes
- Include placeholder commands that are easy to customize

### Better pane targeting
Zellij's CLI doesn't support `--pane-name` targeting for `dump-screen` or `write-chars`. This is the biggest limitation. Ideas welcome:
- Workarounds using `dump-layout` parsing
- Feature requests upstream to zellij-org/zellij
- Creative navigation patterns

### Scripts
New scripts in `scripts/` should:
- Have a shebang line (`#!/usr/bin/env bash`)
- Use `set -euo pipefail`
- Check for `$ZELLIJ` env var
- Output JSON where possible (for Claude Code to parse)
- Include a usage comment at the top
- Be executable (`chmod +x`)

### Skills
Skills in `skills/*/SKILL.md` follow the Claude Code plugin format:
- YAML frontmatter with `description`
- Clear instructions Claude Code can follow
- Reference scripts via `${CLAUDE_PLUGIN_ROOT}/scripts/`
- Document limitations honestly

### Documentation
- Tutorials and walkthroughs
- Screencasts / GIFs showing the plugin in action
- Tips for specific use cases (Docker, k8s, CI, etc.)

## Testing

Currently testing is manual:

1. Install the plugin locally in Claude Code
2. Start a Zellij session
3. Launch Claude Code inside it
4. Try the skills and verify they work

We'd love help setting up automated testing. The challenge is that testing requires both a Zellij session and a Claude Code instance.

## Code style

- Shell scripts: bash, `set -euo pipefail`, shellcheck-clean
- KDL layouts: consistent indentation (2 or 4 spaces), commented
- Markdown: clear, concise, no filler

## Issues

Before submitting an issue:
- Check if it's a Zellij limitation vs. a plugin bug
- Include your Zellij version (`zellij --version`)
- Include your Claude Code version
- Describe what you expected vs. what happened

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
