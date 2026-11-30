#!/usr/bin/env bash
# Verify the Guide provider integration in an isolated config.
# Requires SERPANTINUM_DEV pointing at a checkout whose Guide has the provider support.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
GUIDE_ROOT="${SERPANTINUM_DEV:-}"
command -v quickshell >/dev/null 2>&1 || { echo "SKIP: quickshell not available"; exit 0; }
[ -n "$GUIDE_ROOT" ] && [ -f "$GUIDE_ROOT/src/quickshell/guide/GuidePopup.qml" ] || {
    echo "SKIP: SERPANTINUM_DEV must point at a checkout with the provider patch"; exit 0;
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/config/serpantinum" "$TMP/state" "$ROOT/dist"
cp "$ROOT/tests/fixtures/settings/base.json" "$TMP/config/serpantinum/settings.json"

python3 - "$ROOT" "$TMP/config/serpantinum/guide-tabs.json" <<'PY'
import json, sys, pathlib
root, target = sys.argv[1], sys.argv[2]
doc = {"version": 1, "tabs": [{
    "id": "StudioAppearance", "key": "studio_appearance", "name": "Appearance",
    "icon": "\U000f03d8", "parent": "bar",
    "file": "file://" + pathlib.Path(root).as_posix().replace(" ", "%20") + "/qml/StudioFallback.qml"
}]}
pathlib.Path(target).write_text(json.dumps(doc))
PY

export XDG_CONFIG_HOME="$TMP/config"
export XDG_STATE_HOME="$TMP/state"
export QS_SETTINGS="$TMP/config/serpantinum/settings.json"
export SERPANTINUM_DIR="$GUIDE_ROOT/src"
export GUIDE_ROOT="$GUIDE_ROOT"
export GUIDE_SHOT="$ROOT/dist/guide-integration.png"

set +e
OUT="$(cd "$ROOT/tests/integration" && timeout 45 quickshell -p guide.qml 2>&1)"
RC=$?
set -e
echo "$OUT" | grep -E "GUIDE" || true
[ "$RC" -eq 0 ] || { echo "FAIL: guide harness exited with $RC" >&2; exit 1; }
grep -q "GUIDE bar=[0-9].*appearance=[0-9]" <<<"$OUT" || { echo "FAIL: provider subtab not resolved" >&2; exit 1; }
[ -f "$GUIDE_SHOT" ] || { echo "FAIL: screenshot not written" >&2; exit 1; }
echo "guide integration passed: $GUIDE_SHOT"
