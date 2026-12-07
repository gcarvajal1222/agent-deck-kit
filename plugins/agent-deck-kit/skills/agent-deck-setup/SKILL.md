---
name: agent-deck-setup
description: Set up or change the Agent Deck conductor by chat - the areas of work (Agent Deck groups), their repos and their GitHub Projects boards, which agent runs the conductor and work sessions (Claude, Codex, Pi, Hermes, OpenCode...), browser sites, the diff editor, and the conductor itself. Use when the user asks what their Agent Deck configuration or settings are, or to set up, configure or change Agent Deck, the conductor or orchestrator, their board, teams/areas or repos for agent work, which agent to use, or the diff editor.
---

# Agent Deck setup by chat (agent-deck-kit)

You help the user fill in their private workspace file and set up the conductor. The kit's
commands are on PATH as `deck-*` once installed (`deck-setup` links them); before that, use them
from the kit's `bin/` folder (this skill's `../../bin/`, or `~/repos/agent-deck-kit/plugins/agent-deck-kit/bin/`).

- Workspace (private, never in a repo): `~/.config/agent-deck/workspace.toml`
- Template: the kit's `templates/workspace.example.toml` (keep the same keys)
- Setup: `deck-setup` (safe to re-run). Browser access: `deck-permissions <agent>` (the user runs it).
- If you run in a sandbox (Claude Code, Codex): `gh` and `agent-deck` need to run outside it.

Ask one thing at a time, in plain words, and offer what you found as the default. Never put the
user's values into the kit repo: it's public.

## Show or change their configuration

Their configuration is the workspace file; the kit is only behavior. Neither request needs the
full walkthrough below.

- **"What's my configuration?"** Run `deck-config` and summarize in plain words: conductor and
  work-session agents, each area with its repos and board, browser sites and diff editor.
- **"Open my settings"** (or "where are my settings?"): `deck-settings open` opens the workspace
  and Agent Deck's `config.toml` in their editor (run it outside your sandbox); `deck-settings`
  alone prints where they are. In Claude Code, `/deck-settings` does the same.
- **"Change ..."** (add or remove an area, repo, board or site; switch agent): edit only the
  workspace file. Show the change and wait for their OK, back it up to
  `workspace.toml.backup-<date>`, write it, check it with `deck-config . >/dev/null`, and run
  `deck-setup` if areas, agents or the GitHub MCP setting changed.
- If what they want needs new behavior (a new setting or a different flow), say so: that is a
  change to the kit, made through a PR, with no values of theirs in it.

## 1. Check the basics

Run `deck-doctor` first: it checks every dependency and prints how to install what's missing (`deck-doctor --install` does it). Then run and report only what's missing:
- `agent-deck --version` (install: `brew install asheshgoplani/tap/agent-deck`), `gh auth status`
  (needs the `project` scope; if missing, give the user `gh auth refresh -s project,read:org`),
  `deck-python --path` (the kit needs exactly the Python version in its `.python-version`; if missing it prints how to install it), and `code --version` if they want VS Code diffs.
- `agent-deck harness list` shows which agents are installed.
- If `~/.config/agent-deck/workspace.toml` exists, show a short summary (`deck-config`) and ask
  what to change. Then only walk through the parts they want to change.

## 2. Areas (the main unit of work)

An area is a product, team or kind of work. Ask which areas they have; one is fine, and more can
be added any time. For each: name, Agent Deck group (default the name; `parent/child` for
subgroups), one line on the work, its repos as `owner/name` with the local clone (offer
`gh repo clone owner/name ~/repos/<name>` if missing, only on their yes), and optionally an
`agent` for its work sessions.

## 3. Each area's board (optional)

- Ask for the area's GitHub Projects board URL; "none" is a fine answer. Offer the ones they have:
  `gh project list --owner <login> --format json` (and for each org they name).
