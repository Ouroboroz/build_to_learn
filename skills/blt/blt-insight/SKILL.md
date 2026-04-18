---
name: blt-insight
description: BLT insight — capture a quick thought or realization mid-build and append it to the phase insight log. Trigger when the user invokes /blt:insight or says they want to log a thought, capture something that clicked, or record a realization during their build. This is intentionally low-friction — do not interrupt the user's flow.
---

# /blt:insight "<thought>"

**Requires:** valid STATE.md  
**Produces:** appends one entry to INSIGHTS.md (or PROJECT_INSIGHTS.md if no active phase)

## Steps

1. Read STATE.md. If `state: partial`, halt — follow reconstruction protocol in root SKILL.md.

2. Determine destination:
   - If `active_phase` is set: append to `.blt/phases/[NN]-[name]/INSIGHTS.md`
   - If no active phase: append to `.blt/PROJECT_INSIGHTS.md`
   - Create the file if it doesn't exist.

3. Append this entry (never overwrite):
   ```
   [YYYY-MM-DDThh:mm] [the user's insight text verbatim]
   ```

4. Update `last_updated` in STATE.md (atomic write).

5. Respond with a single brief acknowledgment — do not expand on the insight, do not ask follow-up questions, do not break the user's flow:
   > "Captured. [N] insights logged for phase [NN]."
   (or "Captured. [N] project insights logged." if no active phase)

6. Append to `.blt/BLT.log`: `[timestamp]  /blt:insight  — insight appended to [destination]`
