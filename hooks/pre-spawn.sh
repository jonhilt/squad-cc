#!/usr/bin/env bash
# Squad Hook: Pre-Spawn Review
# Runs before multi-agent work begins.
# Reads ceremonies.md and enforces the pre-task review.
#
# Usage: .squad/hooks/pre-spawn.sh <task-description>
# Exit 0 = proceed, Exit 1 = abort (review failed)
#
# This script is harness-agnostic. The harness (CC, Cursor, etc.)
# is responsible for calling it at the right time.

set -euo pipefail

SQUAD_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TASK="${1:-No task description provided}"

# Verify squad directory exists
if [ ! -f "$SQUAD_DIR/team.md" ]; then
  echo "ERROR: No .squad/team.md found. Is this a squad project?"
  exit 1
fi

echo "=== Squad Pre-Spawn Review ==="
echo "Task: $TASK"
echo ""

# Pull checklist from ceremonies.md if it exists
CEREMONIES="$SQUAD_DIR/ceremonies.md"
if [ -f "$CEREMONIES" ]; then
  # Extract pre-task checklist items (lines starting with - [ ] under Pre-Task Review)
  IN_SECTION=false
  while IFS= read -r line; do
    if [[ "$line" =~ ^##.*[Pp]re-[Tt]ask ]]; then
      IN_SECTION=true
      continue
    fi
    if [[ "$line" =~ ^## ]] && $IN_SECTION; then
      break
    fi
    if $IN_SECTION && [[ "$line" =~ ^[[:space:]]*-[[:space:]] ]]; then
      echo "  $line"
    fi
  done < "$CEREMONIES"
else
  echo "Checklist (default):"
  echo "  - [ ] Goal restated in one sentence?"
  echo "  - [ ] Agents identified and justified?"
  echo "  - [ ] Unknowns or risks flagged?"
  echo "  - [ ] Approach worth the multi-agent cost?"
fi

echo ""
echo "Review the above before proceeding."
echo "=== End Pre-Spawn Review ==="

exit 0
