#!/usr/bin/env bash
# zj-dump-panes.sh — Dump the screen contents of all panes to a temp directory
# Usage: zj-dump-panes.sh [--full] [--output-dir DIR]
#
# Navigates through each pane, dumps its screen content, then returns to the
# original pane. Outputs the directory path where dumps were saved.
#
# --full    Include full scrollback (not just visible area)
# --output-dir DIR   Write dumps to this directory (default: mktemp -d)

set -euo pipefail

FULL_FLAG=""
OUTPUT_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --full) FULL_FLAG="--full"; shift ;;
    --output-dir) OUTPUT_DIR="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "${ZELLIJ:-}" ]]; then
  echo '{"error": "Not inside a Zellij session"}'
  exit 1
fi

OUTPUT_DIR="${OUTPUT_DIR:-$(mktemp -d /tmp/zj-dump-XXXXXX)}"
mkdir -p "$OUTPUT_DIR"

# Get the total pane count by cycling through them
# Strategy: dump current, move to next, dump, repeat until we're back
PANE_INDEX=0
MAX_PANES=20  # safety limit

while [[ $PANE_INDEX -lt $MAX_PANES ]]; do
  DUMP_FILE="$OUTPUT_DIR/pane-${PANE_INDEX}.txt"
  
  # Dump current pane
  if zellij action dump-screen $FULL_FLAG "$DUMP_FILE" 2>/dev/null; then
    # Check if file has content
    if [[ ! -s "$DUMP_FILE" ]]; then
      rm -f "$DUMP_FILE"
    fi
  fi
  
  # Move to next pane
  zellij action focus-next-pane 2>/dev/null
  PANE_INDEX=$((PANE_INDEX + 1))
  
  # Small delay to let Zellij update focus
  sleep 0.1
  
  # Dump to a temp file to check if we've looped back
  if [[ $PANE_INDEX -gt 1 ]]; then
    TEMP_CHECK=$(mktemp)
    zellij action dump-screen "$TEMP_CHECK" 2>/dev/null
    if [[ -f "$OUTPUT_DIR/pane-0.txt" ]] && diff -q "$TEMP_CHECK" "$OUTPUT_DIR/pane-0.txt" &>/dev/null; then
      rm -f "$TEMP_CHECK"
      break
    fi
    rm -f "$TEMP_CHECK"
  fi
done

# Output results
FILE_COUNT=$(ls -1 "$OUTPUT_DIR"/pane-*.txt 2>/dev/null | wc -l)
echo "{\"output_dir\": \"$OUTPUT_DIR\", \"panes_dumped\": $FILE_COUNT}"

# Also print a summary of each file
for f in "$OUTPUT_DIR"/pane-*.txt; do
  [[ -f "$f" ]] || continue
  BASENAME=$(basename "$f")
  LINES=$(wc -l < "$f")
  PREVIEW=$(head -1 "$f" | cut -c1-80)
  echo "  $BASENAME: ${LINES} lines — $PREVIEW"
done
