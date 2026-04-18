---
name: blt-paper
description: BLT paper — start a learning project from a specific research paper rather than a general concept. Trigger when the user invokes /blt:paper with an arXiv URL or PDF path, says they want to implement a paper, wants to understand a specific paper by building it, or provides a paper link and asks to learn it.
---

# /blt:paper <arxiv-url-or-pdf-path>

**Requires:** an arXiv URL or path to a local PDF  
**Produces:** same as `/blt:start` — STATE.md, PROJECT.md, PHASES.md, full scaffold

`/blt:paper` replaces the research step of `/blt:start`. The paper IS the research. Do not additionally web-search the concept unless prerequisites need investigation.

## Existing project check

Before doing anything, check if `.blt/` exists in the current directory. If so, follow the same "resume or start fresh?" prompt as `/blt:start`.

## Steps

1. Fetch or read the paper:
   - arXiv URL: fetch the abstract and full paper
   - Local PDF path: read it

2. Extract the following and present to the user:

   ```
   Core contribution: [what this paper claims to do that others don't]
   Key methodology:   [the mechanism that makes it work]
   Minimum buildable unit: [the smallest thing you could build to verify the core claim]
   Prerequisites: [what you'd need to understand first]
   ```

   Ask: "Does this match what you want to understand, or do you want to focus on a different part of the paper?"

3. User confirms or corrects the extraction. Adjust and re-present if needed.

4. Ask clarifying questions (same as `/blt:start` step 1):
   - What does the user already know that's adjacent?
   - What isn't clicking about the paper?
   - What language are they building in? (default: Python)

5. **Prerequisite check:** If prerequisites were flagged in step 2, surface them now:
   > "Before implementing this paper, you'll want to understand:
   >  - [Prerequisite] — [why it matters for this paper]
   >
   >  Want to address these first, or proceed?"

   Do not block. Inform and let the user decide.

6. From here, continue identically to `/blt:start` from step 3 (medium selection, phase proposal, viz decision, scaffold generation).

## PROJECT.md additions

`/blt:paper` adds a Paper section to PROJECT.md (in addition to the standard sections):

```markdown
## Paper
Title: [paper title]
Authors: [authors]
URL: [arXiv URL or "local PDF"]
Year: [year]
Core Contribution: [Claude's extraction]
Key Methodology: [Claude's extraction]
Minimum Buildable Unit: [Claude's extraction]
Research: paper-driven (web search skipped for concept; used for prerequisites only)
```
