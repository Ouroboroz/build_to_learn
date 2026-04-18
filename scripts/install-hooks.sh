#!/usr/bin/env bash
# Install BLTI hooks into ~/.claude/settings.json.
# Can be run standalone to (re)install hooks without reinstalling the skill.
#
# Usage:
#   scripts/install-hooks.sh                        # uses defaults
#   scripts/install-hooks.sh <hooks-dir> <settings> # explicit paths
set -e

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
HOOKS_DIR="${1:-$CLAUDE_DIR/skills/blt/hooks}"
SETTINGS="${2:-$CLAUDE_DIR/settings.json}"

echo "Installing BLTI hooks..."
echo "  Hooks dir: $HOOKS_DIR"
echo "  Settings:  $SETTINGS"

python3 - <<PYTHON
import json, os, sys

settings_path = "$SETTINGS"
hooks_dir = "$HOOKS_DIR"

settings = {}
if os.path.exists(settings_path):
    with open(settings_path) as f:
        try:
            settings = json.load(f)
        except json.JSONDecodeError:
            print("  Warning: settings.json was malformed — starting fresh.", file=sys.stderr)

settings.setdefault("hooks", {})
h = settings["hooks"]

# Guard: don't double-register if hooks_dir already appears in any entry
all_commands = [
    entry.get("command", "")
    for entries in h.values()
    for entry in entries
]
if any(hooks_dir in cmd for cmd in all_commands):
    print("  BLTI hooks already registered — skipping.")
    sys.exit(0)

h.setdefault("SessionStart", [])
h["SessionStart"].append({
    "type": "command",
    "command": f"bash {hooks_dir}/session-start.sh"
})

h.setdefault("PostToolUse", [])
h["PostToolUse"].append({
    "type": "command",
    "command": f"bash {hooks_dir}/post-tool-use-audit.sh",
    "matcher": "Write|Edit|MultiEdit"
})
h["PostToolUse"].append({
    "type": "command",
    "command": f"bash {hooks_dir}/post-tool-use-tag-scanner.sh",
    "matcher": "Read"
})

h.setdefault("Stop", [])
h["Stop"].append({
    "type": "command",
    "command": f"bash {hooks_dir}/stop.sh"
})

h.setdefault("SubagentStop", [])
h["SubagentStop"].append({
    "type": "command",
    "command": f"bash {hooks_dir}/subagent-stop.sh"
})

os.makedirs(os.path.dirname(settings_path), exist_ok=True)
with open(settings_path, "w") as f:
    json.dump(settings, f, indent=2)

print("  Hooks registered.")
PYTHON
