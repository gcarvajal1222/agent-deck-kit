# AGENTS.md

Guidance for AI agents (Claude Code, Codex, Pi, and others) working in this repo, including the
Agent Deck conductor when it improves itself.

- This repo is the **agent-deck-kit**: a Claude Code plugin marketplace (`.claude-plugin/marketplace.json`)
  with one plugin, `plugins/agent-deck-kit/`. Everything the kit ships is in that folder; see README.md.
- It's **public and shared**: no secrets, tokens, board links, repo or team names, or anyone's
  memory. Real values live in the user's private `~/.config/agent-deck/workspace.toml`.
- **Behavior here, values in user settings.** The repo is a template: it says how things work. Which
  areas, repos, boards, agents or sites someone uses goes in their workspace file, never in code,
  docs, templates or defaults. Write `<placeholders>` or clearly made-up examples (`<owner>/<repo>`),
  and read real values with `deck-config`. A request to change "my" configuration is an edit to the
  workspace file, not to this repo. The repo's own owner and install links are the exception.
- **Shared learnings** (`plugins/agent-deck-kit/conductor/LEARNINGS.md`) are general know-how
  about the conductor's work. A user's own preferences and decisions belong in their personal
  memory (`~/.config/agent-deck/LEARNINGS.md`), never here.
- Keep it **agent-neutral**: rules in `conductor/POLICY.md` must work for Claude, Codex, Pi and
  Hermes. Put agent-specific bits (permissions, sandbox) in `bin/deck-permissions`.
- **Test behavior.** `tests/run.sh` checks what the kit promises, above all who gets which access
  (an area's sessions never get a login it isn't given). Run it before every PR, and
  `tests/run.sh --live` after changing how sessions are launched (it starts and removes two real
  Agent Deck sessions). Add a test with every new behavior. CI runs `tests/run.sh` on each PR.
- Commands are plain bash (+ jq), macOS first. Run `bash -n` on scripts you change.
- **Dependencies are declared.** Anything a `deck-*` command needs goes in `plugins/agent-deck-kit/Brewfile`
  (or, if only some settings need it, in `deck-doctor`'s optional checks). Tests fail on a
  dependency that isn't declared.
- **One Python version.** Python runs only through `bin/deck-python`, which uses exactly the version
  in `plugins/agent-deck-kit/.python-version` and never falls back to another (CI uses the same
  file). To move to a new version, change that file in a PR and run the tests on it.
- Every change: bump `version` in `plugins/agent-deck-kit/.claude-plugin/plugin.json`, add a
  CHANGELOG.md line, run `claude plugin validate .` and `claude plugin validate plugins/agent-deck-kit`.
- The `version-check` workflow fails a PR that changes the plugin without that bump.
- Changes go through a PR: `main` is protected (no direct pushes or force pushes; a PR needs the
  owner's review per `.github/CODEOWNERS`, and only the owner can merge without it). Merge only
  when the user says so. Merging to `main` tags and releases `v<version>` by itself
  (`.github/workflows/release.yml`); don't tag by hand.
