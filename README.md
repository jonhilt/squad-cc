# Squad CC

Persistent AI agent teams for coding projects. Inspired by [bradygaster/squad](https://github.com/bradygaster/squad), built for Claude Code — but harness-agnostic by design.

## What is this?

Squad CC gives your coding projects **institutional memory**. It creates a `.squad/` folder in your repo with:

- **Agent charters** — defined roles with explicit boundaries and ownership
- **Decision records** — why things were built a certain way
- **Agent history** — append-only learnings that persist across sessions
- **Routing rules** — which agent handles which type of work
- **Ceremonies** — automated rituals (pre-task review, post-failure retrospective)
- **Hooks** — enforcement scripts that ensure conventions are followed

Clone the repo, inherit the trained team. The `.squad/` folder is pure markdown — portable across any LLM harness.

## Install

```bash
# Into current project
npx squad-cc install

# Globally (available in all projects)
npx squad-cc install --global

# Into a specific project
npx squad-cc install --path /path/to/repo
```

Or clone and use the shell script:

```bash
git clone https://github.com/yourusername/squad-cc.git
cd squad-cc
./install.sh .          # current project
./install.sh --global   # all projects
```

## Usage

### Bootstrap a project

```
/squad-init
```

Creates the `.squad/` folder with a lead agent, routing rules, ceremonies, hooks, and config.

### Record a decision

```
/squad-decide
```

Captures what was decided, why, and what alternatives were considered.

### Update agent memory

```
/squad-memory
```

Appends learnings, patterns, or issues to an agent's history file.

### Delegate work

```
/squad-route
```

Hand off a task to another agent with priority and context.

### Check team status

```
/squad-status
```

See the roster, recent activity, pending decisions, and skills.

## Safety Net

When running agents with auto-approve or Claude Code's [Auto Mode](https://docs.anthropic.com/en/docs/claude-code/permissions), Squad CC includes an optional **safety net** — a deterministic PreToolUse hook that catches dangerous operations regardless of AI judgment.

Auto Mode is smart: it classifies risk and auto-approves low-risk actions. The safety net is the hard floor underneath — pure regex, no AI calls, <10ms. Even if the AI has a bad day, the tripwire still fires.

**What it catches:**

| Category | Examples |
|----------|----------|
| Destructive commands | `rm -rf /`, `git push --force`, `git reset --hard`, fork bombs |
| Secret access | `cat .env`, `echo $API_KEY`, `cat ~/.aws/credentials` |
| Secret exfiltration | `curl -d $TOKEN`, `wget` with secret vars |
| Secret leaks in code | API keys, GitHub PATs, AWS keys, Slack tokens, private keys written to files |
| Sensitive file writes | Blocks edits to `.env`, `.pem`, `.key`, `.npmrc`, `.netrc` |

Install during `/squad-init` when prompted, or wire manually — see `hooks/safety-net.py`.

## Folder Structure

```
.squad/
├── agents/{name}/
│   ├── charter.md         ← identity, role, boundaries
│   └── history.md         ← append-only learnings
├── decisions/
│   ├── inbox/             ← pending decisions
│   └── log.md             ← canonical decision log
├── skills/                ← project-specific knowledge
├── hooks/
│   ├── pre-spawn.sh       ← pre-task review enforcement
│   ├── post-failure.sh    ← retrospective trigger
│   ├── post-commit.sh     ← auto-logs commits to agent history
│   └── safety-net.py      ← blocks dangerous commands + secret leaks
├── routing.md             ← work routing rules
├── team.md                ← roster
├── ceremonies.md          ← automated rituals
├── config.json            ← settings
└── .gitattributes         ← merge drivers for append-only files
```

## Design Principles

- **Harness-agnostic** — `.squad/` is pure markdown. Works with CC, Cursor, Copilot, Aider, whatever.
- **Convention over configuration** — minimal setup, sensible defaults.
- **Append-only history** — never delete, only add. Git merge-safe via `merge=union`.
- **Charters define boundaries** — agents know what they own and what they don't.
- **Decisions are first-class** — the "why" is as important as the "what".

## Inspired by

- [bradygaster/squad](https://github.com/bradygaster/squad) — the original Squad framework for GitHub Copilot
- [Aider's repo map](https://aider.chat) — context engineering patterns
- [OpenHands](https://github.com/All-Hands-AI/OpenHands) — event-stream architecture

## License

MIT
