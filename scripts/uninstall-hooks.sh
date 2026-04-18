#!/usr/bin/env bash
# Remove BLTI hooks from ~/.claude/settings.json.
# Can be run standalone to remove hooks without uninstalling the skill.
#
# Usage:
#   scripts/uninstall-hooks.sh                        # uses defaults
#   scripts/uninstall-hooks.sh <hooks-dir> <settings> # explicit paths
set -e

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
HOOKS_DIR="${1:-$CLAUDE_DIR/skills/blt/hooks}"
SETTINGS="${2:-$CLAUDE_DIR/settings.json}"

if [ ! -f "$SETTINGS" ]; then
  echo "No settings.json found at $SETTINGS — nothing to do."
  exit 0
fi

echo "Removing BLTI hooks from $SETTINGS..."

python3 - <<PYTHON
import json

settings_path = "$SETTINGS"
hooks_dir = "$HOOKS_DIR"

with open(settings_path) as f:
    settings = json.load(f)

if "hooks" not in settings:
    print("  No hooks found — nothing to remove.")
    exit(0)

removed = 0
for hook_type in list(settings["hooks"]):
    before = len(settings["hooks"][hook_type])
    settings["hooks"][hook_type] = [
        h for h in settings["hooks"][hook_type]
        if hooks_dir not in h.get("command", "")
    ]
    removed += before - len(settings["hooks"][hook_type])
    if not settings["hooks"][hook_type]:
        del settings["hooks"][hook_type]

if not settings["hooks"]:
    del settings["hooks"]

with open(settings_path, "w") as f:
    json.dump(settings, f, indent=2)

print(f"  {removed} hook(s) removed.")
PYTHON
