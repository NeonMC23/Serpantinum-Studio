#!/usr/bin/env bash
# Integration test: apply a module style through the Studio QML backend, verify it,
# then revert from the snapshot. Uses a temporary settings file only.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

if ! command -v quickshell >/dev/null 2>&1; then
    echo "SKIP: quickshell is not available; integration test not run."
    exit 0
fi
if [ ! -f "${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}/version.txt" ]; then
    echo "SKIP: Serpantinum source not found; integration test not run."
    exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp "$ROOT/tests/fixtures/settings/base.json" "$TMP/settings.json"
mkdir -p "$TMP/state"

export QS_SETTINGS="$TMP/settings.json"
export XDG_STATE_HOME="$TMP/state"
export STUDIO_ROOT="$ROOT"
export SERPANTINUM_DIR="${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}"

set +e
OUT="$(cd "$ROOT/tests/integration" && timeout 45 quickshell -p apply-revert.qml 2>&1)"
RC=$?
set -e

echo "$OUT" | grep -E "^.*IT (ready|phase1|revert|fail)" || true

if [ "$RC" -ne 0 ]; then
    echo "FAIL: harness exited with $RC" >&2
    echo "$OUT" | tail -20 >&2
    exit 1
fi

grep -q "applied=true" <<<"$OUT" || { echo "FAIL: style was not applied" >&2; exit 1; }
grep -q "restored=true" <<<"$OUT" || { echo "FAIL: style was not restored" >&2; exit 1; }

if grep -q "#112233" "$TMP/settings.json"; then
    echo "FAIL: reverted configuration still contains the test value" >&2
    exit 1
fi

COUNT="$(find "$TMP/state/serpantinum-studio/snapshots" -type f -name '*.json' | wc -l | tr -d ' ')"
if [ "$COUNT" -lt 2 ]; then
    echo "FAIL: expected at least two snapshots, found $COUNT" >&2
    exit 1
fi

echo "integration test passed ($COUNT snapshots)"
