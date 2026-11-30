#!/usr/bin/env bash
# Simulates an interrupted transaction (journal + snapshot on disk) and verifies recovery.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
command -v quickshell >/dev/null 2>&1 || { echo "SKIP: quickshell not available"; exit 0; }
[ -f "${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}/version.txt" ] || { echo "SKIP: Serpantinum source not found"; exit 0; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/state/serpantinum-studio/snapshots"

jq '.bar.moduleStyles = {"kb":{"background":"#112233"}}' \
    "$ROOT/tests/fixtures/settings/base.json" > "$TMP/settings.json"

SNAP="$TMP/state/serpantinum-studio/snapshots/snap-test.json"
jq -n '{
    schemaVersion: 1,
    id: "snap-test",
    createdAt: "2026-11-30T00:00:00Z",
    reason: "simulated-interruption",
    managedPaths: ["bar.moduleStyles.kb.background"],
    before: {"bar.moduleStyles.kb.background": {absent: true}},
    after: {"bar.moduleStyles.kb.background": "#112233"},
    settingsBefore: {}
}' > "$SNAP"

jq -n --arg snap "$SNAP" --arg target "$TMP/settings.json" '{
    schemaVersion: 1,
    createdAt: "2026-11-30T00:00:00Z",
    stage: "prepared",
    target: $target,
    snapshotPath: $snap,
    expectedHash: "simulated",
    reason: "simulated-interruption"
}' > "$TMP/state/serpantinum-studio/journal.json"

export QS_SETTINGS="$TMP/settings.json"
export XDG_STATE_HOME="$TMP/state"
export STUDIO_ROOT="$ROOT"
export SERPANTINUM_DIR="${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}"

set +e
OUT="$(cd "$ROOT/tests/integration" && timeout 45 quickshell -p crash-recovery.qml 2>&1)"
RC=$?
set -e
echo "$OUT" | grep -E "CR (outcome|fail)" || true
[ "$RC" -eq 0 ] || { echo "FAIL: recovery harness exited with $RC" >&2; exit 1; }
grep -q "restored=true" <<<"$OUT" || { echo "FAIL: snapshot was not restored" >&2; exit 1; }
if grep -q "#112233" "$TMP/settings.json"; then
    echo "FAIL: configuration still contains the applied test value" >&2
    exit 1
fi
[ ! -f "$TMP/state/serpantinum-studio/journal.json" ] || { echo "FAIL: journal was not cleared" >&2; exit 1; }
echo "crash recovery test passed"
