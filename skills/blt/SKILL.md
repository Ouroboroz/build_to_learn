---
name: blt
description: BLT (Build To Learn) — a framework for understanding concepts deeply by building them from scratch. Trigger on any /blt or /blt:* command. Also trigger when the user says they want to understand a concept by building it, wants to start a learning project, asks about their current BLT phase or project status, wants to capture an insight mid-build, is done building and wants a review, is stuck and wants to ask a question, wants to skip a phase they already know, or wants to synthesize everything into a final learning document. Trigger on phrases like "I want to learn X by building", "help me understand X", "what phase am I on", "log this insight", "I'm done building", "review my phase", "I already know this one", "wrap up my BLT project".
---

# BLT — Build To Learn
**Version:** 0.1

BLT is a framework for closing the gap between "I've read it" and "I understand it" through deliberate building. Confusion is the entry point. The build is what resolves it.

## Routing

When a `/blt:*` sub-command is invoked, read the corresponding sub-skill SKILL.md and follow its instructions in full. Sub-skill files live alongside this file.

| Command | Sub-skill file | Requires |
|---|---|---|
| `/blt:help` | `blt-help/SKILL.md` | nothing |
| `/blt:status` | `blt-status/SKILL.md` | `.blt/` exists |
| `/blt:start` | `blt-start/SKILL.md` | nothing |
| `/blt:phase [N]` | `blt-phase/SKILL.md` | valid STATE.md, PHASES.md |
| `/blt:insight "<text>"` | `blt-insight/SKILL.md` | valid STATE.md |
| `/blt:review` | `blt-review/SKILL.md` | valid STATE.md, active BUILD.md |
| `/blt:ask` | `blt-ask/SKILL.md` | valid STATE.md |
| `/blt:skip [N]` | `blt-skip/SKILL.md` | valid STATE.md, phase pending/active |
| `/blt:complete` | `blt-complete/SKILL.md` | valid STATE.md, ≥1 phase complete/skipped |
| `/blt:spike` | `blt-spike/SKILL.md` | nothing |
| `/blt:revisit [path]` | `blt-revisit/SKILL.md` | ≥1 completed project |
| `/blt:paper <url\|path>` | `blt-paper/SKILL.md` | nothing |
| `/blt:config` | `blt-config/SKILL.md` | nothing |
| `/blt:library` | `blt-library/SKILL.md` | library enabled in config |

If the user types `/blt` with no sub-command, treat it as `/blt:help`.

## Core Invariants

Read these before executing any sub-skill. They apply to every command without exception.

**STATE.md is always first.** Every command reads `.blt/STATE.md` before doing anything else. If `state: partial`, halt immediately — warn the user and offer to reconstruct STATE.md from phase folder contents before continuing.

**Version check.** If `blt_version` in STATE.md does not match `0.1`, warn before proceeding: "This project was created with BLT v[X] — you are running v0.1. See migration notes in `~/.claude/skills/blt/SKILL.md`." In v0.1, any mismatch indicates a corrupted STATE.md — offer reconstruction.

**Atomic writes.** Before any write to STATE.md: set `state: partial`. After all writes complete: set `state: valid`. Never leave STATE.md in partial state.

**Only the primary agent writes STATE.md.** Subagents never touch it.

**Audit every invocation.** Append to `.blt/BLT.log` on every command: timestamp, command, outcome.

**Preconditions are hard stops.** If a command's precondition is not met, tell the user exactly what is missing and what command to run first. Never proceed silently.

**The learner is the agent.** Never implement the core learning logic for the user. Build everything around it — scaffolds, shells, viz, docs. The user fills in the TODOs. This principle explains most design decisions in this system.

## Canonical Flow

```
[optional] /blt:spike   →   /blt:start [--quick]  →  /blt:phase  →  [build + /blt:insight + /blt:ask]
                                                     →  /blt:review  →  repeat  →  /blt:complete
[later]    /blt:revisit  →  /blt:library
```

## Session Handoff

The `stop.sh` hook writes `.blt/HANDOFF.md` at session end during active build phases. Fill in the `[Claude: ...]` placeholders before the session ends — this is loaded and deleted by the `SessionStart` hook at the next session open. Do not write HANDOFF.md during `/blt:review`, `/blt:complete`, or `/blt:skip`.

## STATE.md Reconstruction

If STATE.md is missing or corrupt, reconstruct by:
1. Reading all phase folders in `.blt/phases/` to infer phase statuses (has BUILD.md? REVIEW.md? INSIGHTS.md?)
2. Reading PROJECT.md for project metadata
3. Rebuilding STATE.md from inferred state
4. Warning the user and setting `state: valid` only after they confirm the reconstruction looks correct

## Version Migration Notes

**v0.1:** No prior versions exist. Any `blt_version` mismatch means a corrupted STATE.md — reconstruct as above.
