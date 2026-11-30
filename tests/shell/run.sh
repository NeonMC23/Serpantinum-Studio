#!/usr/bin/env bash
# Tests for bin/studio-fileio. No external services, no user configuration.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
HELPER="$ROOT/bin/studio-fileio"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export XDG_STATE_HOME="$TMP/state"
export HOME="$TMP/home"

fail=0
check() {
    if [ "$1" != "$2" ]; then
        echo "FAIL: $3 (expected '$2', got '$1')" >&2
        fail=1
    else
        echo "ok: $3"
    fi
}

mkdir -p "$TMP/config"
printf '{"bar":{"height":40}}\n' > "$TMP/config/settings.json"

h1="$("$HELPER" sha256 "$TMP/config/settings.json")"
check "$(printf '%s' "$h1" | wc -c | tr -d ' ')" "64" "sha256 length"

printf '{"bar":{"height":44}}\n' > "$TMP/new.json"
h2="$("$HELPER" cas-write "$TMP/config/settings.json" "$h1" "$TMP/new.json")"
check "$(grep -c '44' "$TMP/config/settings.json")" "1" "cas-write applied"

set +e
"$HELPER" cas-write "$TMP/config/settings.json" "$h1" "$TMP/new.json" >/dev/null 2>&1
rc=$?
set -e
check "$rc" "3" "cas-write detects stale hash"

"$HELPER" snapshot "$TMP/config/settings.json" "$TMP/snapshots/0001.json"
check "$(test -f "$TMP/snapshots/0001.json" && echo yes)" "yes" "snapshot created"
check "$(stat -c '%a' "$TMP/snapshots/0001.json")" "600" "snapshot permissions"

# Retention: create 12 snapshots, prune to 10 newest by mtime.
for i in $(seq -w 1 12); do
    printf '{"n":%s}\n' "$i" > "$TMP/source-$i.json"
    "$HELPER" snapshot "$TMP/source-$i.json" "$TMP/snapshots/$i.json"
    sleep 0.01
done
"$HELPER" prune "$TMP/snapshots" 10
count="$(find "$TMP/snapshots" -maxdepth 1 -type f -name '*.json' | wc -l | tr -d ' ')"
check "$count" "10" "prune keeps 10 snapshots"

printf '{"bar":{"height":40}}\n' > "$TMP/clash.json"
mkdir -p "$TMP/readonly"
printf 'x\n' > "$TMP/readonly/file"
chmod 500 "$TMP/readonly"
set +e
"$HELPER" cas-write "$TMP/readonly/file" absent "$TMP/clash.json" >/dev/null 2>&1
rc=$?
set -e
chmod 700 "$TMP/readonly"
# Expected: conflict (file exists, expected absent), not a write.
check "$rc" "3" "cas-write refuses to overwrite an unexpected file"

printf '{"sized":true}' > "$TMP/sized.json"
{ printf '14\n'; cat "$TMP/sized.json"; } | "$HELPER" write-sized "$TMP/sized-out.json"
check "$(cat "$TMP/sized-out.json")" '{"sized":true}' "sized write"

set +e
{ printf '14\n'; cat "$TMP/sized.json"; } | "$HELPER" cas-write-sized "$TMP/sized-out.json" "$h1" >/dev/null 2>&1
rc=$?
set -e
check "$rc" "3" "sized cas detects conflict"

if [ "$fail" -ne 0 ]; then
    echo "shell tests failed" >&2
    exit 1
fi
echo "shell tests passed"
