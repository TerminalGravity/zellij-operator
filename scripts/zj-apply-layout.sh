#!/usr/bin/env bash
# zj-apply-layout.sh — Apply a KDL layout file to the current Zellij session
# Usage: zj-apply-layout.sh LAYOUT_FILE
#        zj-apply-layout.sh --name BUILTIN_LAYOUT
#
# Applies the layout as a new tab in the current session.
#
# Options:
#   --name NAME    Use a named layout from Zellij's layout directory
#   FILE           Path to a .kdl layout file

set -euo pipefail

if [[ -z "${ZELLIJ:-}" ]]; then
  echo "Error: Not inside a Zellij session" >&2
  exit 1
fi

LAYOUT_NAME=""
LAYOUT_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) LAYOUT_NAME="$2"; shift 2 ;;
    *) LAYOUT_FILE="$1"; shift ;;
  esac
done

if [[ -n "$LAYOUT_FILE" ]]; then
  if [[ ! -f "$LAYOUT_FILE" ]]; then
    echo "Error: Layout file not found: $LAYOUT_FILE" >&2
    exit 1
  fi
  # Read layout and apply via stdin
  LAYOUT_CONTENT=$(cat "$LAYOUT_FILE")
  zellij action new-tab --layout-dir "$(dirname "$LAYOUT_FILE")" --layout "$(basename "$LAYOUT_FILE")" 2>/dev/null \
    || zellij --layout "$LAYOUT_FILE" 2>/dev/null \
    || echo "Error: Could not apply layout. Try: zellij action new-tab -l $LAYOUT_FILE"
elif [[ -n "$LAYOUT_NAME" ]]; then
  zellij action new-tab --layout "$LAYOUT_NAME" 2>/dev/null \
    || echo "Error: Layout '$LAYOUT_NAME' not found in Zellij layout directory"
else
  echo "Usage: zj-apply-layout.sh [--name LAYOUT_NAME | LAYOUT_FILE]" >&2
  exit 1
fi
