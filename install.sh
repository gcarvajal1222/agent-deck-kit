#!/usr/bin/env bash
# install.sh: put the agent-deck-kit commands (deck-*) on PATH from this checkout, for any agent.
# (With the Claude Code plugin you don't need this: deck-setup links them too.)
set -euo pipefail
BIN="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/plugins/agent-deck-kit/bin"
if [[ -d /opt/homebrew/bin && -w /opt/homebrew/bin ]]; then DEST=/opt/homebrew/bin; else DEST="$HOME/.local/bin"; mkdir -p "$DEST"; fi
for tool in "$BIN"/deck-*; do ln -sf "$tool" "$DEST/$(basename "$tool")"; echo "linked $(basename "$tool") -> $tool"; done
case ":$PATH:" in *":$DEST:"*) ;; *) echo "Add $DEST to your PATH." ;; esac
echo "Next: ask your agent to \"set up agent deck\" (skill: plugins/agent-deck-kit/skills/agent-deck-setup/SKILL.md), or run deck-setup."
