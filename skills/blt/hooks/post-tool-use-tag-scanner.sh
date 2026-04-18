#!/usr/bin/env bash
# BLTI PostToolUse tag scanner — capture # BLT: inline comments as insights.
# Fires on Read tool calls for files in src/ or notebooks/.
# Receives JSON payload via stdin.
# Lowest-friction insight capture: user writes a comment, it auto-logs.

BLT_DIR="$(pwd)/.blt"

[ -d "$BLT_DIR" ] || exit 0

payload=$(cat)
file=$(echo "$payload" | python3 -c \
  "import sys,json; d=json.load(sys.stdin); inp=d.get('tool_input',{}); \
   print(inp.get('file_path',''))" 2>/dev/null || echo "")

# Only scan src/ and notebooks/
[[ "$file" == */src/* || "$file" == */notebooks/* ]] || exit 0
[ -f "$file" ] || exit 0

# Read insight_tag from config (default: BLT:)
CONFIG="$HOME/.blti/config.yaml"
tag="BLT:"
if [ -f "$CONFIG" ]; then
  configured=$(grep "^insight_tag:" "$CONFIG" | cut -d: -f2- | tr -d '"' | xargs)
  [ -n "$configured" ] && tag="$configured"
fi

# Find active phase INSIGHTS.md
state=$(grep "^state:" "$BLT_DIR/STATE.md" 2>/dev/null | cut -d: -f2- | xargs)
[ "$state" = "valid" ] || exit 0

active_phase=$(grep "^active_phase:" "$BLT_DIR/STATE.md" | cut -d: -f2- | xargs)
[ -z "$active_phase" ] || [ "$active_phase" = "none" ] && exit 0

phase_dir=$(ls -d "$BLT_DIR/phases/${active_phase}-"* 2>/dev/null | head -1)
[ -d "$phase_dir" ] || exit 0

INSIGHTS="$phase_dir/INSIGHTS.md"
ts=$(date -u +"%Y-%m-%dT%H:%M:%S")

# Use Python for the file scan and in-place marking — avoids sed -i portability issues
# (sed -i behaves differently on macOS vs Linux)
python3 - <<PYTHON
import re, sys

tag = "$tag"
ts = "$ts"
insights_path = "$INSIGHTS"
source_path = "$file"

with open(source_path, "r") as f:
    lines = f.readlines()

new_insights = []
modified_lines = list(lines)
pattern = re.compile(r"#\s*" + re.escape(tag) + r"\s*(.*)")
captured_marker = "# [captured]"

for i, line in enumerate(lines):
    if captured_marker in line:
        continue
    m = pattern.search(line)
    if m:
        insight = m.group(1).strip()
        new_insights.append(f"{ts}  [code-tag]  {insight}\n")
        new_insights.append(f"                              {source_path}:{i+1}\n")
        # Mark line as captured so it never double-logs
        modified_lines[i] = line.rstrip("\n") + f"  {captured_marker}\n"

if new_insights:
    with open(insights_path, "a") as f:
        f.writelines(new_insights)
    with open(source_path, "w") as f:
        f.writelines(modified_lines)
PYTHON

exit 0
