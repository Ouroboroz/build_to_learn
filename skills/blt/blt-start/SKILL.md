---
name: blt-start
description: BLT start — initialize a new learning project by researching the concept, proposing phases, and generating the full scaffold (code, viz, phase docs). Trigger when the user invokes /blt:start, says they want to start a new BLT learning project, or wants to learn a concept by building it from scratch. Also trigger if the user says "I want to understand X" or "help me learn X" in a context where a BLT project doesn't already exist.
---

# /blt:start

**Requires:** nothing  
**Produces:** `.blt/STATE.md`, `.blt/PROJECT.md`, `.blt/PHASES.md`, `.blt/PROJECT_INSIGHTS.md`, `.blt/BLT.log`, `src/` scaffold, `viz/` scaffold (if viz enabled), `.blt/phases/XX-name/BUILD.md` for every phase

## File Formats — Use Templates

All files written by this command must follow the exact formats in `~/.claude/skills/blt/templates/`.
The hooks parse STATE.md and PHASES.md with awk — deviating from the template format breaks them.

| File | Template | Critical constraint |
|------|----------|-------------------|
| `.blt/STATE.md` | `templates/STATE.md` | One `key: value` per line, no colons in values |
| `.blt/PHASES.md` | `templates/PHASES.md` | Exactly 5 columns: id\|name\|status\|medium\|est_hours |
| `.blt/PROJECT.md` | `templates/PROJECT.md` | — |
| `.blt/phases/NN-name/BUILD.md` | `templates/BUILD.md` | Probe Areas section required |

Read the relevant template before writing each file. Do not add columns to PHASES.md.

## `--quick` flag

If invoked as `/blt:start --quick`, skip Step 2 (research) entirely. Go directly from intent gathering to medium selection using your existing knowledge of the concept. This is for users who partially understand the concept already and just want the build structure fast.

Add `research: skipped (--quick flag)` to the Research Findings section of PROJECT.md so it's clear why research is absent.

## Spike context

If `.blt-spike/SPIKE.md` exists in the current directory, read it before Step 2. Use it to inform the research step — skip re-investigating anything the spike already covered and note in PROJECT.md what the spike validated.

## Existing project check

Before doing anything, check if `.blt/` already exists in the current directory. If it does, read STATE.md and ask: "A BLT project already exists here ([project name], last updated [date]) — resume it or start fresh?" Never silently overwrite.

## Step 1 — Gather intent

Ask:
1. "What concept do you want to understand?"
2. "What language are you building in?" (default: Python — accept without asking if context is clear)

Then ask 2–3 focused clarifying questions to understand:
- How deep is the confusion? (skimmed a paper vs. tried to implement vs. completely new)
- What does the user already know that's adjacent to this concept?
- Is there a specific thing that isn't clicking?

Do not ask more than 3 clarifying questions. Stop when you have enough to research.

## Step 2 — Research the concept

Before proposing any phases or choosing a medium, research the concept thoroughly using web search and your own knowledge. This ensures phase proposals are grounded in the actual structure of the concept, not surface familiarity.

Investigate:
- What are the core mechanics that are non-obvious from reading alone?
- What do most people misunderstand or gloss over?
- What is the minimum buildable unit that would prove genuine understanding?
- Where are the natural phase boundaries in this concept?
- Are there prerequisites the user should understand first?

**Prerequisite flagging:** If research reveals meaningful prerequisites the user may not have, surface them explicitly:

> "Before diving into [concept], you'll want to understand:
>  - [Prerequisite A] — [why it matters]
>  - [Prerequisite B] — [why it matters]
>
>  Want to address these first, or proceed directly?"

Do not block. Inform and let the user decide.

Write all research findings into PROJECT.md (see structure below). This becomes the persistent context for all subsequent commands.

## Step 3 — Propose medium and viz

Based on the concept type, select a medium from this taxonomy:

| Medium | When To Use |
|---|---|
| `implement-scratch` | Data structures, algorithms, model mechanics, core ML concepts |
| `toy-system` | System behaviors, paper reimplementations, simplified real tools |
| `notebook-forward` | Exploratory ML, forward passes, step-by-step concept unrolling |
| `instrument-benchmark` | Why is X fast, how does Y scale, behavior under load |
| `build-with-library` | Unfamiliar libraries or frameworks |
| `parser-encoder` | Protocols, data formats, specs, RFCs |

Separately decide on viz (yes/no): enable viz when the concept has spatial, geometric, or behavioral intuition worth seeing. Viz is project-level — one decision, not per phase.

Explain your reasoning for both choices, then ask the user to confirm. Do not proceed until confirmed.

## Step 4 — Propose phases

Write a draft PHASES.md and present it in chat (do not write to disk yet). Include:
- Phase ID, name, medium, estimated hours
- One-sentence justification for each phase

