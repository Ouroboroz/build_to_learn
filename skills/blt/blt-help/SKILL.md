---
name: blt-help
description: BLT help — print all available BLT commands and the canonical learning flow. Trigger when the user invokes /blt:help or /blt with no sub-command, or asks what BLT commands are available.
---

# /blt:help

**Requires:** nothing  
**Produces:** nothing written to disk

Print the following output exactly. Do not add commentary before or after.

---

```
BLT — Build To Learn  (v0.1)

Core workflow:
  /blt:start [--quick]    Start a new learning project (or resume); --quick skips deep research
  /blt:status             Show project dashboard — phases, progress, insights logged
  /blt:phase [N]          Activate phase N (defaults to current active phase)
  /blt:insight "<text>"   Capture a thought mid-build — low friction, append-only
  /blt:ask                Open pairing mode — ask anything about the concept mid-build
  /blt:review             Review the active phase — dynamic questions from your actual code
  /blt:skip [N]           Skip phase N — Claude completes the writeup without you building
  /blt:complete           Synthesize all phases into a final learning document

Additional commands:
  /blt:spike              30-min throwaway experiment to validate scope before starting
  /blt:paper <url|path>   Start a project from a specific research paper (arXiv or PDF)
  /blt:revisit [path]     Spaced repetition — test retention on a completed project
  /blt:config             Edit global BLTI settings (~/.blti/config.yaml)
  /blt:library            Browse your personal concept map (requires library opt-in)

Canonical flow:
  [/blt:spike]  →  /blt:start  →  /blt:phase  →  [build + /blt:insight + /blt:ask]
                →  /blt:review  →  repeat  →  /blt:complete  →  [/blt:revisit later]

The learner is the agent. Claude builds everything around the core concept so you
can focus entirely on implementing the thing that teaches.
```
