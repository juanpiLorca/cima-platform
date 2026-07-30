---
name: team-session-start
description: "Guided onboarding for the start of a session. Loads CLAUDE.md, directives, session-log, project-overview, active.md, and lists available skills. Producer + doc-keeper synthesize a status briefing and propose next actions. Alias: /start."
argument-hint: "[--quick (skip docs-stale check)]"
user-invocable: true
allowed-tools: Read, Glob, Grep, Bash, Write, Task, AskUserQuestion
---

When this skill is invoked (also as `/start`):

## 0. Bootstrap the full project scaffold (runs before everything else)

Every check below is conditional ("if missing") — this step is idempotent and
silently skips anything that already exists. Collect what was actually created
and notify the user with the exact list at the end of the step.

**0a. CLAUDE.md trio** — if `CLAUDE.md` is missing in the project root:
1. Read `.claude/templates/CLAUDE.template.md`
2. Write the template content to three files in the project root:
   - `CLAUDE.md`
   - `AGENTS.md`
   - `GEMINI.md`

**0b. Git repository** — if `git rev-parse --git-dir` fails:
1. Run `git init`
2. Write `.gitignore` with at least:
   ```
   .tmp/
   .env
   credentials.json
   token.json
   node_modules/
   ```

**0c. Directives** — if `directives/` is missing, create it with two skeletons:
- `directives/session-log.md` — header explaining it is the session bitácora
  (newest entry on top) plus one initial entry in the template's entry format
  (`## YYYY-MM-DD — Project scaffolded`, with today's date) recording that the
  scaffold was created by `/start`.
- `directives/project-overview.md` — the mandatory sections from
  CLAUDE.template.md § Project Documentation, each with a `_TBD_` placeholder:
  Project identity · Current status · Vision · Architecture & stack ·
  Key design decisions · Directory structure · Known constraints.

**0d. Session state** — if `production/session-state/active.md` is missing,
create it with minimal initial state:
```markdown
# Active Session State
**Status:** freshly scaffolded — no active task yet.
**Last update:** <today's date> (by /start bootstrap)
## Current task
None. Run /start step 5 to pick one.
```

**0e. Working directories** — create if missing:
- `execution/` (with an empty `.gitkeep`)
- `.tmp/`

**0e-bis. Project memory** — if `memory/MEMORY.md` is missing (project root —
NOT inside `.claude/`, which must stay a portable, project-agnostic harness),
create it with the standard header (one line per memory; what belongs here vs
session-log/project-overview/ADRs; curated by doc-keeper) and zero entries.
Memory files are one fact per file with frontmatter (`name`, `description`,
`metadata.type: gotcha | constraint | preference | reference`), body with
**Why:** and **How to apply:**, `[[name]]` links between related memories.
Per-agent memory (`memory/agents/<agent>/MEMORY.md`) is NOT scaffolded — it's
created lazily the first time an agent records a domain learning.

**0f. Global skill dependencies** — read the "Required global skills" manifest
in `.claude/docs/global-skills-map.md` and compare it against the skills
actually available in this session (the available-skills list the harness
provides; do NOT rely on globbing directories — plugin skills don't live in a
folder you can scan):
- Any **REQUIRED** skill missing → prominent warning in the briefing:
  "⚠ Missing required global skill: `<name>` — install it; the studio depends
  on it (see global-skills-map.md)."
- Any **RECOMMENDED** skill missing → one soft line listing them.
- Skills available in the session but absent from the map → flag the drift
  for `skill-curator` (one line, no action needed).

**Notification format:** "Scaffold check — created: [list]. Already present: [list or 'everything else']." If nothing was created, say nothing and continue.

## 1. Parse Arguments

- `--quick` → skip the doc-staleness check (doc-keeper sub-step), trust current state.

## 2. Gather Context (read all in parallel)

Read the following files. If a file is missing, note it but continue:

1. `CLAUDE.md` — 3-layer model + Studio overview
2. `directives/session-log.md` — last 3 entries (most recent on top)
3. `directives/project-overview.md` — current project state
4. `production/session-state/active.md` — machine-recoverable state
5. `.claude/docs/agent-roster.md` — who's available
6. `.claude/docs/agent-coordination-map.md` — workflow patterns
7. `memory/MEMORY.md` — project memory index (read individual memory
   files only when their description is relevant to the session's work)

Also run `Glob` for `Skills/*/SKILL.md` to enumerate available skills, and `git status --short` + `git log --oneline -10` for working-tree context.

## 3. Synthesize Status (parallel Tasks)

Spawn two subagents in parallel:

- `Task(producer)`: "Read the gathered context (active.md + session-log + project-overview). Synthesize: (1) where the studio left off, (2) what is open, (3) what the obvious next 1-3 actions are. Output as a markdown briefing under 300 words."
- `Task(doc-keeper)`: "Read project-overview.md and session-log.md. Verify project-overview describes a state from within the last 2 sessions. If stale, list specifically what's outdated. Output a 'Doc health' section."
  - SKIP if `--quick` was passed.

## 4. Render Briefing

Combine the two outputs into a single briefing rendered inline:

```
=== Personal AI Dev Studio — Session Briefing ===

[producer's synthesis]

=== Doc health (doc-keeper) ===
[doc-keeper's findings, or "skipped (--quick)"]

=== Available skills ===
[grouped: existing skills in Skills/, plus team-* in .claude/skills/]

=== Skill dependencies (global-skills-map.md) ===
[REQUIRED: all present ✓ / missing: list with ⚠]
[RECOMMENDED missing: soft list, or omit if complete]
[unmapped skills detected: list for skill-curator, or omit]

=== Working tree ===
Branch: <branch>
Uncommitted: <count> files
Recent commits:
  <last 5>
```

## 5. Confirm Next Action with User

Use `AskUserQuestion` with options derived from producer's "next 1-3 actions" suggestion:

- One option per suggested action (max 3)
- Always include: "Other / let me decide"

The user's pick becomes the active task; update `production/session-state/active.md` accordingly (asking permission first per collaboration protocol).

## Patterns Used

This skill implements the **Project Onboarding** pattern (custom for Personal AI Dev Studio). It is the canonical first step of any session — never skip it on the first turn.

See `.claude/docs/agent-coordination-map.md` for the full pattern catalog.