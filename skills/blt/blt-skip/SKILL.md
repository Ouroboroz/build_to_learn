---
name: blt-skip
description: BLT skip — skip a phase the user already understands, having Claude complete the writeup without requiring the user to build. Trigger when the user invokes /blt:skip or /blt:skip N, says they already know a phase, or wants to move past a phase without building it.
---

# /blt:skip [N]

**Requires:** valid STATE.md, target phase is `pending` or `active`  
**Produces:** `.blt/phases/[NN]-[name]/BUILD.md` (if not exists), `.blt/phases/[NN]-[name]/REVIEW.md`, STATE.md phase status updated to `skipped`

## Steps

1. Read STATE.md. If `state: partial`, halt — follow reconstruction protocol in root SKILL.md.

2. Determine target phase:
   - If N provided: use N
   - If no N: use `active_phase`

3. Confirm target phase is `pending` or `active`. If not, tell the user:
   > "Phase [N] is [status] — it can't be skipped. Only pending or active phases can be skipped."

4. Acknowledge what would have been built and why it matters:
   > "Skipping phase [N] — [name]. This phase would have taught [core mechanic] by having you implement [core thing]. If you already understand that, this is the right call."

5. Write BUILD.md if it doesn't already exist — include:
   - Mental Model section (full concept explanation)
   - What the build would have taught
   - What the scaffold would have looked like
   - The forcing questions (even though they won't be answered)

6. Write REVIEW.md:
   - Full concept explanation in "Concept in Plain English"
   - "What I Built" → "Skipped — concept understood without building"
   - "Key Insights" → leave blank or note why the phase was skipped
   - "Forcing Questions" → list questions with "Skipped" as answer for each
   - "What I'd Change" → omit

7. Update STATE.md:
   - Set `state: partial`
   - Set target phase status to `skipped`
   - If target phase was `active`, clear `active_phase` (set to `none`)
   - Update `last_updated`
   - Set `state: valid`

8. Append to `.blt/BLT.log`: `[timestamp]  /blt:skip [N]  — phase [N] skipped`

9. Tell the user what phase is next, or prompt `/blt:complete` if all phases are done or skipped.

Note: `built` status does not apply to skipped phases — the lifecycle goes directly `pending/active → skipped`.
