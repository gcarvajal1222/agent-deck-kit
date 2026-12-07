#!/usr/bin/env bash
# check-version.sh <base-ref>: fail if the plugin changed since <base-ref> without a higher
# version in plugin.json and a CHANGELOG.md section for it.
set -euo pipefail
base="${1:?Usage: check-version.sh <base-ref>}"
manifest=plugins/agent-deck-kit/.claude-plugin/plugin.json

if git diff --quiet "$base...HEAD" -- plugins/ .claude-plugin/; then
  echo "The plugin didn't change: no version bump needed."; exit 0
fi
old=$(git show "$base:$manifest" | jq -r .version)
new=$(jq -r .version "$manifest")
if [[ "$old" == "$new" || "$(printf '%s\n%s\n' "$old" "$new" | sort -V | tail -1)" != "$new" ]]; then
  echo "::error::The plugin changed: raise version in $manifest above $old (it is $new)."; exit 1
fi
grep -qxF "## $new" CHANGELOG.md || { echo "::error::Add a '## $new' section to CHANGELOG.md."; exit 1; }
echo "Version $old -> $new."
