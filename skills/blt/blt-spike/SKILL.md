---
name: blt-spike
description: BLT spike — run a focused 30-minute throwaway experiment to validate that a concept is actually buildable before committing to a full project. Trigger when the user invokes /blt:spike, says they want to try something quick before starting a project, wants to validate an idea, or isn't sure if a concept is the right scope for a full BLT project.
---

# /blt:spike

**Requires:** nothing  
**Produces:** `.blt-spike/SPIKE.md`, `.blt-spike/src/` (throwaway — no scaffold standards)

A spike is a focused experiment with a clear pass/fail condition. It prevents the frustrating experience of getting 3 phases in and discovering the scope was wrong. 30 minutes, one question, one answer.

## Pre-flight

Check if `.blt-spike/` already exists. If it does, ask: "A spike already exists here — overwrite it or review the existing one first?"

Check `~/.blti/config.yaml` for `spike.gitignore` (default: true). If true, add `.blt-spike/` to `.gitignore` (create the file if it doesn't exist).

## Steps

1. Ask one focused question: "What do you want to validate?" — not a broad concept, a specific uncertainty. If the user's answer is broad, help narrow it:
   > "That's a full project scope. What's the one thing about it you're most uncertain about? Let's test just that."

2. Propose one small experiment with a concrete pass/fail condition:
   > "Run a 3-layer HNSW insert on 100 random vectors and verify greedy search retrieves the exact nearest neighbor at least 90% of the time. Pass: ≥90% recall. Fail: below that or implementation won't run."

3. Ask the user to confirm the experiment, or suggest a different one.

4. Scaffold a minimal throwaway environment — no class structure, no viz, no phases, no teaching annotations. Just enough scaffolding to run the experiment. `src/` under `.blt-spike/`.

5. Wait for the user to run the experiment. They'll tell you the result.

6. Ask: "Did it work? What did you learn?"

7. Write `.blt-spike/SPIKE.md`:

```markdown
# Spike — [experiment name]
Date: [YYYY-MM-DD]

## What Was Tested
[one sentence]

## Pass/Fail Condition
[stated condition]

## Result
[pass / fail / partial]

## What It Revealed
[what the user said they learned]

## Recommendation
[proceed to /blt:start / revise scope / not worth a full project]
```

8. Tell the user: if recommendation is "proceed", run `/blt:start` in this directory. The start command will read `SPIKE.md` and use it to skip re-investigating what the spike already covered.

## `.blt-spike/` structure

```
.blt-spike/
├── SPIKE.md
└── src/     ← throwaway experiment code, no standards
```
