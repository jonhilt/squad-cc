#!/usr/bin/env bash
# Squad Hook: Post-Commit Memory
# Runs after a successful commit. Auto-appends a summary to the
# committing agent's history so the team has a breadcrumb trail.
#
# Usage: .squad/hooks/post-commit.sh [agent-name]
# Exit 0 always (non-blocking — commit already happened)
#
# This script is harness-agnostic.

SQUAD_DIR="$(cd "$(dirname "$0")/.." && pwd)"
AGENT="${1:-lead}"
TIMESTAMP=$(date +"%Y-%m-%d %H:%M")

# Get latest commit info
COMMIT_HASH=$(git log -1 --format="%h" 2>/dev/null || echo "unknown")
COMMIT_MSG=$(git log -1 --format="%s" 2>/dev/null || echo "unknown")
FILES_CHANGED=$(git diff-tree --no-commit-id --name-only -r HEAD 2>/dev/null | wc -l | tr -d ' ')

HISTORY_FILE="$SQUAD_DIR/agents/$AGENT/history.md"
if [ -f "$HISTORY_FILE" ]; then
  echo "" >> "$HISTORY_FILE"
  echo "- [$TIMESTAMP] COMMIT $COMMIT_HASH: $COMMIT_MSG ($FILES_CHANGED files)" >> "$HISTORY_FILE"
fi

exit 0
