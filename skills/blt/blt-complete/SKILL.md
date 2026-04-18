---
name: blt-complete
description: BLT complete — synthesize all completed and skipped phases into a final OUTPUT.md learning document and mark the project complete. Trigger when the user invokes /blt:complete, says they're done with all phases and want to wrap up, or wants to generate a final learning document from their BLT project.
---

# /blt:complete

**Requires:** valid STATE.md, at least one phase is `complete` or `skipped`  
**Produces:** `.blt/OUTPUT.md`, STATE.md project status updated to `complete`

## Pre-flight checks

1. Read STATE.md. If `state: partial`, halt — follow reconstruction protocol in root SKILL.md.

2. Verify at least one phase is `complete` or `skipped`. If not:
   > "No phases have been completed or skipped yet. Finish at least one phase with `/blt:review` or `/blt:skip` before running `/blt:complete`."

3. **Incomplete phases:** If any phases are `pending` or `active`, warn — do not block:
   > "Phases [list] are not complete. Continue anyway and generate OUTPUT.md from what's finished?"

4. **Existing OUTPUT.md:** If OUTPUT.md exists, warn before overwriting.

## Steps

1. Create `.blt/tmp/` directory.

2. Spawn one subagent per completed or skipped phase simultaneously.

   **Per-phase subagent:**
   - Input: phase BUILD.md, INSIGHTS.md (if exists), REVIEW.md, phase status
   - Output: `.blt/tmp/phase-[NN]-summary.md`
   - Rules: read-only access to phase files; writes only to `.blt/tmp/`; never writes OUTPUT.md directly

   **Summary block format each subagent writes:**
   ```markdown
   ## Phase [N] — [Name]

   ### Concept Summary
   [What this phase covered]

   ### What Was Built
   [What the user implemented, or "Skipped" if status is skipped]

   ### Key Insights
   [From INSIGHTS.md and REVIEW.md]

   ### Forcing Question Results
   [Summary of Q&A — note any ⚠️ revisit flags]

   ### Connections To Other Phases
   [Left blank — filled by primary agent during merge]
   ```

3. After all subagents complete, read all `.blt/tmp/phase-NN-summary.md` files.

4. Fill in cross-phase connections — things that only become visible when all phases are seen together. Edit the "Connections To Other Phases" section in each summary.

5. Synthesize into OUTPUT.md (see structure below).

6. Delete `.blt/tmp/` entirely.

7. Update STATE.md:
   - Set `state: partial`
   - Set project `status` to `complete`
   - Update `last_updated`
   - Set `state: valid`

8. **Library append** — if `library.enabled: true` in `~/.blti/config.yaml`, append a concept block to `CONCEPTS.md` at `library.path`:

   ```markdown
   ## [Project Name]
   Built: [YYYY-MM-DD]
   Project path: [absolute path to this project]
   Medium: [medium from STATE.md]
   Connects to: [infer related concepts from OUTPUT.md content + existing CONCEPTS.md entries]
   One-line: [one sentence — what the concept is and what it does]
   OUTPUT: [absolute path to .blt/OUTPUT.md]
   ```

   For "Connects to": read existing CONCEPTS.md entries and cross-reference. Don't invent connections that aren't there — leave blank if unsure.

9. Append to `.blt/BLT.log`: `[timestamp]  /blt:complete  — OUTPUT.md generated, project complete`

10. Tell the user where OUTPUT.md lives. If library was updated, mention that too.

## OUTPUT.md structure

```markdown
# [Project Name] — Learning Document

## The Concept
[Plain English: what it is, why it exists, why it matters. 3–5 sentences.]

## What I Built
[Overview of the full build across all phases — what the final system does or demonstrates]

## Phase Breakdown

### Phase 01 — [Name]
[Concept summary, what was built, key insights, forcing question results]

### Phase 02 — [Name]
...

## Cross-Phase Insights
[Things that only became clear by doing multiple phases — emergent understanding]

## What The Build Revealed
[Specifically: what building it taught that reading alone couldn't have]

## What I'd Build Next
[Natural extensions, follow-on concepts worth exploring, unanswered questions]
```

OUTPUT.md is a standalone learning document — readable with no prior context by someone who has never seen this project.
