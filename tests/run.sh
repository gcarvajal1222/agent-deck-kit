#!/usr/bin/env bash
# Tests for the kit's behavior. Run from anywhere:  tests/run.sh
#   tests/run.sh --live   also checks, with real Agent Deck sessions, that a session gets exactly
#                         the AZURE_CONFIG_DIR its wrapper sets and not the launcher's (macOS, needs
#                         agent-deck; creates two short-lived sessions and removes them)
# Uses a made-up workspace in a temp folder; never reads or changes your real one.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT/plugins/agent-deck-kit/bin"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T/home" DECK_WORKSPACE="$T/workspace.toml"; mkdir -p "$HOME"
pass=0; fail=0
ok()   { pass=$((pass+1)); echo "ok   $1"; }
bad()  { fail=$((fail+1)); echo "FAIL $1"; [[ -n "${2:-}" ]] && echo "     $2"; }
is()   { [[ "$2" == "$3" ]] && ok "$1" || bad "$1" "expected [$3], got [$2]"; }
has()  { [[ "$2" == *"$3"* ]] && ok "$1" || bad "$1" "[$2] should contain [$3]"; }
hasnt(){ [[ "$2" != *"$3"* ]] && ok "$1" || bad "$1" "[$2] should not contain [$3]"; }
fails(){ local d="$1"; shift; "$@" >/dev/null 2>&1 && bad "$d" "command succeeded: $*" || ok "$d"; }

cat > "$DECK_WORKSPACE" <<'TOML'
[conductor]
name = "test"
azure = ["admin", "read"]

[azure.configs.read]
path = "~/.azure-read"
description = "Reader on the test subscription"

[azure.configs.admin]
path = "~/.azure-admin"
description = "Owner on the test subscription"

[[areas]]
name = "readers"
azure = ["read"]
repos = []

[[areas]]
name = "nothing"
repos = []
TOML

echo "# deck-config"
is  "prints a value"                   "$("$BIN/deck-config" '.conductor.name')" "test"
is  "passes jq options before filter"  "$("$BIN/deck-config" --arg a readers '.areas[] | select(.name == $a) | .azure[0]')" "read"

echo "# deck-azure: who gets which login"
w="$("$BIN/deck-azure" wrapper conductor)"
is    "conductor gets its first login"           "$w" "env AZURE_CONFIG_DIR=$HOME/.azure-admin {command}"
w="$("$BIN/deck-azure" wrapper readers)"
is    "area gets its own login"                  "$w" "env AZURE_CONFIG_DIR=$HOME/.azure-read {command}"
hasnt "area never gets a login it isn't given"   "$w" "azure-admin"
l="$("$BIN/deck-azure" list readers)"
hasnt "area's list leaves out other logins"      "$l" "admin"
has   "list shows what a login can do"           "$l" "Reader on the test subscription"
is    "conductor's list keeps its order"         "$("$BIN/deck-azure" list conductor | cut -f1 | tr '\n' ' ')" "admin read "
w="$("$BIN/deck-azure" wrapper nothing)"
is    "no logins means the empty folder"         "$w" "env AZURE_CONFIG_DIR=$HOME/.config/agent-deck/azure-none {command}"
hasnt "no logins never falls back to ~/.azure"   "$w" "$HOME/.azure "
[[ -d "$HOME/.config/agent-deck/azure-none" ]] && ok "the empty folder exists" || bad "the empty folder exists"
has   "list says when there are none"            "$("$BIN/deck-azure" list nothing)" "(none"
fails "an unknown area is an error"              "$BIN/deck-azure" wrapper no-such-area
"$BIN/deck-azure" check && ok "check passes when every name exists" || bad "check passes when every name exists"