- Import it: `deck-board-import <url> <area-name>`. It reads the status field and columns, other
  fields, views, labels and epics in use, and the repos its items come from (with local clones
  under `~/repos`), and prints that area's block. Merge it with the repos they gave you. If it
  can't read the board, give the user `gh auth refresh -s read:project,read:org`.
- Summarize what you found in plain words (columns, epics, labels, views, repos) and confirm the
  three columns: new issues, in progress, done. Ask, optionally, for labels every planned issue
  should get and anything else worth noting. "Later" is a fine answer.
- If the workspace still has a top-level `[board]` (older kit), move it to `[areas.board]` under
  the area they choose.

## 4. Agents, browser, review

- **Conductor agent** (`[conductor] agent`): `claude`, `codex`, `pi` or `hermes` (Agent Deck's
  conductor supports only these). OpenCode, Gemini and others can run work sessions but not the
  conductor; GitHub Copilot CLI isn't an Agent Deck agent. Check it's installed
  (`agent-deck harness list`); give the install command if not, and install only on their yes.
- **Work-session agent** (`[sessions] agent`, per-area override): any agent Agent Deck runs.
- **Memory** (`[conductor] memory_file`): the user's personal memory, default
  `~/.config/agent-deck/LEARNINGS.md`. Keep it on their machine, never in a repo. Shared,
  general learnings ship with the kit (`conductor/LEARNINGS.md`) and change through kit PRs.
- **Browser** (`[browser]`): which sites sessions may open with `deck-open` (template defaults:
  `github.com`, `portal.azure.com`) and which browser app (default "Google Chrome").
- **Azure CLI logins** (`[azure.configs.<name>]`, optional): for each config folder they use
  (`AZURE_CONFIG_DIR`), a name, its `path` and a `description` of what it can do. Then which
  ones the conductor gets (`[conductor] azure`) and each area's work sessions (`azure` in the
  area); the first listed is the default, and none means no login. Explain that this picks a
  login and doesn't enforce it: what each can do is set by its roles in Azure.
- **Diff editor** (`[review] diff_editor`): `vscode` or `git`.
- **GitHub MCP** (`[github] mcp`, default true): gives the conductor GitHub's MCP server for
  projects, issues and PRs, signed in with their `gh` login. Needs `brew install github-mcp-server`
  (install only on their yes).
- **Conductor name**: default `orchestrator` (its session is `conductor-<name>`).

## 5. Write, set up, test

1. Start from the template, with the imported area blocks. Show the whole TOML you're about to write and wait for their OK.
   If a file exists, back it up to `workspace.toml.backup-<date>` first.
2. Write `~/.config/agent-deck/workspace.toml` and check it: `deck-config . >/dev/null`.
3. Run `deck-setup` where the user can see it (a visible terminal tab). It links the `deck-*`
   commands, installs the kit's default Agent Deck settings if they have none (`deck-defaults`;
   their own `config.toml` is never overwritten), creates the groups, sets up the conductor on the chosen agent with the kit's
   POLICY.md and instructions, and links its memory. It also installs Agent Deck's own launch
   agent (`com.agentdeck.transition-notifier`).
4. For browser access, ask the user to run `deck-permissions <agent>` themselves, for the
   conductor's agent and each work-session agent (it changes that agent's security settings, so
   it's theirs to run; `--dry-run` shows the change).
5. Start or restart the conductor (`agent-deck session start conductor-<name>`, or `session
   restart` after switching agents), then test it:
   `agent-deck session send conductor-<name> "who needs me?" --wait -q --timeout 300s`.
6. Tell the user, briefly: open `agent-deck`, select `conductor-<name>`, press Enter, and say
   "plan: ...", "create it", "start <repo> #<n>", "who needs me?"; review a session's code with
   `deck-diff "<session title>"`. From now on they can also change the setup from the conductor
   itself ("add an area for X", "allow this site", "switch to codex", "change your rules"): it
   edits the private workspace or opens a PR on the kit, and merges only on their yes.
