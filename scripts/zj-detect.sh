#!/usr/bin/env bash
# zj-detect.sh — Check if running inside a Zellij session
# Exit 0 if inside Zellij, 1 if not. Prints session info to stdout.

set -euo pipefail

if [[ -z "${ZELLIJ:-}" ]]; then
  echo '{"inside_zellij": false, "error": "Not running inside a Zellij session. Start one with: zellij"}'
  exit 1
fi

SESSION_NAME="${ZELLIJ_SESSION_NAME:-unknown}"
VERSION=$(zellij --version 2>/dev/null | awk '{print $2}' || echo "unknown")

# Get current layout info
LAYOUT_JSON=$(zellij action dump-layout 2>/dev/null || echo "")

# Count panes from layout dump
PANE_COUNT=0
if command -v zellij &>/dev/null; then
  PANE_COUNT=$(zellij action dump-layout 2>/dev/null | grep -c "pane " || echo "0")
fi

cat <<EOF
{
  "inside_zellij": true,
  "session_name": "$SESSION_NAME",
  "version": "$VERSION",
  "pane_count": $PANE_COUNT
}
EOF
