---
name: squad-route
description: This skill should be used when an agent wants to "route a task", "hand off to", "delegate to", "squad route", "assign this to", or needs to delegate work to another agent in the .squad/ team. Also triggers on "/squad-route".
tools: Read, Write, Edit, Glob
---

# Squad Route

Delegate a task to another agent in the project's `.squad/` team. Validates the target agent exists, records the routing, and hands off with context.

## When to Use

- A task belongs to a specialist agent's domain
- Work needs to be split across multiple agents
- The current agent has hit the boundary of its charter

## Execution Steps

### 1. Locate .squad/

Find the `.squad/` folder in the project root. If missing, inform the user to run `/squad-init` first.

### 2. Validate Target Agent

Read `.squad/team.md` and verify the target agent exists in the roster.

If the agent doesn't exist, list available agents and ask for clarification. Do not route to non-existent agents.

### 3. Read Target Agent Charter

Read `.squad/agents/{target}/charter.md` to understand the agent's role, boundaries, and model preference.

### 4. Build Route Request

Construct the handoff with:
- **Source agent** — who is delegating
- **Target agent** — who receives the task
- **Task** — clear description of what needs doing
- **Priority** — low / normal / high / critical (default: normal)
- **Context** — relevant background the target agent needs

### 5. Log the Routing

Append to the source agent's history:

```
## Decisions
- [YYYY-MM-DD HH:mm] Routed "{task summary}" to {target} (priority: {priority})
```

### 6. Execute Handoff

When running inside CC Agent Teams, use `SendMessage` to the target teammate:

```
Task: {task description}
Priority: {priority}
Context: {relevant context}
Source: {source agent name}
```

When running outside Agent Teams (single session), output the routing as a structured recommendation:

```
Route to: {target agent}
Task: {task description}
Priority: {priority}
Context: {context}

To execute: spawn a subagent with .squad/agents/{target}/charter.md as instructions
```

## Priority Levels

| Priority | When to use |
|----------|-------------|
| **low** | Nice to have, no deadline pressure |
| **normal** | Standard work, do when available |
| **high** | Important, should be next in queue |
| **critical** | Blocking other work, handle immediately |

## Routing Rules

Check `.squad/routing.md` for predefined routes before asking. If the work type matches a rule, route to the specified agent automatically.

```markdown
# Example routing.md
| Work Type | Agent | Priority |
|-----------|-------|----------|
| api-* | backend | normal |
| ui-* | frontend | normal |
| test-* | qa | normal |
| * | lead | 0 |
```

## Important

- Always validate the target agent exists before routing
- Include enough context that the target agent can work independently
- Log every routing in the source agent's history
- Respect agent boundaries defined in charters — don't route work outside an agent's domain
- If no suitable agent exists, suggest creating one rather than forcing a bad fit
