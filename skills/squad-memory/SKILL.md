---
name: squad-memory
description: This skill should be used when an agent wants to "remember this", "update history", "squad memory", "log a learning", "record what I learned", or needs to append to an agent's history file in .squad/. Also triggers on "/squad-memory".
tools: Read, Write, Edit, Glob
---

# Squad Memory

Append entries to an agent's history file in `.squad/agents/{name}/history.md`. This is how agents build persistent, project-specific knowledge across sessions.

## History File Structure

Each agent has a history file with 6 sections:

```markdown
# {Agent Name} — History

## Context
{Project-specific background — what this agent needs to know}

## Learnings
{Discoveries, things that worked, things that didn't}

## Decisions
{Key choices this agent made or was involved in}

## Patterns
{Recurring observations — conventions, anti-patterns, preferences}

## Issues
{Problems encountered + how they were resolved}

## References
{Important files, docs, links this agent should remember}
```

## Entry Format

All entries are timestamped and append-only:

```
- [YYYY-MM-DD HH:mm] {entry text}
```

Example:
```
- [2026-03-12 20:15] Discovered that the API rate limits at 100 req/min — need to add backoff logic
```

## Execution Steps

### 1. Locate .squad/

Find the `.squad/` folder. If missing, inform user to run `/squad-init` first.

### 2. Determine Entry Details

Extract from context or ask:
- **Agent** — which agent's history to update (default: whichever agent is active)
- **Section** — one of: Context, Learnings, Decisions, Patterns, Issues, References
- **Content** — what to record

### 3. Find or Create History File

Look for `.squad/agents/{agent}/history.md`. If it doesn't exist, create it with the standard 6-section template.

### 4. Find Target Section

Locate the `## {Section}` header in the file. If the section doesn't exist, create it before the next section or at the end of the file.

### 5. Append Entry

Insert a new timestamped entry after the section header (or after existing entries in that section). Use the current timestamp.

**Rules:**
- Never modify existing entries
- Never delete entries
- Always append after the last entry in the section
- Include timestamp on every entry

### 6. Confirm

Output confirmation:

```
Memory updated: {agent} → {section}
Entry: {first 80 chars of content}...
File: .squad/agents/{agent}/history.md
```

## Batch Updates

When multiple things were learned in a session, record them all at once:

```
## Learnings
- [2026-03-12 20:15] API rate limits at 100 req/min — added exponential backoff
- [2026-03-12 20:15] The auth middleware runs before CORS — order matters in startup.cs
- [2026-03-12 20:15] Integration tests need TEST_DB_URL env var or they silently skip
```

## When to Record

Record after:
- Completing a significant task
- Discovering something non-obvious about the codebase
- Hitting a bug and finding the root cause
- Making a decision about approach
- Finding an important file or convention

Do NOT record:
- Trivial or obvious facts
- Temporary state ("currently working on X")
- Things already captured in decision records
- Duplicate entries

## Important

- History is **append-only** — this is critical for git merge safety
- `.gitattributes` uses `merge=union` on history files — parallel agents won't conflict
- Entries should be self-contained — understandable without context from the session
- Keep entries concise but specific — "auth is weird" is useless, "auth middleware silently swallows 403s and returns 200" is valuable
