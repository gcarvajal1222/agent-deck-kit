# Changelog

## 0.2.0

- Simpler conductor guide (`conductor/POLICY.md`): a best-effort flow (research and plan, maybe
  an issue, put it on the board, prioritize, work, review and ship) instead of a rulebook.
  Research can end in an answer or a memory update. The conductor may edit, close, re-prioritize
  and clean up issues and board items; it asks first only for what can't be undone.

## 0.1.0

- First release, moved out of mac-setup: conductor policy and instructions, setup skill with
  board import, `deck-setup`, `deck-permissions`, `deck-board-import`, `deck-diff`, `deck-open`,
  `deck-config`.
- The conductor can run on Claude, Codex, Pi or Hermes (`[conductor] agent`); work sessions on any
  agent Agent Deck runs (`[sessions] agent`, per-area override).
- Memory location is configurable (`[conductor] memory_file`).
- MIT license; `main` takes changes only through pull requests reviewed by the owner (CODEOWNERS).
