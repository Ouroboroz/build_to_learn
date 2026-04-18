---
name: blt-library
description: BLT library — display the personal concept library showing all completed BLT projects, their connections, and clusters. Only available when library is enabled in ~/.blti/config.yaml. Trigger when the user invokes /blt:library, asks to see their concept map, wants to browse completed projects, or asks what concepts they've built.
---

# /blt:library

**Requires:** `library.enabled: true` in `~/.blti/config.yaml`, `CONCEPTS.md` exists at `library.path`  
**Produces:** nothing written

## Pre-flight

1. Read `~/.blti/config.yaml`. If `library.enabled` is false:
   > "The BLTI library is not enabled. Run `/blt:config` to enable it."
   Exit.

2. Read `CONCEPTS.md` at `library.path`. If it doesn't exist or is empty:
   > "Library is enabled but empty. Complete a project with `/blt:complete` to add your first concept."
   Exit.

## Steps

1. Parse `CONCEPTS.md` — each concept block separated by `##` headings.

2. Print a summary dashboard:

```
BLTI Library — [N] concepts built

Recent:
  [concept]    [date]    [medium]
  [concept]    [date]    [medium]
  [concept]    [date]    [medium]

Clusters:
  [cluster name]:  [concept] → [concept] → [concept]
  [cluster name]:  [concept] → [concept]

Run /blt:revisit to test retention on any concept.
```

3. **Cluster detection:** Group concepts by their `Connects to:` field. If concept A connects to B and B connects to C, they form a cluster. Name the cluster by the most prominent shared domain. Keep it informal — don't over-engineer the graph.

4. After printing, offer:
   > "Want to revisit any of these? Tell me which one."

   If the user names a concept, look up its `PROJECT path` in `CONCEPTS.md` and trigger `/blt:revisit` with that path.

## CONCEPTS.md format (written by /blt:complete)

Claude appends one block per project during `/blt:complete` when library is enabled:

```markdown
## [Concept Name]
Built: [YYYY-MM-DD]
Project path: [absolute path to project]
Medium: [medium type]
Connects to: [comma-separated related concepts]
One-line: [one sentence: what it is and what it does]
OUTPUT: [path to .blt/OUTPUT.md]
```
