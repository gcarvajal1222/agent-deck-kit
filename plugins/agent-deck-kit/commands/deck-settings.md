---
description: Show or open your Agent Deck settings (workspace.toml and Agent Deck's config.toml)
argument-hint: "[open|show] [workspace|config]"
---

The user's request: `/deck-settings $ARGUMENTS`

They have two settings files. `deck-settings` (on PATH from the agent-deck-kit plugin) finds them:
- **workspace**: `~/.config/agent-deck/workspace.toml`, the kit's settings (areas, repos, boards,
  agents, Azure logins, browser sites, diff editor).
- **config**: `~/.config/agent-deck/config.toml`, Agent Deck's own settings.

Do what they asked, in one step:

- **No arguments:** run `deck-settings` (where the files are and whether they exist), then summarize
  the workspace in a few plain lines from `deck-config`: conductor and work-session agents, each
  area with its repos and board, Azure logins, browser sites, diff editor. Name a few notable
  Agent Deck settings from `deck-settings show config` only if they ask. End with one line:
  "`/deck-settings open` opens them in your editor."
- **`open [workspace|config]`:** run `deck-settings open $1` (both files when none is named). It
  opens an app, so run it outside your sandbox. Reply with the files it opened, nothing more.
- **`show [workspace|config]`:** run `deck-settings show ...` and show the file as-is, in a toml
  code block.

Only read or open these files here. To change a setting, use the agent-deck-setup skill, which
shows the change and asks first.
