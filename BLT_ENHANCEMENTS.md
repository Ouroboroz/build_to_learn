# BLTI — Enhancements & Improvements
### Addendum to BLT_SPEC.md v0.1

---

## How To Use This Document

This document is an addendum to `BLT_SPEC.md`. It defines enhancements, new commands, and system improvements to be built on top of the core spec. Claude Code should read `BLT_SPEC.md` first, then this document. When something here conflicts with the core spec, this document takes precedence as it represents a later design decision.

Do not build anything in this document until the core spec is fully implemented and working.

---

## 1. Hooks

Hooks are shell scripts that fire automatically at specific points in the Claude Code lifecycle. They live in `.claude/settings.json` and are installed by the BLTI installer alongside the skill files. Hooks are the deterministic control layer — they fire regardless of what Claude decides to do.

BLTI installs 5 hooks. Each is described below with its exact trigger, behavior, and output.

### 1.1 SessionStart — Context Loader

**Trigger:** Every time a Claude Code session starts in a directory containing `.blti/`

**Behavior:**
1. Reads `STATE.md` — checks `state: valid`, reads `active_phase` and `project`
2. Reads the active phase `BUILD.md`
3. Counts insights logged in `INSIGHTS.md` for the active phase
4. Injects a context block into Claude's session so it knows where the user is without running `/blt:status`

**Injected context format:**
```
[BLTI Context]
Project: Understanding HNSW  |  v0.1
Active phase: 03 — Search traversal  (implement-scratch, ~4h)
Insights logged this phase: 3
Last updated: 2026-04-18

Run /blt:status for full project view.
```

**Also loads:** `HANDOFF.md` if it exists (see Section 3 — Session Handoff). After loading, deletes `HANDOFF.md` so it doesn't load stale context on the next session.

**Config path:** `~/.claude/settings.json` → `SessionStart`

---

### 1.2 PostToolUse — Audit Logger

**Trigger:** Every Write, Edit, or MultiEdit tool call

**Behavior:** Appends a structured entry to `.blti/BLTI.log` with timestamp, tool name, and file path. This extends the existing command-invocation log to also capture file-level writes — giving a complete picture of what Claude scaffolded vs what the user built.

**Log entry format:**
```
2026-04-18T16:45:22  PostToolUse:Write     src/hnsw.py
2026-04-18T16:47:01  PostToolUse:Edit      src/hnsw.py
```

**Note:** This hook never blocks. It is async and append-only. If the log write fails, it fails silently — never interrupts Claude's work.

---

### 1.3 PostToolUse — `# BLT:` Tag Scanner

**Trigger:** Every Read tool call on files inside `src/` or `notebooks/`

**Behavior:**
1. Scans the file content for lines containing `# BLT:` (or the configured `insight_tag` from `config.yaml`)
2. For any new tags not already in `INSIGHTS.md`, appends them as timestamped insight entries
3. Marks the tag as captured by appending `# [captured]` inline — so it is never double-captured

**Example in user's code:**
```python
def search(self, query, k):
    # BLT: greedy search works because upper layers act as a coarse index
    ...
```

**What gets written to INSIGHTS.md:**
```
2026-04-18T16:52:11  [code-tag]  greedy search works because upper layers act as a coarse index
                                  src/hnsw.py:14
```

**Why this exists:** The lowest-friction insight capture. The user writes a comment naturally while coding — no context switch, no command, no articulation required. Claude Code reads files constantly; this hook piggybacks on that.

**The `insight_tag` is configurable** in `~/.blti/config.yaml`. Default is `BLT:`. Users can change it to match their existing comment style.

---

### 1.4 Stop — Insight Nudge

**Trigger:** When Claude finishes responding during an active build phase

**Behavior:** Appends a single non-blocking line to Claude's response:

```
💡 Something click? Drop a # BLT: comment in your code or run /blt:insight "..."
```

Only fires if:
- A phase is currently `active` in STATE.md
- The session has been running for more than 10 minutes (avoids nudging on quick /blt:ask responses)
- The user has not logged an insight in the last 20 minutes

**Does not fire** during `/blt:review`, `/blt:complete`, or `/blt:skip` — those commands handle insight capture themselves.

---

### 1.5 SubagentStop — Output Validator

**Trigger:** When any subagent spawned by BLTI completes

**Behavior:**
1. Reads the subagent's designated output directory from STATE.md
2. Checks: is the directory non-empty? Do the files parse (Python syntax check, markdown lint)?
3. If validation passes: exits 0, primary agent proceeds to merge
4. If validation fails: exits 2 with a descriptive error, primary agent catches and reruns that specific subagent only

