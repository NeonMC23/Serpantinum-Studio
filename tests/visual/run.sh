#!/usr/bin/env bash
# Capture Studio screens with an isolated configuration. Requires a running Wayland session.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
command -v quickshell >/dev/null 2>&1 || { echo "SKIP: quickshell not available"; exit 0; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp "$ROOT/tests/fixtures/settings/base.json" "$TMP/settings.json"
mkdir -p "$TMP/state" "$ROOT/dist/screenshots"

STUDIO_ROOT="$ROOT" \
STUDIO_SHOTS="$ROOT/dist/screenshots" \
QS_SETTINGS="$TMP/settings.json" \
XDG_STATE_HOME="$TMP/state" \
timeout 45 quickshell -p "$ROOT/tests/visual/shell.qml" 2>&1 | grep -E "SHOT|Error" || true

ls -1 "$ROOT/dist/screenshots"
