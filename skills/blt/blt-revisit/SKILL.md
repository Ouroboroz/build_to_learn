---
name: blt-revisit
description: BLT revisit — spaced repetition for completed projects. Tests whether the user still understands a concept they built and suggests a rebuild if retention has faded. Trigger when the user invokes /blt:revisit, asks if they still remember something they learned, wants to test their retention on a past project, or wants to know if they need to rebuild a concept.
---

# /blt:revisit [project-path]

**Requires:** At least one project with `status: complete` in STATE.md  
**Produces:** nothing written unless user requests a rebuild

## Steps

1. **Identify the project:**
   - If `project-path` provided: read `<project-path>/.blt/STATE.md` and `OUTPUT.md`
   - If no path and library is enabled (`~/.blti/config.yaml`): read `CONCEPTS.md` and list completed projects for the user to choose from
   - If no path and library is disabled: ask the user to provide a path to a completed project

2. Read the project's `OUTPUT.md` and all `REVIEW.md` files across phases. Do not ask questions about things that are already well-documented as revisit flags (`⚠️ revisit`) — weight toward those.

3. Note how long ago the project was completed (from STATE.md `last_updated`).

4. Run a verbal retention check — ask 3–5 questions drawn from the original forcing questions. Not the same questions verbatim; probe the same concepts differently. One question at a time, wait for the answer before proceeding.

   Good retention question pattern:
   - Original: "Why does greedy search work in HNSW?"
   - Revisit: "If you had to explain HNSW search to someone who's never heard of it, what's the one-sentence intuition?"

5. Evaluate answers and give one of three verdicts:

   **Retained** — "You've got this. Understanding is solid. Suggested next revisit: [date 3 months out]."

   **Partial** — "Phase [N] feels shaky — specifically [concept]. Consider rebuilding just that phase with `/blt:phase [N]` in your original project. Everything else looks good."

   **Faded** — "A lot has faded. Recommend a full rebuild — the good news is it'll go faster the second time. Run `/blt:start` in a new directory; I'll use your original OUTPUT.md as additional research context."

6. Note how long since the project was completed and suggest next revisit informally:
   - Under 1 week since completion → check again in 1 week
   - 1 week to 1 month → check again in 1 month
   - 1–3 months → check again in 3 months
   - Over 3 months → you're in the long-term retention zone; check annually

7. If rebuild recommended and user agrees: offer to start `/blt:start` in a new directory, passing the original `OUTPUT.md` as additional research context to the research step.
