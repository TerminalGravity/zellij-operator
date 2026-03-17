#!/usr/bin/env bash
# zj-write-to.sh — Send input to a pane by navigating to it
# Usage: zj-write-to.sh --direction DIR TEXT
#        zj-write-to.sh --pane-index N TEXT
#
# Since Zellij CLI doesn't support direct pane-by-name targeting,
# this navigates to the target pane, writes, then returns.
#
# Options:
#   --direction DIR     Navigate direction first: left, right, up, down
#   --pane-index N      Focus the Nth pane (0-indexed, cycles through panes)
#   --enter             Send Enter after the text
#   --stay              Don't return to the original pane

set -euo pipefail

if [[ -z "${ZELLIJ:-}" ]]; then
  echo "Error: Not inside a Zellij session" >&2
  exit 1
fi

DIRECTION=""
PANE_INDEX=""
SEND_ENTER=false
STAY=false
TEXT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --direction) DIRECTION="$2"; shift 2 ;;
    --pane-index) PANE_INDEX="$2"; shift 2 ;;
    --enter) SEND_ENTER=true; shift ;;
    --stay) STAY=true; shift ;;
    --) shift; TEXT="$*"; break ;;
    *) TEXT="$*"; break ;;
  esac
done

if [[ -z "$TEXT" ]]; then
  echo "Usage: zj-write-to.sh [--direction DIR | --pane-index N] [--enter] TEXT" >&2
  exit 1
fi

# Navigate to target pane
if [[ -n "$DIRECTION" ]]; then
  zellij action move-focus "$DIRECTION"
  sleep 0.05
elif [[ -n "$PANE_INDEX" ]]; then
  for ((i=0; i<PANE_INDEX; i++)); do
    zellij action focus-next-pane
    sleep 0.05
  done
fi

# Write the text
zellij action write-chars "$TEXT"

# Optionally send Enter
if $SEND_ENTER; then
  zellij action write 13  # Enter key
fi

# Return to original pane unless --stay
if ! $STAY; then
  if [[ -n "$DIRECTION" ]]; then
    # Reverse the direction
    case "$DIRECTION" in
      left)  zellij action move-focus right ;;
      right) zellij action move-focus left ;;
      up)    zellij action move-focus down ;;
      down)  zellij action move-focus up ;;
    esac
  elif [[ -n "$PANE_INDEX" ]]; then
    # Cycle back (total panes - index times)
    # This is imprecise — best-effort return
    zellij action focus-previous-pane
  fi
fi
