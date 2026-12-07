# agent-deck-kit

Plan work as GitHub issues and get one [Agent Deck](https://github.com/asheshgoplani/agent-deck)
session per issue, run by a **conductor** that can be Claude, Codex, Pi or Hermes.

You talk to the conductor. Its ideal flow is: research and plan with you, turn the plan into
issues on that area's GitHub Projects board (one per repo), prioritize them, start a work session per
issue in that team's group on its own branch, and ship it once you've reviewed the code in the
VS Code diff editor. Not everything goes all the way: research can end in an answer or an update
to memory. It keeps the board and sessions in sync, tells you which sessions need you, and asks
before anything that can't be undone, such as deleting an issue or merging.

## What's in it

All of it is in [`plugins/agent-deck-kit/`](plugins/agent-deck-kit/):

| Path | What it does |
|------|--------------|
| `skills/agent-deck-setup/SKILL.md` | Sets everything up by chat: asks for your areas of work, their repos and boards, agents, browser sites and diff editor, writes your private workspace file and runs `deck-setup`. |
| `bin/deck-setup` | Sets up from your workspace file: links the `deck-*` commands, creates Agent Deck groups, sets up the conductor on your chosen agent, links its memory. Safe to re-run. |
| `bin/deck-permissions` | Lets an agent (`claude`, `codex`) run `deck-open` outside its sandbox. You run it; it touches that agent's security settings. |
| `bin/deck-board-import` | Reads a GitHub Projects board and prints an area block for it (columns, fields, views, labels, epics, repos and local clones). |
| `bin/deck-diff` | Opens a session's changes in the VS Code diff editor (or `git diff`). |
| `bin/deck-open` | Opens https pages in your browser, only for the sites you allow. |
| `bin/deck-config` | Prints your workspace as JSON. |
| `Brewfile` | Everything the kit needs from Homebrew (agent-deck, gh, jq, git, the pinned Python, github-mcp-server). |
| `bin/deck-doctor` | Checks that all of it is installed, plus what your settings turn on (VS Code, your agents); `--install` installs what's missing. `deck-setup` runs it first. |
| `bin/deck-python` | Runs the one Python version the kit is tested with (pinned in `.python-version`), so it behaves the same on every machine. |
| `bin/deck-settings` | Where your two settings files are (`workspace.toml` and Agent Deck's `config.toml`); `open` opens them in your editor, `show` prints them. |
| `commands/deck-settings.md` | The `/deck-settings` slash command in Claude Code: a summary of your settings, or `/deck-settings open` to edit them. |
| `bin/deck-defaults` | Installs the kit's default Agent Deck settings (`~/.config/agent-deck/config.toml`) if you have none; never overwrites yours. `--diff` compares. |
| `bin/deck-azure` | Which Azure CLI logins (`AZURE_CONFIG_DIR` folders) the conductor and each area's sessions get. |
| `bin/deck-github-mcp` | Starts GitHub's MCP server (projects, issues, PRs) signed in with your `gh` login; `deck-setup` gives it to the conductor. |
| `conductor/POLICY.md` | How the conductor works: a best-effort flow (research, plan, issue, board, prioritize, work, ship), reporting, improving itself through PRs, and a few rules. Same for every agent. |
| `conductor/INSTRUCTIONS.md` | The conductor's startup instructions; Agent Deck installs it as the file your agent reads (CLAUDE.md, AGENTS.md). |
| `templates/agent-deck.config.toml` | Default Agent Deck settings (theme, tmux mouse off so Cmd+C copies, trusted worktree folders, ...). |
| `templates/workspace.example.toml` | Template for your private `~/.config/agent-deck/workspace.toml`. |
| `conductor/LEARNINGS.md` | Shared learnings: general know-how about the conductor's work, read by every conductor. Changes go through a PR. |
| `templates/LEARNINGS.md` | Starting point for your personal memory (`~/.config/agent-deck/LEARNINGS.md`). |

Your own values (board, repos, teams) live only in `~/.config/agent-deck/workspace.toml`, and the
conductor's personal memory at `[conductor] memory_file` (default
`~/.config/agent-deck/LEARNINGS.md`). Nothing personal goes in this repo; only general, shared
learnings do (`conductor/LEARNINGS.md`).

## Areas

Work is split into **areas**, such as a product or a team. Each has its repos and, optionally, its
own GitHub Projects board. Add as many as you like; the conductor reports across all of them. If you use the Azure CLI with
several logins, `[azure.configs]` describes each one, and the conductor and each area list which
they get, so work sessions can have less access than the conductor.

## Which agents

| Agent | Conductor | Work sessions | Browser access (`deck-open`) | GitHub MCP for the conductor |
|-------|-----------|---------------|------------------------------|------------------------------|
| Claude Code | yes | yes | `deck-permissions claude` | `deck-setup` adds it (conductor folder only) |
| Codex | yes | yes | `deck-permissions codex` (Codex rules are experimental) | `deck-setup` adds it (all Codex sessions) |
| Pi | yes | yes | works as is (no sandbox) | no MCP; uses `gh` |
| Hermes | yes | yes | works as is | add `deck-github-mcp` by hand |
| OpenCode, Gemini, others Agent Deck runs | no | yes | depends on the agent | — |
| GitHub Copilot CLI | no | only as a plain command Agent Deck doesn't track | — | — |

Switch the conductor with `[conductor] agent = "codex"` in your workspace, then `deck-setup` and
`agent-deck session restart conductor-<name>`.

## Install

You need Agent Deck (`brew install asheshgoplani/tap/agent-deck`), tmux, `gh` (with the
`project` scope), `jq` and Python 3.11+.

**As a Claude Code plugin** (versions come from this repo's tags):

```bash
claude plugin marketplace add gcarvajal1222/agent-deck-kit
claude plugin install agent-deck-kit@agent-deck-kit
```

Pin a version with `claude plugin marketplace add gcarvajal1222/agent-deck-kit#v0.1.0`; update with
`claude plugin update agent-deck-kit@agent-deck-kit`. Then ask Claude to "set up agent deck".

**From a git checkout** (any agent):

```bash
git clone https://github.com/gcarvajal1222/agent-deck-kit ~/repos/agent-deck-kit
~/repos/agent-deck-kit/install.sh
```

`install.sh` puts the `deck-*` commands on PATH. Then ask your agent to read and follow
`plugins/agent-deck-kit/skills/agent-deck-setup/SKILL.md`, or copy the template to
`~/.config/agent-deck/workspace.toml`, fill it in, and run `deck-setup`.

After an update, run `deck-setup` again and restart the conductor.

## Use it

Open `agent-deck`, select `conductor-<name>`, press Enter, and say:

- "plan: …" to draft issues, "create it" to put them on the board
- "start <repo> #<n>" (or "go on all of them") to start a session per issue
- "who needs me?" for status
- `/deck-settings` (Claude Code) or `deck-settings open` in a terminal to see or edit your
  settings: the workspace and Agent Deck's own `config.toml`
- `deck-diff "<session title>"` in a terminal to review a session's code, then "ship <session>"
  to have it push and open a PR
- "add an area for …", "allow this site", "switch to codex", "change your rules to …" to change
  the setup itself (it edits your private workspace, or opens a PR here, and waits for your yes)

## Dependencies

What the kit needs is in [`plugins/agent-deck-kit/Brewfile`](plugins/agent-deck-kit/Brewfile).
`deck-doctor` checks it (and VS Code or your agents' CLIs when your settings use them);
`deck-doctor --install` installs what's missing. `deck-setup` won't run until it's all there.

## Python

The kit uses Python (standard library only) to read TOML. It needs exactly the version in
[`plugins/agent-deck-kit/.python-version`](plugins/agent-deck-kit/.python-version), currently
3.13, and never falls back to another one, so every machine and CI behave the same. Install it
with `brew install python@3.13` (or `uv python install 3.13`); `deck-setup` checks for it.

## Tests

`tests/run.sh` checks the kit's behavior with a made-up workspace (your real one is never read):
which Azure logins the conductor and each area get, that a session with none never falls back to
`~/.azure`, workspace mistakes, the version check and script syntax. `tests/run.sh --live` also
starts two short-lived Agent Deck sessions to check that a session gets exactly the login its
wrapper sets. GitHub runs `tests/run.sh` on every pull request.

These check what the kit hands each session; they can't check what a login may do in Azure. That
is set by its roles.

## Versions

`plugins/agent-deck-kit/.claude-plugin/plugin.json` holds the version. When a new version reaches `main`, a GitHub workflow tags it
`v<version>` and publishes a release with its [CHANGELOG.md](CHANGELOG.md) section.

## License

MIT, see [LICENSE](LICENSE). Changes to `main` go through pull requests; see [AGENTS.md](AGENTS.md).
