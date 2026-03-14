---
name: squad-status
description: This skill should be used when the user or an agent asks "squad status", "team status", "who's on the team", "what agents do we have", "show the roster", or wants to see the current state of the .squad/ team. Also triggers on "/squad-status".
tools: Read, Glob
---

# Squad Status

Query and display the current state of the project's `.squad/` team — roster, recent activity, pending decisions, and agent health.

## Execution Steps

### 1. Locate .squad/

Find the `.squad/` folder in the project root. If missing, inform the user to run `/squad-init` first.

### 2. Read Team Roster

Read `.squad/team.md` and extract the agent roster table.

### 3. Check Agent Activity

For each agent in the roster, read `.squad/agents/{name}/history.md` and find the most recent timestamped entry. Calculate how long ago it was.

**Activity levels:**
| Last Entry | Status |
|------------|--------|
| < 1 hour | Active |
| 1-24 hours | Recent |
| 1-7 days | Idle |
| > 7 days | Stale |
| No entries | New |

### 4. Check Pending Decisions

List files in `.squad/decisions/inbox/`. Count pending decisions and show summaries.

### 5. Check Skills

List directories in `.squad/skills/`. Count available project-specific skills.

### 6. Read Config

Read `.squad/config.json` for team metadata (name, version, defaults).

### 7. Output Status Report

Format as a concise summary:

```
Squad: {project name}
Version: {version}
Created: {date}

Agents:
  lead (Lead Engineer) — {status} — last active {relative time}
  backend (Backend Dev) — {status} — last active {relative time}
  frontend (Frontend Dev) — {status} — last active {relative time}

Pending decisions: {count}
  - {summary 1} (by {author}, {date})
  - {summary 2} (by {author}, {date})

Skills: {count}
  - {skill-1}, {skill-2}, {skill-3}

Routing rules: {count} defined
```

## Filtering

When asked about a specific agent, show detailed info:

```
Agent: {name}
Role: {role}
Model: {model}
Status: {activity level}
Last active: {timestamp}

Recent history:
  - [date] {most recent entry}
  - [date] {second most recent}
  - [date] {third most recent}

Charter: .squad/agents/{name}/charter.md
History: .squad/agents/{name}/history.md ({line count} lines)
```

## Important

- This is a read-only skill — never modify any files
- Show relative timestamps ("2 hours ago") not absolute ones for quick scanning
- Keep output concise — summary first, details on request
- If the team has no activity at all, suggest the team might need bootstrapping
