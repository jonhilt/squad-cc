#!/usr/bin/env bash
# Squad CC Installer
# Copies squad skills into Claude Code's skills directory.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_SRC="$SCRIPT_DIR/skills"
HOOKS_SRC="$SCRIPT_DIR/hooks"

# Default: project-local install
TARGET=""
GLOBAL=false

usage() {
  echo "Usage: ./install.sh [OPTIONS] [PROJECT_PATH]"
  echo ""
  echo "Install Squad CC skills into Claude Code."
  echo ""
  echo "Options:"
  echo "  -g, --global    Install to ~/.claude/skills/ (available in all projects)"
  echo "  -h, --help      Show this help"
  echo ""
  echo "Examples:"
  echo "  ./install.sh .              # Install into current project"
  echo "  ./install.sh /path/to/repo  # Install into specific project"
  echo "  ./install.sh --global       # Install globally"
  exit 0
}

while [[ $# -gt 0 ]]; do
  case $1 in
    -g|--global) GLOBAL=true; shift ;;
    -h|--help) usage ;;
    *) TARGET="$1"; shift ;;
  esac
done

if $GLOBAL; then
  DEST="$HOME/.claude"
elif [[ -n "$TARGET" ]]; then
  DEST="$TARGET/.claude"
else
  echo "Usage: ./install.sh [--global] [PROJECT_PATH]"
  echo ""
  echo "  ./install.sh .          # Install into current project"
  echo "  ./install.sh --global   # Install globally"
  exit 1
fi

# Check source exists
if [[ ! -d "$SKILLS_SRC" ]]; then
  echo "Error: skills/ directory not found at $SKILLS_SRC"
  exit 1
fi

# Create destination if needed
mkdir -p "$DEST/skills"
mkdir -p "$DEST/hooks"

# Copy skills
cp -r "$SKILLS_SRC"/* "$DEST/skills/"

# Copy hooks (used by squad-init to install into .squad/hooks/)
if [[ -d "$HOOKS_SRC" ]]; then
  cp "$HOOKS_SRC"/*.sh "$DEST/hooks/"
  chmod +x "$DEST/hooks/"*.sh
  # Copy safety net (Python)
  if [[ -f "$HOOKS_SRC/safety-net.py" ]]; then
    cp "$HOOKS_SRC/safety-net.py" "$DEST/hooks/"
  fi
fi

echo "Squad CC installed to $DEST/"
echo ""
echo "Skills installed:"
for skill in "$SKILLS_SRC"/*/; do
  name=$(basename "$skill")
  echo "  - $name"
done
echo ""
echo "Hooks installed:"
for hook in "$HOOKS_SRC"/*.sh; do
  name=$(basename "$hook")
  [[ "$name" == "test-hooks.sh" ]] && continue
  echo "  - $name"
done
echo ""
echo "Run /squad-init in your project to bootstrap the .squad/ folder."
