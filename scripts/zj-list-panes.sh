#!/usr/bin/env bash
# zj-list-panes.sh — List all panes in the current Zellij session
# Outputs JSON array of pane info extracted from layout dump.

set -euo pipefail

if [[ -z "${ZELLIJ:-}" ]]; then
  echo '{"error": "Not inside a Zellij session"}'
  exit 1
fi

# Dump the current layout and extract pane information
LAYOUT=$(zellij action dump-layout 2>/dev/null)

if [[ -z "$LAYOUT" ]]; then
  echo '{"error": "Could not dump layout", "panes": []}'
  exit 1
fi

# Parse pane names and commands from the KDL layout dump
echo "$LAYOUT" | awk '
BEGIN { print "["; first=1 }
/pane / {
  name=""; cmd=""; focus="false"
  if (match($0, /name="[^"]*"/)) {
    name=substr($0, RSTART+6, RLENGTH-7)
  }
  if (match($0, /command="[^"]*"/)) {
    cmd=substr($0, RSTART+9, RLENGTH-10)
  }
  if ($0 ~ /focus=true/) {
    focus="true"
  }
  if (name != "" || cmd != "") {
    if (!first) printf ","
    printf "\n  {\"name\": \"%s\", \"command\": \"%s\", \"focused\": %s}", name, cmd, focus
    first=0
  }
}
END { print "\n]" }
'
