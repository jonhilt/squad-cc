---
name: squad-decide
description: This skill should be used when the user or an agent says "record a decision", "squad decide", "log this decision", "we decided to", "decision record", or wants to capture a technical or architectural decision in the project's .squad/ folder. Also triggers on "/squad-decide".
tools: Read, Write, Edit, Glob
---

# Squad Decide

Record team decisions in the project's `.squad/decisions/` folder. Decisions are the institutional memory of *why* things were built a certain way.

## When to Use

- A technical choice was made (library, pattern, architecture)
- A direction was chosen over alternatives
- A constraint or boundary was established
- Something was deliberately *not* done (and why)

## Decision Format

Create a file in `.squad/decisions/inbox/{author}-{slug}.md`:

```markdown
---
author: {agent-name}
date: {ISO date}
summary: {one-line summary}
status: pending
references: []
---

# {Summary}

## Context
{What prompted this decision? What problem were we solving?}

## Decision
{What was decided. Be specific.}

## Alternatives Considered
{What else was considered and why it was rejected.}

## Consequences
{What follows from this decision — both positive and trade-offs.}
```

## Execution Steps

### 1. Locate .squad/

Find the `.squad/` folder in the project. If it doesn't exist, inform the user they need to run `/squad-init` first.

### 2. Determine Decision Details

Extract from context or ask:
- **Author** — which agent or person is making the decision
- **Summary** — one-line description
- **Context** — what prompted it
- **Decision** — what was chosen
- **Alternatives** — what else was considered (if known)
- **Consequences** — what follows

### 3. Generate Filename

Sanitise the author and summary into a slug:
- Lowercase
- Replace spaces with hyphens
- Remove special characters
- Format: `{author}-{slug}.md`

Example: `lead-use-postgres-over-sqlite.md`

### 4. Write Decision File

Write to `.squad/decisions/inbox/{filename}`.

### 5. Update Decision Log

Append a row to `.squad/decisions/log.md`:

```
| {next-number} | {date} | {author} | {summary} | [→](inbox/{filename}) |
```

### 6. Confirm

Output confirmation:

```
Decision recorded: {summary}
Author: {author}
File: .squad/decisions/inbox/{filename}
Status: pending (in inbox for review)
```

## Decision Lifecycle

1. **Inbox** — newly recorded, pending review
2. **Accepted** — reviewed and confirmed (update `status: accepted` in frontmatter)
3. **Superseded** — replaced by a later decision (update `status: superseded`, add `superseded_by: {link}`)

## Important

- Decisions are append-only — never delete, only supersede
- Keep summaries short and scannable
- Include alternatives even if they seem obvious now — future-you won't remember
- Reference related decisions or issues when relevant
- Any agent can record a decision — attribution matters
