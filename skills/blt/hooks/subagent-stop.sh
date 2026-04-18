#!/usr/bin/env bash
# BLTI SubagentStop hook — validate subagent output before primary agent merges.
# Exit 0 = pass. Exit 2 = fail (primary agent reruns that specific subagent only).
# This is the safety net for silent subagent failures.

BLT_DIR="$(pwd)/.blt"
errors=""

# Subagent A — code scaffold: all .py files must parse cleanly
if [ -d "$(pwd)/src" ]; then
  while IFS= read -r pyfile; do
    if ! python3 -m py_compile "$pyfile" 2>/dev/null; then
      errors="$errors\n  Syntax error: $pyfile"
    fi
  done < <(find "$(pwd)/src" -name "*.py" 2>/dev/null)
fi

# Subagent B — viz scaffold: viz/ must be non-empty
if [ -d "$(pwd)/viz" ]; then
  if [ -z "$(ls -A "$(pwd)/viz" 2>/dev/null)" ]; then
    errors="$errors\n  viz/ directory is empty"
  fi
fi

# Subagent C — phase docs: every phase in PHASES.md must have a non-empty BUILD.md
if [ -f "$BLT_DIR/PHASES.md" ]; then
  while IFS= read -r id; do
    [ -z "$id" ] && continue
    build=$(ls "$BLT_DIR/phases/${id}-"*/BUILD.md 2>/dev/null | head -1)
    if [ -z "$build" ] || [ ! -s "$build" ]; then
      errors="$errors\n  Missing or empty BUILD.md for phase $id"
    fi
  done < <(awk -F'|' 'NR>2 && $2~/[0-9]/ {gsub(/ /,"",$2); print $2}' "$BLT_DIR/PHASES.md" 2>/dev/null)
fi

# Complete subagents — each phase-XX-summary.md in tmp/ must be non-empty
if [ -d "$BLT_DIR/tmp" ]; then
  for f in "$BLT_DIR/tmp"/phase-*-summary.md; do
    [ -f "$f" ] || continue
    if [ ! -s "$f" ]; then
      errors="$errors\n  Empty summary: $(basename "$f")"
    fi
  done
fi

if [ -n "$errors" ]; then
  printf "BLTI SubagentStop validation failed:%b\n" "$errors" >&2
  exit 2
fi

exit 0
