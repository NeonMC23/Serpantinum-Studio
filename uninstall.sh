#!/bin/sh
# uninstall.sh - remove the per-user installation and the Guide provider entry.
set -eu

DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/serpantinum-studio"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/serpantinum"
PROVIDER="$CONFIG_DIR/guide-tabs.json"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/serpantinum-studio"
PURGE=0
[ "${1:-}" = "--purge" ] && PURGE=1

if [ -f "$PROVIDER" ] && command -v jq >/dev/null 2>&1; then
    tmp="$PROVIDER.tmp.$$"
    jq '.tabs = ((.tabs // []) | map(select(.key != "studio")))' "$PROVIDER" > "$tmp" && mv -f "$tmp" "$PROVIDER"
    remaining="$(jq '.tabs | length' "$PROVIDER")"
    if [ "$remaining" = "0" ]; then
        rm -f "$PROVIDER"
    fi
fi

rm -rf "$DATA_DIR"
if [ "$PURGE" -eq 1 ]; then
    rm -rf "$STATE_DIR"
    echo "Removed Studio data, snapshots and preferences."
else
    echo "Kept snapshots in $STATE_DIR (use --purge to remove them)."
fi
echo "Serpantinum Studio uninstalled."
