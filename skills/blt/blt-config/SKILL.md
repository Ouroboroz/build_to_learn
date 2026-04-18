---
name: blt-config
description: BLT config — interactively view and edit the global BLTI configuration file at ~/.blti/config.yaml. Trigger when the user invokes /blt:config, wants to change their default language, insight tag, or library settings, or asks how to configure BLTI.
---

# /blt:config

**Requires:** nothing  
**Produces:** `~/.blti/config.yaml` (created with defaults if missing)

## Steps

1. Read `~/.blti/config.yaml` if it exists. If it doesn't, load the default config from `~/.claude/skills/blt/config/default-config.yaml`.

2. Present each setting interactively, showing the current value and asking if the user wants to change it. Go through them in this order:

   **Default language** (`default_language`)
   > "Default language for new projects: [current]. Change it? (enter new value or press enter to keep)"

   **Insight tag** (`insight_tag`)
   > "Inline code comment tag scanned for auto-capture: [current]. This is what you'd write as `# BLT: my thought`. Change it?"

   **Library** (`library.enabled`, `library.path`)
   > "Library is currently [enabled/disabled]. The library tracks completed projects in a personal knowledge base at [path].
   >  Change library setting? (y/n)"
   
   If enabling: ask for `library_path`, create the directory and an empty `CONCEPTS.md` if it doesn't exist.
   If disabling: confirm, but do not delete any existing library files.

   **Spike gitignore** (`spike.gitignore`)
   > "Auto-add .blt-spike/ to .gitignore on /blt:spike: [true/false]. Change it? (y/n)"

3. Write the updated config to `~/.blti/config.yaml`. Use proper YAML formatting — preserve comments.

4. Show the final config and confirm: "Config saved at ~/.blti/config.yaml. You can also edit it directly — it's just YAML."

## Direct editing note

Always mention that the user can edit `~/.blti/config.yaml` directly. `/blt:config` is a convenience, not a requirement.
