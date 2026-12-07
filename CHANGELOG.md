# Changelog

## 0.1.0

- First release, moved out of mac-setup: conductor policy and instructions, setup skill with
  board import, `deck-setup`, `deck-permissions`, `deck-board-import`, `deck-diff`, `deck-open`,
  `deck-config`.
- The conductor can run on Claude, Codex, Pi or Hermes (`[conductor] agent`); work sessions on any
  agent Agent Deck runs (`[sessions] agent`, per-area override).
- Memory location is configurable (`[conductor] memory_file`).
- MIT license; `main` takes changes only through pull requests reviewed by the owner (CODEOWNERS).