**This is the safety net for silent subagent failures.** Without it, a subagent that produces an empty or malformed output propagates to the merge step and corrupts the scaffold.

**Validation checks by subagent type:**
```
Subagent A (code scaffold):   python -m py_compile on all .py files
Subagent B (viz scaffold):    check viz/ is non-empty, HTML parses
Subagent C (phase docs):      check all BUILD.md files exist and are non-empty
Complete subagents:           check tmp/phase-XX-summary.md exists and is non-empty
```

---

## 2. New Commands

### 2.1 `/blt:spike`

**Purpose:** A throwaway 30-minute experiment to validate that a concept is actually buildable before committing to a full project. Prevents the frustrating experience of getting 3 phases in and discovering the scope was wrong from the start.

**Requires:** nothing
**Produces:** `.blti-spike/` directory (temporary, gitignored by default)

**Flow:**
1. Claude asks: "What do you want to validate?" — one focused question, not a full concept
2. Claude proposes one small experiment with a clear pass/fail condition
3. Claude scaffolds a minimal throwaway environment — no full class structure, no viz, no phases. Just enough to run the experiment.
4. User runs the experiment
5. Claude asks: "Did it work? What did you learn?"
6. Claude writes a 3-sentence spike summary: what was tested, what the result was, whether to proceed to `/blt:start`

**Spike summary is stored** in `.blti-spike/SPIKE.md`. If the user runs `/blt:start` afterwards in the same directory, Claude reads `SPIKE.md` and uses it to inform the research step — skipping re-investigation of what the spike already covered.

**Cleanup:** `.blti-spike/` can be deleted at any time. It is never referenced by the core BLTI system unless `/blt:start` is run in the same directory.

---

### 2.2 `/blt:revisit [project-path]`

**Purpose:** Spaced repetition for completed projects. Resurfaces what you built, tests whether you still understand it, and suggests what to rebuild if retention has faded.

**Requires:** At least one project with status `complete` in STATE.md
**Produces:** Nothing written unless the user requests a rebuild

**Flow:**
1. If no `project-path` given: Claude reads `~/.blti/config.yaml` for `library_path` (if library is enabled) and lists completed projects. User selects one.
2. Claude reads the project's `OUTPUT.md` and all `REVIEW.md` files
3. Claude runs a verbal retention check — asks 3-5 questions drawn from the original forcing questions. Not the same questions verbatim, but the same concepts probed differently.
4. Claude evaluates answers and gives one of three verdicts:
   - **Retained** — "You've got this. No rebuild needed."
   - **Partial** — "Phase 02 feels shaky. Consider rebuilding just that phase."
   - **Faded** — "Recommend a full rebuild. A lot has faded."
5. If rebuild recommended: Claude offers to open a new `/blt:start` session on the same concept, with the original `OUTPUT.md` as additional research context

**Revisit interval suggestion:** Claude notes in the verdict how long since the project was completed and suggests when to revisit again (roughly: 1 week, 1 month, 3 months — informal, not automated).

---

### 2.3 `/blt:paper <arxiv-url-or-pdf-path>`

**Purpose:** Paper-driven learning. A dedicated intake for when the learning source is a specific research paper rather than a general concept.

**Requires:** An arXiv URL or a path to a local PDF
**Produces:** Same outputs as `/blt:start` — STATE.md, PROJECT.md, PHASES.md, full scaffold

