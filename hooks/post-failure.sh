#!/usr/bin/env bash
# Squad Hook: Post-Failure Retrospective
# Runs after a task fails — tests don't pass, agent errors, task abandoned.
# Prompts for a retrospective and records learnings in agent history.
#
# Usage: .squad/hooks/post-failure.sh <agent-name> <task-description> <failure-reason>
# Exit 0 = retrospective recorded, Exit 1 = error
#
# This script is harness-agnostic.

set -euo pipefail

SQUAD_DIR="$(cd "$(dirname "$0")/.." && pwd)"
AGENT="${1:-lead}"
TASK="${2:-Unknown task}"
REASON="${3:-Unknown failure}"
TIMESTAMP=$(date +"%Y-%m-%d %H:%M")

# Verify squad directory exists
if [ ! -f "$SQUAD_DIR/team.md" ]; then
  echo "ERROR: No .squad/team.md found. Is this a squad project?"
  exit 1
fi

echo "=== Squad Post-Failure Retrospective ==="
echo "Agent: $AGENT"
echo "Task: $TASK"
echo "Failure: $REASON"
echo ""
echo "Record the following:"
echo "  1. What was the root cause? (not symptoms)"
echo "  2. What did we learn?"
echo "  3. Should this become a decision record?"
echo ""

# Append failure to agent history if history file exists
HISTORY_FILE="$SQUAD_DIR/agents/$AGENT/history.md"
if [ -f "$HISTORY_FILE" ]; then
  echo "" >> "$HISTORY_FILE"
  echo "- [$TIMESTAMP] FAILURE: $TASK — $REASON" >> "$HISTORY_FILE"
  echo "Failure logged to $HISTORY_FILE"
else
  echo "WARNING: No history file at $HISTORY_FILE — failure not logged."
  echo "Create the agent first with /squad-init or manually."
fi

echo "=== End Retrospective ==="

exit 0
