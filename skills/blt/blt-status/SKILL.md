---
name: blt-status
description: BLT status — show the current learning project dashboard with phase progress, insight counts, and last updated date. Trigger when the user invokes /blt:status or asks about their current BLT project, what phase they're on, or how far along they are.
---

# /blt:status

**Requires:** `.blt/` directory exists, STATE.md readable  
**Produces:** nothing written to disk

## Steps

1. Read STATE.md. If `state: partial`, halt — follow reconstruction protocol in root SKILL.md.
2. Read each phase folder in `.blt/phases/` to count insights (lines in INSIGHTS.md) and confirm REVIEW.md exists for complete phases.
3. Print the dashboard in this exact format:

```
BLT — [project name]
Language: [language]  |  Viz: [enabled/disabled]  |  v[blt_version]

Phases:
  [status-icon] [id] — [name]   [status]   [← if active]   [est_hours]h

Insights logged: [total across all phases]  |  Reviews done: [count of complete phases]
Last updated: [last_updated from STATE.md]
```

**Status icons:**
- `complete` → `✅`
- `skipped` → `⏭️`
- `active` → `🔨`
- `built` → `🔨` (same icon, different label)
- `pending` → `⬜`

4. Append to `.blt/BLT.log`: `[timestamp]  /blt:status  — dashboard printed`
