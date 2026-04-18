---
name: blt-phase
description: BLT phase — activate a learning phase and present its Mental Model, tasks, scaffold map, and forcing questions to the user. Trigger when the user invokes /blt:phase or /blt:phase N, says they're ready to start a phase, asks what they need to build next, or wants to know what the current phase requires.
---

# /blt:phase [N]

**Requires:** valid STATE.md, PHASES.md exists  
**Produces:** STATE.md `active_phase` updated; nothing else written (scaffold already exists from `/blt:start`)

## Steps

1. Read STATE.md. If `state: partial`, halt — follow reconstruction protocol in root SKILL.md.

2. Determine target phase:
   - If N provided: use N
   - If no N: use `active_phase` from STATE.md (or phase 01 if none active yet)

3. **Gap warning:** If target phase skips over phases with `pending` status, warn — do not block:
   > "Phase [X] is still pending — continuing to [N] anyway. You can return with `/blt:phase [X]` anytime."

4. Read `.blt/phases/[NN]-[name]/BUILD.md` for the target phase.

5. Suggest `/clear` before presenting the phase content, especially if this is a phase transition:
   > "Tip: run `/clear` before diving in — it gives you a fresh context window focused on this phase. The SessionStart hook will re-inject your project state automatically."

6. Present to the user in this order:
   - **Mental Model** section in full (plain English before any tasks)
   - Task list — what the user needs to implement
   - Scaffold map — which files were generated and where the TODOs are
   - Forcing questions for this phase (show now so they're top of mind during the build)
   - Viz hook reminders (if viz enabled) — when and how to call `blt_viz_update()`
   - Estimated hours

7. Update STATE.md:
   - Set `state: partial`
   - Set `active_phase` to target phase ID
   - If target phase status is `pending`, set it to `active`
   - Update `last_updated`
   - Set `state: valid`

8. Append to `.blt/BLT.log`: `[timestamp]  /blt:phase [N]  — phase [N] activated`

## Idempotency

If the target phase is already `active`, re-display everything without regenerating. Ask "Regenerate the scaffold?" only if the user explicitly requests it.

## Phase status reference

```
pending → active   (via /blt:phase)
active  → built    (user signals build is done, before /blt:review)
built   → complete (via /blt:review)
pending | active → skipped (via /blt:skip)
```

`built` means code is done but `/blt:review` has not run. The user signals this by telling you they're done building — update STATE.md accordingly and prompt them to run `/blt:review`.