**Flow:**
1. Claude fetches or reads the paper
2. Claude extracts:
   - Core contribution (what does this paper claim to do that others don't?)
   - Key methodology (the mechanism that makes it work)
   - Minimum implementable unit (the smallest thing you could build to verify the core claim)
   - Prerequisites (what do you need to understand first?)
3. Claude presents its extraction to the user: "Here's what I think the buildable core of this paper is — does this match what you want to understand?"
4. User confirms or corrects
5. From here, flow continues identically to `/blt:start` from step 4 (medium selection, phase proposal, scaffold generation)

**PROJECT.md gets a Paper section:**
```markdown
## Paper
Title: [paper title]
Authors: [authors]
URL: [arxiv url]
Core Contribution: [Claude's extraction]
Minimum Buildable Unit: [Claude's extraction]
```

**Note:** `/blt:paper` replaces the research step of `/blt:start` — the paper IS the research. Claude does not additionally web-search the concept unless prerequisites need investigation.

---

### 2.4 `/blt:config`

**Purpose:** Interactive editor for `~/.blti/config.yaml`. Creates the config file if it doesn't exist.

**Requires:** nothing
**Produces:** `~/.blti/config.yaml`

**Flow:**
Claude presents current config values and asks about each setting interactively. User can accept defaults or change values. Claude writes the updated YAML.

**Full config schema:**
```yaml
# ~/.blti/config.yaml
version: 0.1

# Default language for new projects (can be overridden per project)
default_language: python

# Comment tag scanned by the BLT: hook in your source files
insight_tag: "BLT:"

# Library — opt-in only. Disabled by default.
# If enabled, /blt:complete appends to CONCEPTS.md at library_path.
# /blt:revisit can browse all completed projects in library_path.
library:
  enabled: false
  path: ~/blti-library     # only used if enabled: true

# Spike — controls spike behavior
spike:
  gitignore: true          # auto-add .blti-spike/ to .gitignore
```

**If `library.enabled: false`:**
- `/blt:revisit` without a path argument asks the user to provide a project path manually
- `CONCEPTS.md` is never written
- No library directory is created

**The user can also edit `~/.blti/config.yaml` directly** — it's just YAML, no special tooling required.

---

## 3. Session Handoff

Not a command — an automatic behavior driven by the `Stop` hook and `SessionStart` hook working together.

**When a session ends** (Stop hook fires) during an active build phase, Claude writes `.blti/HANDOFF.md`:

```markdown
# BLTI Session Handoff
Generated: 2026-04-18T17:45:00

## Where You Were
Project: Understanding HNSW
Active phase: 03 — Search traversal
Phase status: active (not yet built)

## What Was Happening
[1-2 sentence summary of what Claude was doing or discussing]

## What's Next
[The most logical next action — e.g. "Implement the `search()` method in src/hnsw.py"]

## Open Questions
[Any unresolved questions from the session that should be picked up]
```

**When the next session starts** (SessionStart hook), Claude reads `HANDOFF.md` and includes it in the injected context. After loading, `HANDOFF.md` is deleted so it never loads stale context.

**Why this matters:** Learning sessions get interrupted constantly — a meeting, end of day, a different task. Without handoff, returning to a project means re-orienting yourself from scratch. With handoff, you open Claude Code and it already knows where you left off.

---

## 4. Enhancements to Existing Commands

### 4.1 `/blt:start --quick`

A `--quick` flag that skips the full research step (Section 5.3.1 of the core spec) for concepts the user partially understands already.

**Usage:** `/blt:start --quick`

**Behavior:** Claude skips web research and goes directly to clarifying questions → medium selection → phase proposal. Phase proposals are based on Claude's existing knowledge of the concept rather than fresh research.

**When to use:** You've used the tool before, read about it, or just want to get scaffolding fast. You're not starting from confusion — you just want the build structure.

**PROJECT.md note:** Adds `research: skipped (--quick flag)` to the Research Findings section so it's clear why research is absent.

---

### 4.2 Dynamic Forcing Questions (review-time generation)

**Change from core spec:** Forcing questions are no longer generated at kickoff. They are generated at `/blt:review` time, after Claude reads the user's actual implementation.

**New behavior at `/blt:start`:**
Subagent C (Phase Docs) writes `BUILD.md` with **placeholder probe areas** instead of specific questions:
```markdown
## Probe Areas
- Time complexity of the core operation
- Why this data structure choice over alternatives
- What breaks under edge cases
- The intuition behind the key parameter
```

These are rough areas to think about during the build — not questions to answer.

**New behavior at `/blt:review`:**
Before running the forcing question sequence, Claude reads the user's implementation in `src/` and generates 3-5 specific questions based on actual choices made in the code:

```
"You used a max-heap in your layer selection — why not a sorted list?
 What does that choice cost you in space?"

"Your ef_construction is hardcoded to 200. What happens to recall
 if you drop it to 20? Have you tested this?"
```

These questions are written into `REVIEW.md` alongside the answers — so they reflect the actual build, not a generic concept template.

**Why this is better:** Questions generated from real code are harder, more specific, and more honest. A question like "explain HNSW search" can be answered from reading. A question like "explain why *you* chose this stopping condition" can only be answered by having built it.

---

## 5. Opt-In Library System

Only exists if `library.enabled: true` in `~/.blti/config.yaml`. Never assumed, never created automatically.

### 5.1 `CONCEPTS.md` — Cross-Project Concept Graph

A flat file at `library_path/CONCEPTS.md`. Claude appends to it during `/blt:complete` for every project.

**Format:**
```markdown
# BLTI Concept Library

## HNSW
Built: 2026-04-18
Project path: ~/projects/hnsw-learning
Medium: implement-scratch
Connects to: ANN, vector-search, RAG-pipelines, skip-lists
One-line: Hierarchical navigable small world graph for approximate nearest neighbor search.
OUTPUT: ~/projects/hnsw-learning/.blti/OUTPUT.md

## Attention Mechanism
Built: 2026-03-10
Project path: ~/projects/attention-learning
Medium: notebook-forward
Connects to: transformers, self-attention, positional-encoding
One-line: Scaled dot-product attention with learned Q/K/V projections.
OUTPUT: ~/projects/attention-learning/.blti/OUTPUT.md
```

**Claude populates this** during `/blt:complete` by reading the project's `OUTPUT.md` and `PROJECT.md`. The user never writes to it directly.

**"Connects to" field:** Claude infers concept connections based on the project content and any existing entries in `CONCEPTS.md`. Over time this becomes a loose personal knowledge graph — readable as a flat file, not requiring any visualization tooling.

### 5.2 `/blt:library`

Only available if `library.enabled: true`.

**Requires:** `library_path/CONCEPTS.md` exists
**Produces:** nothing written

Reads `CONCEPTS.md` and prints a summary:
```
BLTI Library — 7 concepts built

Recent:
  HNSW              2026-04-18   implement-scratch
  Attention         2026-03-10   notebook-forward
  RAFT consensus    2026-02-28   toy-system

Clusters:
  Vector search:    HNSW → ANN → vector-search
  Transformers:     Attention → positional-encoding → layer-norm
  Systems:          RAFT → Paxos

Run /blt:revisit to test retention on any concept.
```

---

## 6. `/blt:spike` File Structure

```
your-spike-directory/
└── .blti-spike/
    ├── SPIKE.md          ← what was tested, result, proceed or not
    └── src/              ← throwaway experiment code (no scaffold standards)
```

`.blti-spike/` is added to `.gitignore` automatically if `spike.gitignore: true` in config (default: true).

---

## 7. Updated Command List

Full command list including enhancements:

```
Core workflow:
  /blt:help         → commands + canonical flow
  /blt:status       → project dashboard
  /blt:start        → kickoff (--quick flag available)
  /blt:phase        → activate phase
  /blt:insight      → structured insight capture
  /blt:review       → formalize insights, dynamic forcing questions
  /blt:ask          → open pairing
  /blt:skip         → Claude completes phase without user building
  /blt:complete     → synthesize OUTPUT.md

New commands:
  /blt:spike        → throwaway pre-project experiment
  /blt:revisit      → spaced repetition, retention check
  /blt:paper        → paper-driven project intake
  /blt:config       → interactive config editor
  /blt:library      → cross-project concept map (opt-in only)
```

---

## 8. Updated Installer Behavior

The `npx blti --install` installer now additionally:

1. Creates `~/.blti/config.yaml` with defaults if it doesn't exist
2. Installs hooks into `~/.claude/settings.json`:
   - `SessionStart` → context loader + handoff reader
   - `PostToolUse` (Write/Edit/MultiEdit) → audit logger
   - `PostToolUse` (Read) → `# BLT:` tag scanner
   - `Stop` → insight nudge + handoff writer
   - `SubagentStop` → output validator
3. Asks during install: "Enable the BLTI library? (y/n)" — sets `library.enabled` accordingly
4. If library enabled: asks for `library_path`, creates directory, initializes empty `CONCEPTS.md`

---

## 9. What Is Explicitly Out Of Scope

These were considered and deliberately excluded:

- **W&B / experiment tracking integration** — couples BLTI to a specific tool, not everyone uses it
- **A full SDK** — premature until people are building on top of BLTI
- **Automated spaced repetition scheduling** — `/blt:revisit` suggests intervals informally; no scheduler, no notifications, no cron jobs
- **Visualization of CONCEPTS.md** — it's a flat file intentionally; no graph rendering, no web UI
- **Prompt injection scanning** — BLTI's insight captures are simple strings, not user-controlled text flowing into agent prompts like GSD's planning artifacts
- **Git commit hooks** — BLTI does not own your git workflow
- **Context window warnings** — less critical for focused learning sessions than for GSD's long build sessions
