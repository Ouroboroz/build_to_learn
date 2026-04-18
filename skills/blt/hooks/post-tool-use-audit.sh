#!/usr/bin/env bash
# BLTI PostToolUse audit hook — append write events to .blt/BLT.log.
# Fires on Write, Edit, MultiEdit. Receives JSON payload via stdin.
# Fails silently — never interrupts Claude's work.

BLT_DIR="$(pwd)/.blt"
LOG="$BLT_DIR/BLT.log"

[ -d "$BLT_DIR" ] || exit 0

payload=$(cat)
tool=$(echo "$payload" | python3 -c \
  "import sys,json; d=json.load(sys.stdin); print(d.get('tool_name','unknown'))" 2>/dev/null || echo "unknown")
file=$(echo "$payload" | python3 -c \
  "import sys,json; d=json.load(sys.stdin); inp=d.get('tool_input',{}); \
   print(inp.get('file_path', inp.get('path','unknown')))" 2>/dev/null || echo "unknown")

ts=$(date -u +"%Y-%m-%dT%H:%M:%S")
echo "$ts  PostToolUse:$tool  $file" >> "$LOG" 2>/dev/null || true

exit 0
