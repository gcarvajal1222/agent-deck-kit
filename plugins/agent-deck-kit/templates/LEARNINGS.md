# Conductor memory (personal)

Your own preferences and decisions. It lives at `[conductor] memory_file` (default
`~/.config/agent-deck/LEARNINGS.md`), on this machine only: keep it out of any repo. The conductor
reads it at startup and adds to it. General know-how meant for everyone goes in the kit's shared
learnings instead (`conductor/LEARNINGS.md`, changed through a PR).

## Standing preferences

- Work is planned as GitHub issues on their area's board, one issue per repo.
- Each issue gets its own Agent Deck session, in its area's group, on its own worktree branch.
- The user reviews code in the VS Code diff editor (`deck-diff`) before anything is pushed.
- Ask before creating issues, launching sessions or changing the board. Never merge.
- Replies: short, plain sentences. Lead with what needs the user.

## How to add an entry

Add an entry when the user corrects you, decides something that should stick, or a pattern
repeats. Move an entry into POLICY.md once it has held 3+ times. Delete entries that are wrong.

### [YYYYMMDD-NNN] Short description
- **Type**: preference | decision | pattern | mistake
- **Context**: what happened
- **Lesson**: what to do from now on

---
