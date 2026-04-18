#!/usr/bin/env bash
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPTS_DIR="$REPO_ROOT/scripts"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILL_DEST="$CLAUDE_DIR/skills/blt"

# --- Hooks (before removing skill, so the hooks-dir path is still resolvable) ---
bash "$SCRIPTS_DIR/uninstall-hooks.sh" "$SKILL_DEST/hooks" "$CLAUDE_DIR/settings.json"

# --- Skill ---
if [ -e "$SKILL_DEST" ] || [ -L "$SKILL_DEST" ]; then
  rm -rf "$SKILL_DEST"
  echo "Skill removed."
else
  echo "BLT skill not found at $SKILL_DEST — skipping."
fi

echo ""
echo "BLT uninstalled."
echo "Project .blt/ directories and ~/.blti/config.yaml are untouched."
