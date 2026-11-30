#!/usr/bin/env bash
# Install/uninstall lifecycle test in an isolated HOME. Never touches the real environment.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
command -v jq >/dev/null 2>&1 || { echo "SKIP: jq not available"; exit 0; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"
export XDG_DATA_HOME="$TMP/data"
export XDG_CONFIG_HOME="$TMP/config"
export XDG_STATE_HOME="$TMP/state"
export SERPANTINUM_DIR="${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}"
mkdir -p "$HOME"

if [ ! -f "$SERPANTINUM_DIR/version.txt" ]; then
    echo "SKIP: Serpantinum source not found"
    exit 0
fi

before="$(cd "$SERPANTINUM_DIR" && find . -type f -printf '%p %s\n' | sort | sha256sum | awk '{print $1}')"

"$ROOT/install.sh" --user >"$TMP/install.log" 2>&1
[ -x "$XDG_DATA_HOME/serpantinum-studio/bin/studio-doctor" ] || { echo "FAIL: doctor not installed" >&2; exit 1; }
jq -e '.tabs[] | select(.key == "studio")' "$XDG_CONFIG_HOME/serpantinum/guide-tabs.json" >/dev/null \
    || { echo "FAIL: provider entry missing" >&2; exit 1; }

json="$("$XDG_DATA_HOME/serpantinum-studio/bin/studio-doctor" --json)"
grep -q '"provider":"ok"' <<<"$json" || { echo "FAIL: doctor does not report provider ok" >&2; exit 1; }

after="$(cd "$SERPANTINUM_DIR" && find . -type f -printf '%p %s\n' | sort | sha256sum | awk '{print $1}')"
[ "$before" = "$after" ] || { echo "FAIL: Serpantinum source tree changed" >&2; exit 1; }

"$ROOT/uninstall.sh" >"$TMP/uninstall.log" 2>&1
[ ! -e "$XDG_DATA_HOME/serpantinum-studio" ] || { echo "FAIL: install directory remains" >&2; exit 1; }
if [ -f "$XDG_CONFIG_HOME/serpantinum/guide-tabs.json" ]; then
    jq -e '.tabs[] | select(.key == "studio")' "$XDG_CONFIG_HOME/serpantinum/guide-tabs.json" >/dev/null \
        && { echo "FAIL: provider entry remains" >&2; exit 1; }
fi

echo "packaging lifecycle test passed"
