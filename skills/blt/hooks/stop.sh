#!/usr/bin/env bash
# BLTI Stop hook — write HANDOFF.md with factual session context, nudge user to log insights.
# Fires when Claude finishes responding.
# stdout is appended to Claude's response (insight nudge only).
# HANDOFF.md contains only data the hook can derive — no Claude-filled placeholders.

BLT_DIR="$(pwd)/.blt"
STATE="$BLT_DIR/STATE.md"

[ -f "$STATE" ] || exit 0

_field() { grep "^$1:" "$STATE" | cut -d: -f2- | tr -d '"' | xargs; }

state=$(_field state)
[ "$state" = "valid" ] || exit 0

active_phase=$(_field active_phase)
[ -z "$active_phase" ] || [ "$active_phase" = "none" ] && exit 0

# Only fire during active build phases — not during /blt:review, /blt:complete, /blt:skip
phase_status=$(awk -F'|' -v id="$active_phase" \
  'NR>2 { gsub(/[[:space:]]/, "", $2); if ($2 == id) { gsub(/[[:space:]]/, "", $4); print $4; exit } }' \
  "$BLT_DIR/PHASES.md" 2>/dev/null)
[ "$phase_status" = "active" ] || exit 0

project=$(_field project)
phase_dir=$(ls -d "$BLT_DIR/phases/${active_phase}-"* 2>/dev/null | head -1)
phase_name=$(basename "$phase_dir" 2>/dev/null | sed "s/^${active_phase}-//")
ts=$(date -u +"%Y-%m-%dT%H:%M:%S")

# Last 3 log entries — gives the next session concrete recent context
recent=""
if [ -f "$BLT_DIR/BLT.log" ]; then
  recent=$(tail -3 "$BLT_DIR/BLT.log")
fi

cat > "$BLT_DIR/HANDOFF.md" << EOF
# BLT Session Handoff
Generated: $ts

## Where You Were
Project: $project
Active phase: $active_phase — $phase_name
Phase status: $phase_status

## Recent Activity
$recent
EOF

# Insight nudge — only if no insight logged in the last 20 minutes
INSIGHTS="$phase_dir/INSIGHTS.md"
should_nudge=true

if [ -f "$INSIGHTS" ]; then
  last_ts=$(grep "^[0-9]" "$INSIGHTS" | tail -1 | grep -o "^[0-9T:-]*" || echo "")
  if [ -n "$last_ts" ]; then
    last_epoch=$(date -d "$last_ts" +%s 2>/dev/null || echo 0)
    now_epoch=$(date +%s)
    mins_since=$(( (now_epoch - last_epoch) / 60 ))
    [ "$mins_since" -le 20 ] && should_nudge=false
  fi
fi

if $should_nudge; then
  echo ""
  echo "Something click? Drop a \`# BLT:\` comment in your code or run \`/blt:insight \"...\"\`"
fi

exit 0
