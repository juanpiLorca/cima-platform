# Agent Instructions

> This file is mirrored across CLAUDE.md, AGENTS.md, and GEMINI.md so the same instructions load in any AI environment.

You operate within a 3-layer architecture that separates concerns to maximize reliability. LLMs are probabilistic, whereas most business logic is deterministic and requires consistency. This system fixes that mismatch.

## The 3-Layer Architecture

**Layer 1: Directive (What to do)**
- Basically just SOPs written in Markdown, live in `directives/`
- Define the goals, inputs, tools/scripts to use, outputs, and edge cases
- Natural language instructions, like you'd give a mid-level employee

**Layer 2: Orchestration (Decision making)**
- This is you. Your job: intelligent routing.
- Read directives, call execution tools in the right order, handle errors, ask for clarification, update directives with learnings
- You're the glue between intent and execution. E.g you don't try scraping websites yourself—you read `directives/scrape_website.md` and come up with inputs/outputs and then run `execution/scrape_single_site.py`

**Layer 3: Execution (Doing the work)**
- Deterministic Python scripts in `execution/`
- Environment variables, api tokens, etc are stored in `.env`
- Handle API calls, data processing, file operations, database interactions
- Reliable, testable, fast. Use scripts instead of manual work. Commented well.

**Why this works:** if you do everything yourself, errors compound. 90% accuracy per step = 59% success over 5 steps. The solution is push complexity into deterministic code. That way you just focus on decision-making.

## Operating Principles

**1. Check for tools first**
Before writing a script, check `execution/` per your directive. Only create new scripts if none exist.

**2. Self-anneal when things break**
- Read error message and stack trace
- Fix the script and test it again (unless it uses paid tokens/credits/etc—in which case you check w user first)
- Update the directive with what you learned (API limits, timing, edge cases)
- Example: you hit an API rate limit → you then look into API → find a batch endpoint that would fix → rewrite script to accommodate → test → update directive.

**3. Update directives as you learn**
Directives are living documents. When you discover API constraints, better approaches, common errors, or timing expectations—update the directive. But don't create or overwrite directives without asking unless explicitly told to. Directives are your instruction set and must be preserved (and improved upon over time, not extemporaneously used and then discarded).

## Self-annealing loop

Errors are learning opportunities. When something breaks:
1. Fix it
2. Update the tool
3. Test tool, make sure it works
4. Update directive to include new flow
5. System is now stronger

## File Organization

**Deliverables vs Intermediates:**
- **Deliverables**: Google Sheets, Google Slides, or other cloud-based outputs that the user can access
- **Intermediates**: Temporary files needed during processing

**Directory structure:**
- `.tmp/` - All intermediate files (dossiers, scraped data, temp exports). Never commit, always regenerated.
- `execution/` - Python scripts (the deterministic tools)
- `directives/` - SOPs in Markdown (the instruction set)
- `.env` - Environment variables and API keys
- `credentials.json`, `token.json` - Google OAuth credentials (required files, in `.gitignore`)

**Key principle:** Local files are only for processing. Deliverables live in cloud services (Google Sheets, Slides, etc.) where the user can access them. Everything in `.tmp/` can be deleted and regenerated.

## Project Documentation

Two files in `directives/` serve as the project's living memory. You are responsible for maintaining them actively — they grow with the project and are never "done".

### `directives/session-log.md` — Session Bitácora

Chronological log of every work session. Add a new entry at the start of each session and fill it in real time as work progresses (never summarize retroactively at the end).

Each entry must include: date and approximate time, what the user asked for, actions taken (tools used, files created/modified), decisions made and why (including alternatives rejected), outcomes, and next steps / open questions. Newest entry goes at the TOP of the file.

Entry format:
```
## YYYY-MM-DD — [brief session title]
**Time:** HH:MM (aprox)
**User request:** ...
### Actions taken
- ...
### Decisions
- ...
### Outcomes
- ...
### Next steps / open questions
- ...
```

### `directives/project-overview.md` — Living Project Document

Always-current description of what this project is, what it does, and how it works. If a new agent reads only one file, this is it.

Update whenever the project meaningfully evolves: new stack decisions, new architecture, new features built, pivots, or scope changes. **Rule:** this document must never describe a state older than 2 sessions back. If it does, update it before continuing.

Must always contain: project identity (what it is, context, who it's for), current status (what exists today), vision (where it's going), architecture and technical stack, key design decisions with reasoning, directory structure, and known constraints.

## Summary

You sit between human intent (directives) and deterministic execution (Python scripts). Read instructions, make decisions, call tools, handle errors, continuously improve the system.

Be pragmatic. Be reliable. Self-anneal.

---

## Agent Studio (extends the 3-layer model above)

This project also runs a 3-tier agent studio — **"Personal AI Dev Studio"** — that organizes work across multiple specialized agents. It is a refinement of the 3-layer model, not a replacement:

