#!/usr/bin/env bash
# zj-spawn.sh — Spawn a command in a new Zellij pane
# Usage: zj-spawn.sh [OPTIONS] -- COMMAND [ARGS...]
#
# Options:
#   --name NAME        Name the new pane
#   --floating         Open as a floating pane
#   --direction DIR    Direction: right, down
#   --cwd DIR          Working directory for the new pane
#   --close-on-exit    Close the pane when the command exits
#   --stacked          Open as a stacked pane

set -euo pipefail

if [[ -z "${ZELLIJ:-}" ]]; then
  echo "Error: Not inside a Zellij session" >&2
  exit 1
fi

ARGS=()
CMD_ARGS=()
PARSING_CMD=false

while [[ $# -gt 0 ]]; do
  if $PARSING_CMD; then
    CMD_ARGS+=("$1")
    shift
    continue
  fi
  case "$1" in
    --) PARSING_CMD=true; shift ;;
    --name) ARGS+=("--name" "$2"); shift 2 ;;
    --floating) ARGS+=("--floating"); shift ;;
    --direction) ARGS+=("--direction" "$2"); shift 2 ;;
    --cwd) ARGS+=("--cwd" "$2"); shift 2 ;;
    --close-on-exit) ARGS+=("--close-on-exit"); shift ;;
    --stacked) ARGS+=("--stacked"); shift ;;
    *) echo "Unknown option: $1 (use -- before the command)" >&2; exit 1 ;;
  esac
done

if [[ ${#CMD_ARGS[@]} -eq 0 ]]; then
  echo "Usage: zj-spawn.sh [OPTIONS] -- COMMAND [ARGS...]" >&2
  exit 1
fi

zellij action new-pane "${ARGS[@]}" -- "${CMD_ARGS[@]}"