**Phase count heuristic:**
- Simple concept (1–2 days) → 2–3 phases
- Medium concept (a weekend) → 3–5 phases
- Complex system (1–2 weeks) → 5–8 phases
- Never more than 8 phases

Surface total estimated hours before asking for confirmation. Let the user push back — revise until approved. Once approved, write PHASES.md to disk. Phases are locked after this point.

## Step 5 — Define hook interface (if viz enabled)

Before spawning any subagents, define the hook interface spec. This spec is fixed — neither subagent may deviate from it:

```python
def blt_viz_init(config: dict) -> None:
    """Called once at startup to initialize visualization with config."""
    ...

def blt_viz_update(state: dict) -> None:
    """Called whenever state changes. Push current state to viz."""
    ...
```

Document what keys `config` and `state` must contain for this specific concept.

## Step 6 — Spawn subagents

Spawn all subagents simultaneously. Each has a strictly defined output directory and must never write outside it.

**Subagent A — Code Scaffold**
- Input: concept, language, medium type, phase list, hook interface spec (if viz)
- Output directory: `src/` (or `notebooks/` if notebook-forward)
- Writes: class stubs, interfaces, helpers, data loading, test harness, TODO-marked core methods, full teaching annotations
- Rules: never writes to `.blt/` or `viz/`

**Subagent B — Viz Scaffold** (only if viz: true)
- Input: concept, viz type, language, hook interface spec
- Output directory: `viz/`
- Writes: standalone viz file with working placeholder data; hook implementations matching interface spec exactly
- Rules: never writes to `src/` or `.blt/`

**Subagent C — Phase Docs**
- Input: approved PHASES.md, medium type per phase, concept, research findings
- Output directory: `.blt/phases/`
- Writes: `XX-phase-name/BUILD.md` for every phase — Mental Model section, task list, scaffold map, and **probe areas** (not pre-written questions)
- Rules: never writes to `src/` or `viz/`; generates all BUILD.md files in one pass for cross-phase consistency

**On probe areas vs. forcing questions:** Do not write specific forcing questions in BUILD.md. Write 3–5 rough probe areas instead — concepts to think about during the build. The actual questions are generated dynamically at `/blt:review` time, based on what the user actually implemented. Example probe areas:
```
## Probe Areas
- Time complexity of the core operation
- Why this data structure choice over alternatives
- What breaks under edge cases
- The intuition behind the key parameter
```

**Non-interference contract:** All subagents receive their full input from the primary before spawning. They never communicate with each other. Only the primary writes STATE.md.

## Step 7 — Validate scaffold

After all subagents complete, validate before writing STATE.md:
- Does the code parse without errors?
- Are all TODO-marked methods clearly described?
- If viz: do hook signatures in `src/` match those in `viz/` exactly?
- Does every phase have a BUILD.md?

If validation fails, fix the specific issue and rerun validation for that item only. Never show the user a broken scaffold.

## Step 8 — Write STATE.md

Only after full validation passes:

1. Set `state: partial`
2. Write STATE.md with all fields populated (see schema below)
3. Write `.blt/PROJECT_INSIGHTS.md` (empty, append-only)
4. Initialize `.blt/BLT.log` with first entry
5. Set `state: valid`

**STATE.md schema:**
```markdown
# BLT State

blt_version: 0.1
state: valid
project: "[project name]"
status: active
language: [language]
created: [YYYY-MM-DD]
last_updated: [YYYY-MM-DD]

## Viz
enabled: [true/false]
type: [viz type or n/a]
path: [viz/file.html or n/a]

## Current Phase
active_phase: none

## Phases
| id  | name  | status  | medium  | est_hours |
|-----|-------|---------|---------|-----------|
| 01  | ...   | pending | ...     | N         |
```

## Step 9 — Present summary

Tell the user:
- What was generated and where
- Which files have TODOs for them to implement
- The viz hook interface (if viz enabled) and how to call it

Then close with this exactly:

> "You're ready to build. Run:
> ```
> /clear
> /blt:phase 01
> ```
> `/clear` gives you a fresh context window. The SessionStart hook will re-inject your project state automatically."

---

## PROJECT.md structure

```markdown
# [Project Name]

## Concept
[What the user wants to understand, in their words]

## What The User Already Knows
[Captured from clarifying questions]

## Research Findings
### Core Mechanics
[Non-obvious parts found through research]

### Common Misconceptions
[What people typically get wrong]

### Minimum Buildable Unit
[The smallest thing that proves understanding]

### Prerequisites Flagged
[Any prerequisites surfaced, and whether user chose to address them]

## Medium
[Selected medium and justification]

## Viz
[Viz decision and justification]

## Language
[Selected language]
```
