---
name: agent-deck-setup
description: Set up or change the Agent Deck conductor by chat - import the GitHub Projects board from its link, the areas/teams (Agent Deck groups) and their repos, which agent runs the conductor and work sessions (Claude, Codex, Pi, Hermes, OpenCode...), browser sites, the diff editor, and the conductor itself. Use when the user asks to set up, configure or change Agent Deck, the conductor or orchestrator, their board, teams/areas or repos for agent work, which agent to use, or the diff editor.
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

## 1. Check the basics

Run and report only what's missing:
- `agent-deck --version` (install: `brew install asheshgoplani/tap/agent-deck`), `gh auth status`
  (needs the `project` scope; if missing, give the user `gh auth refresh -s project,read:org`),
  `python3.13 --version` (or any Python 3.11+), and `code --version` if they want VS Code diffs.
- `agent-deck harness list` shows which agents are installed.
- If `~/.config/agent-deck/workspace.toml` exists, show a short summary (`deck-config`) and ask
  what to change. Then only walk through the parts they want to change.

## 2. Board (import it from its link)

- Ask for the GitHub Projects board URL. Offer the ones they have:
  `gh project list --owner <login> --format json` (and for each org they name).
- Import it: `deck-board-import <url>`. It reads the status field and columns, other fields,
  views, labels and epics in use, and the repos its items come from (with local clones under
  `~/repos`), and prints a draft workspace. If it can't read the board, give the user
  `gh auth refresh -s read:project,read:org`.
- Summarize what you found in plain words (columns, epics, labels, views, repos) and confirm the
  three columns: new issues, in progress, done. Ask, optionally, for labels every planned issue
  should get and anything else worth noting. "Later" is a fine answer.

## 3. Areas (teams or kinds of work)

The import puts every repo from the board in one area called `main`. Ask how to split them.
For each area: name, Agent Deck group (`parent/child` for subgroups), one line on the work, its
repos as `owner/name` with the local clone (offer `gh repo clone owner/name ~/repos/<name>` if
missing, only on their yes), and optionally an `agent` for its work sessions.

## 4. Agents, browser, review

- **Conductor agent** (`[conductor] agent`): `claude`, `codex`, `pi` or `hermes` (Agent Deck's
  conductor supports only these). OpenCode, Gemini and others can run work sessions but not the
  conductor; GitHub Copilot CLI isn't an Agent Deck agent. Check it's installed
  (`agent-deck harness list`); give the install command if not, and install only on their yes.
- **Work-session agent** (`[sessions] agent`, per-area override): any agent Agent Deck runs.
- **Memory** (`[conductor] memory_file`): default `~/.config/agent-deck/LEARNINGS.md`. To share it
  across machines, point it at a file in a synced or private git repo.
- **Browser** (`[browser]`): which sites sessions may open with `deck-open` (template defaults:
  `github.com`, `portal.azure.com`) and which browser app (default "Google Chrome").
- **Diff editor** (`[review] diff_editor`): `vscode` or `git`.
- **GitHub MCP** (`[github] mcp`, default true): gives the conductor GitHub's MCP server for
  projects, issues and PRs, signed in with their `gh` login. Needs `brew install github-mcp-server`
  (install only on their yes).
- **Conductor name**: default `orchestrator` (its session is `conductor-<name>`).

## 5. Write, set up, test

1. Start from the import draft. Show the whole TOML you're about to write and wait for their OK.
   If a file exists, back it up to `workspace.toml.backup-<date>` first.
2. Write `~/.config/agent-deck/workspace.toml` and check it: `deck-config . >/dev/null`.
3. Run `deck-setup` where the user can see it (a visible terminal tab). It links the `deck-*`
   commands, creates the groups, sets up the conductor on the chosen agent with the kit's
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
