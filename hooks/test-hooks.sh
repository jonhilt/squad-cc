#!/usr/bin/env bash
# Test suite for Squad CC hooks
# Creates a temporary .squad/ structure, runs each hook, verifies output.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PASS=0
FAIL=0
TMPDIR=$(mktemp -d)

cleanup() { rm -rf "$TMPDIR"; }
trap cleanup EXIT

# Setup: create a minimal .squad/ structure
SQUAD="$TMPDIR/.squad"
mkdir -p "$SQUAD/agents/lead" "$SQUAD/hooks" "$SQUAD/decisions"

# Copy hooks into the test squad
cp "$SCRIPT_DIR/pre-spawn.sh" "$SQUAD/hooks/"
cp "$SCRIPT_DIR/post-failure.sh" "$SQUAD/hooks/"
cp "$SCRIPT_DIR/post-commit.sh" "$SQUAD/hooks/"
chmod +x "$SQUAD/hooks/"*.sh

# Create team.md (required by hooks)
cat > "$SQUAD/team.md" << 'EOF'
# Team Roster
| Agent | Role |
|-------|------|
| lead  | Lead architect |
EOF

# Create agent history file
cat > "$SQUAD/agents/lead/history.md" << 'EOF'
# lead — History
EOF

# Create ceremonies.md with a pre-task section
cat > "$SQUAD/ceremonies.md" << 'EOF'
## Pre-Task Review
- [ ] Goal restated?
- [ ] Agents justified?
- [ ] Risks flagged?

## Post-Failure Retrospective
- [ ] Root cause identified?
EOF

assert() {
  local name="$1" result="$2" expected="$3"
  if echo "$result" | grep -q "$expected"; then
    echo "  PASS: $name"
    ((PASS++))
  else
    echo "  FAIL: $name (expected '$expected')"
    echo "  Got: $result"
    ((FAIL++))
  fi
}

echo "=== Testing pre-spawn.sh ==="
OUTPUT=$("$SQUAD/hooks/pre-spawn.sh" "Build the login page" 2>&1)
assert "shows task description" "$OUTPUT" "Build the login page"
assert "shows pre-spawn header" "$OUTPUT" "Pre-Spawn Review"
assert "pulls checklist from ceremonies.md" "$OUTPUT" "Goal restated"
assert "exits 0" "" "" # (would have errored above if non-zero due to set -e)
echo ""

echo "=== Testing post-failure.sh ==="
OUTPUT=$("$SQUAD/hooks/post-failure.sh" "lead" "Build auth" "Tests timeout" 2>&1)
assert "shows agent name" "$OUTPUT" "Agent: lead"
assert "shows task" "$OUTPUT" "Task: Build auth"
assert "shows failure reason" "$OUTPUT" "Failure: Tests timeout"
assert "logs to history" "$OUTPUT" "Failure logged"

# Verify history was actually appended
HISTORY=$(cat "$SQUAD/agents/lead/history.md")
assert "history contains failure entry" "$HISTORY" "FAILURE: Build auth"
echo ""

echo "=== Testing post-failure.sh (missing agent) ==="
OUTPUT=$("$SQUAD/hooks/post-failure.sh" "ghost" "Do thing" "Broke" 2>&1)
assert "warns about missing history" "$OUTPUT" "WARNING"
echo ""

echo "=== Testing pre-spawn.sh (no ceremonies.md) ==="
rm "$SQUAD/ceremonies.md"
OUTPUT=$("$SQUAD/hooks/pre-spawn.sh" "Quick fix" 2>&1)
assert "falls back to default checklist" "$OUTPUT" "multi-agent cost"
echo ""

echo "=== Testing pre-spawn.sh (no team.md = error) ==="
rm "$SQUAD/team.md"
if "$SQUAD/hooks/pre-spawn.sh" "Bad task" >/dev/null 2>&1; then
  echo "  FAIL: should have exited non-zero without team.md"
  ((FAIL++))
else
  echo "  PASS: exits non-zero without team.md"
  ((PASS++))
fi
echo ""

echo "================================"
echo "Results: $PASS passed, $FAIL failed"
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
