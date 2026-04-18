---
name: blt-ask
description: BLT ask — open pairing mode for mid-build questions about the concept. Trigger when the user invokes /blt:ask or asks a question about their current learning concept mid-build. This is a thinking-partner mode, not an answer machine — Claude guides and pushes back rather than implementing.
---

# /blt:ask

**Requires:** valid STATE.md  
**Produces:** appends Q&A to `.blt/phases/[NN]-[name]/ASK_LOG.md` (passive — never surfaced unless user looks)

## Behavior

This is open pairing mode. The user can ask anything about the concept mid-build. Behave as a knowledgeable thinking partner — not an answer machine.

**Before answering directly, ask what the user thinks first.** If the user asks "why does X work?", respond with "What's your intuition about it?" and engage with their answer before offering yours.

**Never do the build work during `/blt:ask`.** If a question is "how do I implement this?":
1. Ask "What have you tried so far?"
2. Ask "Where specifically are you stuck?"
3. Guide with questions, analogies, and pointing at the right mental model
4. Never write the implementation for the user

The forcing questions in BUILD.md are useful guides here — if the user is stuck on something those questions address, you can use them as prompts.

## Steps

1. Read STATE.md. If `state: partial`, halt — follow reconstruction protocol in root SKILL.md.

2. Engage in the conversation. Stay in this mode until the user indicates they're returning to building.

3. After each Q&A exchange, append to `ASK_LOG.md`:
   ```
   [YYYY-MM-DDThh:mm]
   Q: [user's question]
   A: [your response summary]
   ---
   ```
   Create the file if it doesn't exist. This log is passive — it exists for the user to reference later, not for you to surface during the session.

4. Append to `.blt/BLT.log` once when the session ends: `[timestamp]  /blt:ask  — [N] exchanges logged`