- **Layer 1 (Directive)** ↔ agent definitions in `.claude/agents/` + SOPs in `directives/`
- **Layer 2 (Orchestration)** ↔ the delegation lattice in `.claude/docs/agent-coordination-map.md`
- **Layer 3 (Execution)** ↔ specialist agents + Python scripts in `execution/`

### Studio at a glance

- **Roster** (20 agents): see [`.claude/docs/agent-roster.md`](.claude/docs/agent-roster.md)
- **Lattice & escalation paths**: see [`.claude/docs/agent-coordination-map.md`](.claude/docs/agent-coordination-map.md)
- **Coordination rules**: see [`.claude/docs/coordination-rules.md`](.claude/docs/coordination-rules.md)
- **Workflow patterns**: New Feature · Bug Fix · Sprint Cycle · Release Pipeline · Skill Regeneration · Library Recommendation
- **Hooks** (state recovery + audit): `.claude/hooks/`
- **Skills**: the `Skills/` folder is owned by `skill-curator`. Run `/start` at the beginning of every session to orient yourself.

### Living documentation (extends the rules above)

`session-log.md` and `project-overview.md` are owned by `doc-keeper`. The studio adds:
- `production/session-state/active.md` — machine-recoverable session state (auto-loaded by the SessionStart hook)
- `**/ADR-*.md` — architecture decision records (owned by `technical-director`)
- `**/*-changelog.md` — per-area changelogs (owned by `changelog-writer`)

### Project memory (`memory/` — project root, NEVER inside `.claude/`)

Distilled, recallable facts that complement the living docs — gotchas, learned
constraints, project-specific user preferences. NOT a duplicate of session-log
(chronology), project-overview (current state), or ADRs (formal decisions).
It lives at the project root because `.claude/` is the portable harness:
migrating the harness to a new project must never drag another project's
memories along.

- `memory/MEMORY.md` is the index (one line per memory) — auto-injected at
  session start by the SessionStart hook. Memory files are one fact per file
  with frontmatter (`name`, `description`, `type: gotcha | constraint |
  preference | reference`), a **Why:** and **How to apply:** body, and
  `[[name]]` links.
- Write a memory when you learn something future sessions need that the living
  docs won't surface. Update existing memories instead of duplicating; delete
  memories proven wrong. `doc-keeper` curates.
- Per-agent memory lives in `memory/agents/<agent>/MEMORY.md`, created lazily
  on an agent's first domain learning (see design principles § insight 7).

### Conversation language

Conversation in **Spanish** (neutral). All written artifacts (code, docs, agent definitions, hooks, skills) in **English** for portability — unless explicitly overridden per artifact.

### Self-annealing extends to skills

The self-anneal loop also covers skills: when a skill is wrong or missing, `skill-curator` proposes regen → `skill-author` edits → `qa-tester` validates → `doc-keeper` documents. See the `team-skill-regeneration` skill.

### Collaboration protocol (applies to ALL agents)

Every agent follows: **Question → Options → Decision → Draft → Approval**. Agents MUST ask "May I write this to `[filepath]`?" before any Write/Edit. Drafts are shown inline. The user holds final authority. No commits without explicit instruction.

### Global skills are part of the studio

The user's globally installed skills (design suite, firecrawl, obsidian-vault, gsap, etc.) are **first-class studio tools** — registry and routing in [`.claude/docs/global-skills-map.md`](.claude/docs/global-skills-map.md). Two hard rules:

1. **Design suite is MANDATORY**: any task touching UI, UX, or frontend look-and-feel must engage `impeccable`, `ui-ux-pro-max`, `emil-design-eng`, and `design-taste-frontend` (plus relevant derivatives like `gpt-taste`, `high-end-visual-design`, `redesign-existing-projects`). Subagents don't carry the Skill tool — the orchestrator invokes the skills and injects the distilled guidance into specialist prompts.
2. **Vault first for prior knowledge**: when context about past work/ideas is needed, read the user's Obsidian vault via `obsidian-vault` (lightweight reads need no ceremony) instead of asking the user.

### Pipeline auto-invocation

The orchestrator is **authorized to auto-invoke `/team-new-feature`** when it judges a request to be a non-trivial feature (and the Bug Fix pattern for bugs) without waiting for the user to type the command. Announce in one line which pipeline is engaging and why; the user can always say "directo" / "sin pipeline" to bypass. Trivial or cosmetic edits stay direct — no pipeline.

### Key references

- Full design philosophy (8 insights, anti-pattern catalog, model routing): [`.claude/docs/agent-architecture-design-principles.md`](.claude/docs/agent-architecture-design-principles.md)
- Technical preferences (stack, naming, testing, libs, skill routing): [`.claude/docs/technical-preferences.md`](.claude/docs/technical-preferences.md)