echo "# deck-azure: mistakes in the workspace"
cp "$DECK_WORKSPACE" "$T/good.toml"
sed 's/azure = \["read"\]/azure = ["typo"]/' "$T/good.toml" > "$DECK_WORKSPACE"
fails "check fails on a name not in [azure.configs]"  "$BIN/deck-azure" check
fails "wrapper fails on a name not in [azure.configs]" "$BIN/deck-azure" wrapper readers
cp "$T/good.toml" "$DECK_WORKSPACE"
is    "a path with spaces stays one argument" \
      "$(sed 's#~/.azure-read#~/my azure#' "$T/good.toml" > "$DECK_WORKSPACE"; "$BIN/deck-azure" wrapper readers)" \
      "env AZURE_CONFIG_DIR=$HOME/my\\ azure {command}"
cp "$T/good.toml" "$DECK_WORKSPACE"

echo "# templates and scripts"
tpl="$ROOT/plugins/agent-deck-kit/templates/workspace.example.toml"
DECK_WORKSPACE="$tpl" "$BIN/deck-config" . >/dev/null 2>&1 && ok "the template is valid TOML" || bad "the template is valid TOML"
grep -q '<[a-z|-]*>' "$tpl" && ok "the template has <placeholders> (so deck-setup refuses it as is)" || bad "the template has <placeholders>"
for s in "$BIN"/deck-* "$ROOT"/.github/scripts/*.sh "$ROOT"/install.sh; do
  bash -n "$s" 2>/dev/null && ok "syntax: $(basename "$s")" || bad "syntax: $(basename "$s")"
done

echo "# memory"
shared="$ROOT/plugins/agent-deck-kit/conductor/LEARNINGS.md"
[[ -f "$shared" ]] && ok "the kit ships shared learnings" || bad "the kit ships shared learnings"
leak="$(grep -nE '/Users/|/home/|github\.com/[A-Za-z0-9-]+/|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}' "$shared")"
is  "shared learnings name no users, paths, repos or emails" "$leak" ""
is  "the template's memory stays out of repos" \
    "$(DECK_WORKSPACE="$tpl" "$BIN/deck-config" .conductor.memory_file)" "~/.config/agent-deck/LEARNINGS.md"
grep -q 'SHARED-LEARNINGS.md' "$BIN/deck-setup" && ok "deck-setup links the shared learnings" || bad "deck-setup links the shared learnings"

echo "# deck-defaults"
cfgdst="$HOME/.config/agent-deck/config.toml"
DECK_WORKSPACE="$ROOT/plugins/agent-deck-kit/templates/agent-deck.config.toml" "$BIN/deck-config" . >/dev/null 2>&1 \
  && ok "the default settings are valid TOML" || bad "the default settings are valid TOML"
rm -f "$cfgdst"; "$BIN/deck-defaults" >/dev/null
cmp -s "$cfgdst" "$ROOT/plugins/agent-deck-kit/templates/agent-deck.config.toml" && ok "installs the defaults when there are none" || bad "installs the defaults when there are none"
echo 'theme = "mine"' > "$cfgdst"; "$BIN/deck-defaults" >/dev/null
is  "never overwrites your settings" "$(cat "$cfgdst")" 'theme = "mine"'
has "--diff shows how yours differ" "$("$BIN/deck-defaults" --diff)" 'theme = "mine"'
rm -f "$cfgdst"; ln -s "$T/gone/config.toml" "$cfgdst"; "$BIN/deck-defaults" >/dev/null
[[ -f "$cfgdst" && ! -L "$cfgdst" ]] && ok "replaces a link that points nowhere" || bad "replaces a link that points nowhere"
grep -q 'deck-defaults' "$BIN/deck-setup" && ok "deck-setup installs the defaults" || bad "deck-setup installs the defaults"

echo "# check-version.sh"
g="$T/repo"; mkdir -p "$g/plugins/agent-deck-kit/.claude-plugin"; cd "$g" && git init -q && git config user.email t@t && git config user.name t
echo '{"version":"1.0.0"}' > plugins/agent-deck-kit/.claude-plugin/plugin.json; printf '## 1.0.0\n' > CHANGELOG.md; echo a > README.md
git add -A && git commit -qm base && git branch -q base
cv="$ROOT/.github/scripts/check-version.sh"
echo b >> README.md && git commit -qam docs
"$cv" base >/dev/null && ok "docs-only change needs no bump" || bad "docs-only change needs no bump"
echo x > plugins/agent-deck-kit/x && git add -A && git commit -qm change
fails "plugin change without a bump fails" "$cv" base
echo '{"version":"0.9.0"}' > plugins/agent-deck-kit/.claude-plugin/plugin.json && printf '## 0.9.0\n' >> CHANGELOG.md && git commit -qam lower
fails "a lower version fails" "$cv" base
echo '{"version":"1.1.0"}' > plugins/agent-deck-kit/.claude-plugin/plugin.json && git commit -qam nochangelog
fails "a bump without a CHANGELOG section fails" "$cv" base
printf '## 1.1.0\n' >> CHANGELOG.md && git commit -qam ok
"$cv" base >/dev/null && ok "a bump with a CHANGELOG section passes" || bad "a bump with a CHANGELOG section passes"
cd "$ROOT"

# --- deck-permissions --dry-run (must work inside a sandbox: no /dev/fd, no temp files) ---
P="$BIN/deck-permissions"; ph="$T/perm"; mkdir -p "$ph/.claude"
out="$(HOME="$ph" "$P" --dry-run claude 2>&1)"
has   "dry run lists what it would add"              "$out" 'permissions.allow += "Bash(deck-open *)"'
is    "dry run writes nothing"                       "$(ls -A "$ph/.claude")" ""
echo '{"sandbox":{"excludedCommands":["deck-open *"]},"permissions":{"allow":["Bash(deck-open *)"]}}' > "$ph/.claude/settings.json"
has   "dry run says when nothing would change"       "$(HOME="$ph" "$P" --dry-run claude 2>&1)" "No change"
hasnt "dry run uses no process substitution"         "$(grep -v '^ *#' "$P")" "<("
echo '{bad' > "$ph/.claude/settings.json"
fails "dry run fails on a broken settings file"      env HOME="$ph" "$P" --dry-run claude
has   "codex dry run shows the rule"                 "$(HOME="$ph" "$P" --dry-run codex 2>&1)" "prefix_rule"

# --- deck-settings ---
S="$BIN/deck-settings"; export DECK_CONFIG="$T/agent-deck-config.toml"
out="$("$S")"
has   "lists the workspace and says it exists"       "$out" "workspace  ok"
has   "says when Agent Deck's config is missing"     "$out" "config     missing"
is    "path prints the workspace path"               "$("$S" path workspace)" "$DECK_WORKSPACE"
is    "path prints the config path"                  "$("$S" path config)" "$DECK_CONFIG"
fails "an unknown file name is an error"             "$S" path nope
fails "show stops on an unknown file name"           "$S" show nope
is    "show prints the one file it's given"          "$("$S" show workspace)" "$(cat "$DECK_WORKSPACE")"
fails "open refuses a missing file"                  "$S" open config
echo 'theme = "dark"' > "$DECK_CONFIG"
has   "show prints both files with headers"          "$("$S" show)" "# ==> $DECK_CONFIG"
hasnt "runs in macOS bash 3.2: no mapfile"           "$(cat "$S")" "mapfile"
hasnt "runs in a sandbox: no process substitution"   "$(grep -v '^ *#' "$S")" "<("
has   "the slash command runs deck-settings"         "$(cat "$ROOT/plugins/agent-deck-kit/commands/deck-settings.md")" "deck-settings open"
unset DECK_CONFIG

# --- one pinned Python version ---
K="$ROOT/plugins/agent-deck-kit"; want="$(tr -d '[:space:]' < "$K/.python-version")"
has   "a Python version is pinned"                   "$want" "3."
is    "deck-python reports the pinned version"       "$("$BIN/deck-python" --version-wanted)" "$want"
is    "deck-python runs exactly that version"        "$("$BIN/deck-python" -c 'import sys; print("%d.%d" % sys.version_info[:2])')" "$want"
is    "CI tests on the same version"                 "$(grep -c 'python-version-file: plugins/agent-deck-kit/.python-version' "$ROOT/.github/workflows/tests.yml")" "1"
for s in "$K"/bin/deck-*; do
  case $(basename "$s") in deck-python|deck-doctor) continue ;; esac   # deck-doctor only names it in messages
  hasnt "$(basename "$s") runs no Python except deck-python" "$(grep -v '^ *#' "$s" | grep -E '(^|[^-])python' || true)" "python"
done
fake="$T/nopy"; mkdir -p "$fake/bin" "$fake/.."; cp "$BIN/deck-python" "$fake/bin/"; echo "3.1" > "$fake/.python-version"
out="$(PATH=/usr/bin:/bin "$fake/bin/deck-python" -c 1 2>&1)"; rc=$?
is    "a missing version fails, no fallback"         "$rc" "1"
has   "and says how to install it"                   "$out" "brew install python@3.1"

# --- dependencies are declared and checked ---
bf="$K/Brewfile"
has   "Brewfile installs the pinned Python"          "$(cat "$bf")" "brew \"python@$want\""
for d in agent-deck gh jq git github-mcp-server; do
  has "Brewfile declares $d"                         "$(grep -v '^ *#' "$bf")" "$d\""
  has "deck-doctor checks $d"                        "$(cat "$BIN/deck-doctor")" "$d"
done
used="$(cat "$K"/bin/deck-* | grep -v '^ *#' | grep -oE '(^|[ ($|])(agent-deck|gh|jq|git|github-mcp-server|code|az|curl|uv|node|npm|yq) ' | tr -d ' ($|' | sort -u)"
for c in $used; do
  has "deck-doctor knows $c (used by a deck-* command)" "$(cat "$BIN/deck-doctor" "$BIN/deck-python")" "$c"
done
nb="$T/nobin"; mkdir -p "$nb"; for c in bash env dirname readlink tr cat sed grep printf jq; do ln -sf "$(command -v $c)" "$nb/$c"; done
out="$(PATH="$nb" "$BIN/deck-doctor" 2>&1)"; rc=$?
is    "deck-doctor fails when something is missing"  "$rc" "1"
has   "and says how to install it"                   "$out" "brew install gh"
has   "and points to --install"                      "$out" "deck-doctor --install"
has   "deck-setup runs deck-doctor first"            "$(cat "$BIN/deck-setup")" '"$BIN_SRC/deck-doctor"'

if [[ "${1:-}" == "--live" ]]; then
  echo "# live: Agent Deck sessions get only their wrapper's login"
  HOME="$(eval echo ~"$(id -un)")"; export HOME; unset DECK_WORKSPACE
  out="$T/live"; mkdir -p "$out"; id="deck-test-$$"
  for kind in wrapped plain; do
    args=(-t "$id-$kind" -c "sh -c 'echo \"[\$AZURE_CONFIG_DIR]\" > $out/$kind; sleep 30'")
    [[ $kind == wrapped ]] && args+=(--wrapper "env AZURE_CONFIG_DIR=/allowed {command}")
    AZURE_CONFIG_DIR=/launcher agent-deck add "$out" "${args[@]}" >/dev/null 2>&1
    AZURE_CONFIG_DIR=/launcher agent-deck session start "$id-$kind" >/dev/null 2>&1
  done
  for _ in $(seq 15); do [[ -s $out/wrapped && -s $out/plain ]] && break; sleep 1; done
  is    "a wrapped session gets the wrapper's login"      "$(cat "$out/wrapped" 2>/dev/null)" "[/allowed]"
  hasnt "a session never inherits the launcher's login"   "$(cat "$out/plain" 2>/dev/null)" "/launcher"
  for kind in wrapped plain; do agent-deck session stop "$id-$kind" >/dev/null 2>&1; agent-deck remove "$id-$kind" >/dev/null 2>&1; done
fi

echo; echo "$pass passed, $fail failed"
[[ $fail == 0 ]]
