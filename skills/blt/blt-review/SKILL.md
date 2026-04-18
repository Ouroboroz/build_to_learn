---
name: blt-review
description: BLT review — conduct a structured review of the active phase by working through forcing questions, formalizing raw insights, and writing a REVIEW.md. Trigger when the user invokes /blt:review, says they're done building a phase, or wants to formalize what they learned. Also trigger if the user says "I finished phase N" or "let's review what I built".
---

# /blt:review

**Requires:** valid STATE.md, active phase BUILD.md exists  
**Produces:** `.blt/phases/[NN]-[name]/REVIEW.md`, STATE.md phase status updated to `complete`

## Pre-flight checks

1. Read STATE.md. If `state: partial`, halt — follow reconstruction protocol in root SKILL.md.

2. Confirm active phase exists and has a BUILD.md.

3. **Existing REVIEW.md:** If REVIEW.md already exists for this phase, warn before overwriting:
   > "A review already exists for phase [N] — overwrite it?"

4. **Empty INSIGHTS.md:** If INSIGHTS.md is empty or missing, warn gently:
   > "No insights logged for this phase. Want to do a quick verbal capture before we review? (You can also say no and go straight to forcing questions.)"

## Steps

1. Read BUILD.md and INSIGHTS.md for the active phase.

2. **Read the user's implementation** — scan files in `src/` (or `notebooks/`) for the active phase's scaffold. Look at what the user actually built: what choices they made, what parameters they hardcoded, what data structures they used, what they named things.

3. **Generate dynamic forcing questions** — based on the actual code, generate 3–5 questions that can only be answered by having built it. Questions generated from real code are harder and more honest than generic concept questions.

   Good dynamic question patterns:
   - "You used [X] here — why not [Y]? What does that choice cost you?"
   - "Your [parameter] is hardcoded to [value]. What happens if you change it to [N]?"
   - "You chose to [approach]. What breaks if the input is [edge case]?"
   - "Walk me through why [specific line/method] works the way it does."

   Do not use the probe areas from BUILD.md verbatim — treat them as guidance for what concepts to probe, then write questions specific to what the user actually wrote.

   Write the generated questions into REVIEW.md as you go (they become the record of what was asked).

4. Go through each question one by one. Ask the user to answer in their own words. Do not show all questions at once — present them sequentially.

5. Evaluate each answer:
   - If the answer proves understanding: accept it and move on
   - If the answer is shallow (restates the question, too vague, misses the key mechanic): push back once:
     > "Can you explain why that's the case?"
   - After one pushback, accept whatever the user gives and flag it `⚠️ revisit` in REVIEW.md
   - Never block completion on shallow answers

4. After all forcing questions, write REVIEW.md.

5. Update STATE.md:
   - Set `state: partial`
   - Set active phase status to `complete`
   - Update `last_updated`
   - Set `state: valid`

6. Append to `.blt/BLT.log`: `[timestamp]  /blt:review  — phase [N] complete`

7. Tell the user what phase is next (if any), or prompt `/blt:complete` if all phases are done.

## REVIEW.md structure

```markdown
# Phase [N] — [Name] Review

## Concept in Plain English
[3-sentence plain English explanation of what this phase taught — write it as you'd explain it to a colleague]

## What I Built
[Description of the implementation — what files, what methods, what the code does]

## Key Insights
[Formalized from INSIGHTS.md — cleaned up but preserve the user's voice]

## Forcing Questions
Q: [question]
A: [user's answer]
[⚠️ revisit — only if flagged as shallow]

Q: [question]
A: [user's answer]

## What I'd Change
[Retrospective — what would be clearer, what was harder than expected, what to revisit]
```
