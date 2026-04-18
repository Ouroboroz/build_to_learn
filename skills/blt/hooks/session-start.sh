#!/usr/bin/env bash
# BLTI SessionStart hook — inject project context at session open.
# stdout is injected into Claude's session context.
# Runs in the project's cwd; exits silently if no .blt/ project is present.

BLT_DIR="$(pwd)/.blt"
STATE="$BLT_DIR/STATE.md"

[ -f "$STATE" ] || exit 0

# Use cut -d: -f2- to handle values that may contain colons (e.g. project names with ":")
# xargs trims surrounding whitespace; tr -d '"' strips optional quotes
_field() { grep "^$1:" "$STATE" | cut -d: -f2- | tr -d '"' | xargs; }

state=$(_field state)
project=$(_field project)
version=$(_field blt_version)
last_updated=$(_field last_updated)
active_phase=$(_field active_phase)

echo "[BLT Context]"

if [ "$state" = "partial" ]; then
  echo "WARNING: STATE.md is in partial state — a previous write was interrupted."
  echo "Run /blt:status to repair before continuing."
  exit 0
fi

echo "Project: $project  |  v$version"

if [ -z "$active_phase" ] || [ "$active_phase" = "none" ]; then
  echo "No active phase. Run /blt:phase to activate one."
else
  phase_dir=$(ls -d "$BLT_DIR/phases/${active_phase}-"* 2>/dev/null | head -1)
  phase_name=$(basename "$phase_dir" 2>/dev/null | sed "s/^${active_phase}-//")

  insights=0
  if [ -f "$phase_dir/INSIGHTS.md" ]; then
    insights=$(grep -c "^[0-9]" "$phase_dir/INSIGHTS.md" 2>/dev/null || echo 0)
  fi

  # Match on $2 (id column) directly — avoids false positives if id digits appear in phase name
  medium=$(awk -F'|' -v id="$active_phase" \
    'NR>2 { gsub(/[[:space:]]/, "", $2); if ($2 == id) { gsub(/[[:space:]]/, "", $5); print $5; exit } }' \
    "$BLT_DIR/PHASES.md" 2>/dev/null)
  hours=$(awk -F'|' -v id="$active_phase" \
    'NR>2 { gsub(/[[:space:]]/, "", $2); if ($2 == id) { gsub(/[[:space:]]/, "", $6); print $6; exit } }' \
    "$BLT_DIR/PHASES.md" 2>/dev/null)

  echo "Active phase: $active_phase — $phase_name  ($medium, ~${hours}h)"
  echo "Insights logged this phase: $insights"
fi

echo "Last updated: $last_updated"
echo ""
echo "Run /blt:status for full project view."

# Load and consume HANDOFF.md if present — delete after loading so it never stales
HANDOFF="$BLT_DIR/HANDOFF.md"
if [ -f "$HANDOFF" ]; then
  echo ""
  echo "--- Session Handoff ---"
  cat "$HANDOFF"
  rm "$HANDOFF"
fi

exit 0
