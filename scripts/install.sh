#!/usr/bin/env bash
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPTS_DIR="$REPO_ROOT/scripts"
SKILL_SRC="$REPO_ROOT/skills/blt"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILL_DEST="$CLAUDE_DIR/skills/blt"
BLTI_CONFIG="$HOME/.blti/config.yaml"

# --- Skill ---
if [ -e "$SKILL_DEST" ] || [ -L "$SKILL_DEST" ]; then
  echo "BLT is already installed at $SKILL_DEST"
  echo "Run scripts/uninstall.sh first to reinstall."
  exit 1
fi

mkdir -p "$CLAUDE_DIR/skills"
ln -s "$SKILL_SRC" "$SKILL_DEST"
echo "Skill installed: $SKILL_DEST -> $SKILL_SRC"

# --- Hooks ---
bash "$SCRIPTS_DIR/install-hooks.sh" "$SKILL_DEST/hooks" "$CLAUDE_DIR/settings.json"

# --- Global config ---
if [ ! -f "$BLTI_CONFIG" ]; then
  echo ""
  read -r -p "Enable the BLTI library? Tracks completed projects in a personal knowledge base. (y/n) " lib_ans
  mkdir -p "$HOME/.blti"

  if [[ "$lib_ans" =~ ^[Yy] ]]; then
    read -r -p "Library path (default: ~/blti-library): " lib_path
    lib_path="${lib_path:-~/blti-library}"
    expanded="${lib_path/#\~/$HOME}"
    mkdir -p "$expanded"
    [ -f "$expanded/CONCEPTS.md" ] || touch "$expanded/CONCEPTS.md"
    sed "s|enabled: false|enabled: true|;s|path: ~/blti-library|path: $lib_path|" \
      "$SKILL_SRC/config/default-config.yaml" > "$BLTI_CONFIG"
    echo "Library enabled at $lib_path"
  else
    cp "$SKILL_SRC/config/default-config.yaml" "$BLTI_CONFIG"
  fi
  echo "Config created at $BLTI_CONFIG"
fi

echo ""
echo "BLT installed. Get started:"
echo "  cd your-learning-project"
echo "  /blt:start"
