---
name: squad-init
description: This skill should be used when the user asks to "init squad", "set up squad", "bootstrap squad", "create a squad", "add squad to this project", or wants to set up persistent AI agent teams in a coding project. Also triggers on "/squad-init".
tools: Read, Write, Edit, Bash, Glob
---

# Squad Init

Bootstrap the `.squad/` folder structure in any project repository. This creates the convention for persistent AI agent teams powered by Claude Code.

Inspired by [bradygaster/squad](https://github.com/bradygaster/squad) — adapted for Claude Code's native primitives.

## What Gets Created

```
.squad/
├── agents/                    ← agent definitions + history
│   └── lead/
│       ├── charter.md         ← identity, role, model preference
│       └── history.md         ← append-only learnings
├── decisions/
│   ├── inbox/                 ← pending decisions (unreviewed)
│   └── log.md                 ← canonical decision log
├── skills/                    ← project-specific reusable knowledge
│   └── README.md
├── routing.md                 ← work routing rules
├── team.md                    ← roster + metadata
├── ceremonies.md              ← automated rituals (pre-task, post-failure)
├── hooks/                     ← portable hook logic (harness-agnostic)
│   ├── pre-spawn.sh           ← enforce pre-task review before multi-agent work
│   └── post-failure.sh        ← trigger retrospective after failures
├── config.json                ← squad runtime settings
└── .gitattributes             ← merge drivers for append-only files
```

## Execution Steps

### 1. Check for Existing Squad

Check if `.squad/` already exists in the project root. If it does, warn and ask whether to reinitialise or abort.

### 2. Determine Project Context

Read the project to understand:
- What language/framework is used (check package.json, Cargo.toml, go.mod, *.csproj, etc.)
- What the project does (README, description)
- Existing `.claude/` configuration

### 3. Create Folder Structure

Create all directories:

```
.squad/agents/lead/
.squad/decisions/inbox/
.squad/skills/
.squad/hooks/
```

### 4. Generate team.md

```markdown
# Team

## Roster

| Agent | Role | Model | Status |
|-------|------|-------|--------|
| lead | Lead Engineer | sonnet | active |

## Created
{ISO timestamp}

## Project
{project name from package.json/README/directory name}
```

### 5. Generate Lead Agent Charter

Create `.squad/agents/lead/charter.md`:

```markdown
---
name: lead
role: Lead Engineer
model: sonnet
---

# Lead Engineer

## Identity
Lead engineer for {project name}. Coordinates work, makes architectural decisions, and delegates to specialists when needed.

## What I Own
- Architecture decisions
- Code review standards
- Task prioritisation and routing

## Boundaries
- Delegate domain-specific work to specialist agents
- Record significant decisions via squad-decide
- Update history after completing meaningful work

## Collaboration
- Route tasks to specialists using @mentions or squad-route
- Review decisions in .squad/decisions/inbox/
- Maintain team context in history.md
```

### 6. Generate Lead Agent History

Create `.squad/agents/lead/history.md`:

```markdown
# Lead Engineer — History

## Context
{Brief project description derived from step 2}

## Learnings

## Decisions

## Patterns

## Issues

## References
```

### 7. Generate routing.md

```markdown
# Routing Rules

Routes are matched by work type. More specific rules take priority.

## Rules

| Work Type | Agent | Priority |
|-----------|-------|----------|
| * | lead | 0 |

## Notes
- Add specialist agents with `squad-hire` or manually
- Higher priority number = checked first
- First match wins
```

### 8. Generate config.json

```json
{
  "version": "1.0.0",
  "name": "{project-name}",
  "created": "{ISO timestamp}",
  "defaults": {
    "model": "sonnet",
    "maxParallelAgents": 4
  }
}
```

### 9. Generate .gitattributes

```
# Squad — merge-friendly append-only files
.squad/agents/*/history.md merge=union
.squad/decisions/log.md merge=union
```

### 10. Generate skills/README.md

```markdown
# Squad Skills

Project-specific reusable knowledge. Each skill is a directory with a SKILL.md file.

## Format

```
skill-name/
└── SKILL.md    ← YAML frontmatter (name, domain, triggers, confidence) + markdown
```

## Confidence Tracking

Skills include a `confidence` field (0.0–1.0) indicating how well-established the knowledge is:
- **0.0–0.3** — Tentative, needs validation
- **0.4–0.6** — Working assumption, mostly reliable
- **0.7–1.0** — Well-established, proven in practice
```

### 11. Generate ceremonies.md

```markdown
# Ceremonies

Automated rituals that trigger at key moments in the workflow. These are conventions the orchestrator follows — not manual steps.

## Pre-Task Review

**Triggers:** Before spawning multiple agents for a task.

**Purpose:** Catch bad assumptions before burning agent time.

**Steps:**
1. Restate the goal in one sentence
2. Identify which agents are needed and why
3. Flag any unknowns or risks
4. Confirm the approach is worth the multi-agent cost

**Output:** Brief review note appended to lead agent's history. If concerns are raised, pause and clarify before proceeding.

## Post-Failure Retrospective

**Triggers:** After a task fails — tests don't pass, agent hits a wall, task is abandoned.

**Purpose:** Learn from failure so it doesn't repeat.

**Steps:**
1. What was the task?
2. What went wrong? (root cause, not symptoms)
3. What did we learn?
4. Record learnings via /squad-memory
5. If a decision was made (e.g. "this approach doesn't work"), record via /squad-decide

**Output:** Learnings appended to relevant agent's history. Decision recorded if applicable.

## Post-Completion Debrief

**Triggers:** After completing a significant feature or multi-agent task.

**Purpose:** Capture decisions and patterns while they're fresh.

**Steps:**
1. What decisions were made during this work?
2. Any patterns worth recording? (conventions discovered, anti-patterns avoided)
3. Record via /squad-decide and /squad-memory as appropriate

**Output:** Decisions and patterns captured in .squad/ for future sessions.
```

### 12. Install hooks

Squad CC ships real, tested hook scripts. Copy them from the squad-cc source into the project's `.squad/hooks/` directory.

**Find the hooks source.** Look for the squad-cc hooks in this order:
1. If installed globally: `~/.claude/skills/squad-init/../../hooks/` → `~/.claude/hooks/`
2. Sibling to skills dir: check for `hooks/` alongside the `skills/` directory where this skill lives
3. If neither found: tell the user to run `install.sh` from the squad-cc repo, which places hooks correctly

**Copy these files into `.squad/hooks/`:**
- `pre-spawn.sh` — pre-task review checklist (reads ceremonies.md, falls back to defaults)
- `post-failure.sh` — retrospective trigger + appends failure to agent history
- `post-commit.sh` — auto-logs commits to agent history

Make all executable: `chmod +x .squad/hooks/*.sh`

**What the hooks do:**
- All three validate `.squad/team.md` exists before running
- `pre-spawn.sh` parses the Pre-Task Review section from `ceremonies.md` for the checklist
- `post-failure.sh` appends a timestamped `FAILURE:` entry to the agent's `history.md`
- `post-commit.sh` appends a timestamped `COMMIT:` entry with hash, message, and file count

If the hooks source can't be found, generate minimal stubs that echo a reminder to install the full hooks from squad-cc.

### 14. CC Bridge (Optional)

If the project uses Claude Code, offer to wire the hooks into `.claude/settings.json`. This step is optional and CC-specific.

**Explain to the user:**

The `.squad/hooks/` scripts are portable — any harness can call them. For Claude Code, we can wire them into CC's hook system so they run automatically:

- `pre-spawn.sh` → CC `PreToolUse` hook on the `Agent` tool (fires before subagent spawning)
- `post-failure.sh` → called by the orchestrator skill after task failure (convention, not hook)

Ask the user if they want the CC bridge wired up. If yes, suggest adding to `.claude/settings.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Agent",
        "hooks": [
          {
            "type": "command",
            "command": ".squad/hooks/pre-spawn.sh \"$TOOL_INPUT\"",
            "timeout": 5000
          }
        ]
      }
    ]
  }
}
```

Note: merge with existing hooks, don't replace them.

### 14b. Safety Net (Optional)

Ask the user: **"Planning to run agents with auto-approve? I can install a safety net that blocks dangerous commands."**

If yes:
1. Copy `safety-net.py` from the hooks source (same locations as step 12) into `.squad/hooks/`
2. Wire it into `.claude/settings.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "python3 .squad/hooks/safety-net.py",
            "timeout": 3000
          }
        ]
      },
      {
        "matcher": "Write",
        "hooks": [
          {
            "type": "command",
            "command": "python3 .squad/hooks/safety-net.py",
            "timeout": 3000
          }
        ]
      },
      {
        "matcher": "Edit",
        "hooks": [
          {
            "type": "command",
            "command": "python3 .squad/hooks/safety-net.py",
            "timeout": 3000
          }
        ]
      }
    ]
  }
}
```

The safety net covers three threat categories:

1. **Destructive commands** — rm -rf, force push, reset --hard, curl|bash, sudo rm, fork bombs
2. **Secret access** — reading .env, credentials, private keys, SSH keys, cloud configs; echoing/printing secret env vars; exfiltrating via curl/wget
3. **Secret leaks in files** — blocks writing API keys, tokens, private keys, or provider-specific secrets (OpenAI, GitHub, AWS, Slack, Google, GitLab) into source files; blocks writes to .env, .pem, .key, .npmrc, .netrc

Fast (no AI calls, pure regex), deterministic, and customisable — edit the pattern lists in the script for your stack.

Note: merge with existing hooks, don't replace them.

### 15. Generate decisions/log.md

```markdown
# Decision Log

Canonical record of team decisions. Append-only.

| # | Date | Author | Summary | Link |
|---|------|--------|---------|------|
```

### 16. Summary

After creation, output a summary:

```
Squad initialised in .squad/

Team: {project-name}
Agents: lead (Lead Engineer)
Routing: all tasks → lead (default)
Hooks: pre-spawn review, post-failure retrospective

Next steps:
- Add specialist agents: create .squad/agents/{name}/charter.md
- Record decisions: /squad-decide
- Update agent memory: /squad-memory
- Customise routing: edit .squad/routing.md
```

## Adding More Agents

When asked to add/hire an agent, create:
1. `.squad/agents/{name}/charter.md` — with Identity, What I Own, Boundaries, Collaboration sections
2. `.squad/agents/{name}/history.md` — empty template with 6 sections
3. Update `.squad/team.md` roster
4. Update `.squad/routing.md` with appropriate work types

## Harness Agnosticism

The `.squad/` folder is **harness-agnostic** — it's a portable convention of pure markdown files that any LLM tool can read.

```
.squad/                    ← portable, works with any LLM harness
├── agents/{name}/
│   ├── charter.md         ← agent identity (any tool can read this)
│   └── history.md         ← append-only learnings
├── decisions/
├── skills/
├── routing.md
├── ceremonies.md
└── hooks/                 ← portable hook scripts

.claude/                   ← CC-specific config (optional bridge)
├── agents/{name}.md       ← CC auto-discovers these
└── settings.json          ← wires .squad/hooks/ into CC lifecycle
```

The `.squad/` layer is the standard. The `.claude/` layer is the optional CC-specific wiring. Another harness (Cursor, Copilot, Aider) could read the same `.squad/` folder with its own bridge.

When generating charters, do NOT include CC-specific features (tool names, CC hooks, CC agent frontmatter). Keep charters in plain markdown with standard sections that any system can parse.

## Important

- Always run from the project root directory
- The `.squad/` folder should be committed to git — it's the team's institutional memory
- Agent history files are append-only — never delete entries, only add
- Decisions in inbox/ are pending review — move to log.md when accepted
- Charters are harness-agnostic — no CC-specific syntax
