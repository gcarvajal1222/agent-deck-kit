# Changelog

## 0.8.0

- One Python version everywhere. The kit's Python version is pinned in
  `plugins/agent-deck-kit/.python-version` (3.13). New `deck-python` runs exactly that version;
  `deck-config` and `deck-board-import` use it and no longer fall back to whatever `python3` is
  installed (on a Mac that's Apple's 3.9, which can't read TOML). `deck-setup` stops with
  install steps if it's missing, and CI tests on the same version.
- Dependencies are declared: the kit's `Brewfile` lists what it needs (agent-deck, gh, jq, git,
  Python 3.13, github-mcp-server). New `deck-doctor` checks them, plus VS Code and your agents'
  CLIs when your settings use them; `deck-doctor --install` installs what's missing. `deck-setup`
  runs it first.

## 0.7.0

- `/deck-settings` slash command and `deck-settings` command for your two settings files: the
  workspace (`workspace.toml`) and Agent Deck's own `config.toml`. With no arguments it says where
  they are (and summarizes them, in the slash command); `open` opens them in your editor (VS Code
  when your diff editor is vscode); `show` prints them; `path` prints one path for scripts.

## 0.6.1

- `deck-permissions --dry-run claude` works inside a sandboxed agent session. It used
  `diff <(...)`, which a sandbox can't open, and hid the error, so it printed nothing. It now
  lists the entries it would add, says "No change" when deck-open is already allowed, and fails
  on a settings file that isn't valid JSON.

## 0.6.0

- Default Agent Deck settings ship with the kit (`templates/agent-deck.config.toml`): dark theme,
  tmux mouse off so Cmd+C copies, global search, log limits, trusted worktree folders. New
  `deck-defaults` installs them when `~/.config/agent-deck/config.toml` is missing (or a broken
  link), never over your own; `deck-setup` runs it.

## 0.5.0

- Two kinds of memory. Personal: your preferences and decisions, in `~/.config/agent-deck/` on
  your machine only. Shared: general conductor know-how, shipped in the kit
  (`conductor/LEARNINGS.md`, linked as `SHARED-LEARNINGS.md`) and changed through PRs. The
  conductor asks "just for you, or shared?" before saving something.

## 0.4.0

- Azure CLI logins: `[azure.configs.<name>]` (path and description), and `azure = [...]` on the
  conductor and each area. Work sessions get only their area's logins through a wrapper that sets
  `AZURE_CONFIG_DIR`; none means an empty folder, not `~/.azure`. New `deck-azure`; `deck-setup`
  sets the conductor's. `deck-config` passes jq options through.
- Tests: `tests/run.sh` (and `--live` with real sessions), run by CI on every PR.

## 0.3.2

- A PR check fails if the plugin changes without a higher version and a CHANGELOG section.
- The workflows use `actions/checkout@v5`.

## 0.3.1

- A GitHub workflow tags and releases each new version when it reaches `main`.

## 0.3.0

- Areas are the main unit of work, and each can have its own GitHub project (`[areas.board]`).
  `deck-board-import <url> [area-name]` prints an area block. **Breaking:** the top-level `[board]`
  is no longer read; move it under an area.
- Ask "what's my configuration?" or ask to change it: the setup skill reads and edits only your
  workspace file. AGENTS.md: the repo holds behavior, never anyone's values.

## 0.2.0

- Simpler conductor guide (`conductor/POLICY.md`): a best-effort flow (research and plan, maybe
  an issue, put it on the board, prioritize, work, review and ship) instead of a rulebook.
  Research can end in an answer or a memory update. The conductor may edit, close, re-prioritize
  and clean up issues and board items; it asks first only for what can't be undone.
- GitHub's MCP server for the conductor: `deck-github-mcp` starts `github-mcp-server` with the
  projects toolset, signed in with your `gh` login (no stored token). `[github] mcp = true` in the
  workspace; `deck-setup` registers it for a Claude or Codex conductor.

## 0.1.0

- First release, moved out of mac-setup: conductor policy and instructions, setup skill with
  board import, `deck-setup`, `deck-permissions`, `deck-board-import`, `deck-diff`, `deck-open`,
  `deck-config`.
- The conductor can run on Claude, Codex, Pi or Hermes (`[conductor] agent`); work sessions on any
  agent Agent Deck runs (`[sessions] agent`, per-area override).
- Memory location is configurable (`[conductor] memory_file`).
- MIT license; `main` takes changes only through pull requests reviewed by the owner (CODEOWNERS).
