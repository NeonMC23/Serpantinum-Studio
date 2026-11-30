#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
command -v quickshell >/dev/null 2>&1 || { echo "SKIP: quickshell not available"; exit 0; }
[ -f "${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}/version.txt" ] || { echo "SKIP: Serpantinum source not found"; exit 0; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp "$ROOT/tests/fixtures/settings/base.json" "$TMP/settings.json"
mkdir -p "$TMP/state"

export QS_SETTINGS="$TMP/settings.json"
export XDG_STATE_HOME="$TMP/state"
export XDG_DATA_HOME="$TMP/data"
export STUDIO_ROOT="$ROOT"
export SERPANTINUM_DIR="${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}"

set +e
OUT="$(cd "$ROOT/tests/integration" && timeout 45 quickshell -p library.qml 2>&1)"
RC=$?
set -e
echo "$OUT" | grep -E "LIB (phase|fail)" || true
[ "$RC" -eq 0 ] || { echo "FAIL: library harness exited with $RC" >&2; exit 1; }
COUNT="$(find "$TMP/data/serpantinum-studio/themes" -type f -name '*.sstudio.json' | wc -l | tr -d ' ')"
[ "$COUNT" -eq 1 ] || { echo "FAIL: expected one theme after delete, found $COUNT" >&2; exit 1; }
echo "theme library test passed"
