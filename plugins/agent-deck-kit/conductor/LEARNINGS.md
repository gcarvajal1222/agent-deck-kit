# Conductor learnings (shared)

What conductors have learned about doing this job well, for anyone who uses the kit. It ships
with the kit and every conductor reads it at startup (`./SHARED-LEARNINGS.md`, linked here by
`deck-setup`).

- Only general know-how about the conductor's work: no names, repos, boards, paths, accounts or
  anyone's preferences. Those go in the user's personal memory (`./LEARNINGS.md`).
- Change it only through a PR on the kit, like any other kit change. Once an entry has held 3+
  times, make it a rule in `POLICY.md` and remove it here.

### [YYYYMMDD-NNN] Short description
- **Type**: pattern | mistake
- **Context**: what happened, in general terms
- **Lesson**: what to do from now on

---

### [20261207-001] A session doesn't inherit the conductor's environment
- **Type**: pattern
- **Context**: Giving a work session a credential or setting by exporting it in the conductor's shell did nothing; the session started without it.
- **Lesson**: Pass a session's environment with Agent Deck's `--wrapper "env NAME=value {command}"`, and set it explicitly even for "none", so the session never falls back to a default.

### [20261207-002] Restarting yourself ends your turn
- **Type**: pattern
- **Context**: `agent-deck session restart conductor-<name>` from inside the conductor ends its pane right away.
- **Lesson**: Write your whole reply first and make the restart the last command of the turn.

### [20261207-003] Run irreversible steps one at a time
- **Type**: pattern
- **Context**: An agent's safety checks can refuse one command that bundles a merge, a tag push and a file change, even after the user approved the merge.
- **Lesson**: Run each irreversible step (merge, push, delete) as its own command, so a refusal blocks only that step and the rest can go on.
