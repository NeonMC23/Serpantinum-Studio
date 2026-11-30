#!/bin/sh
# install.sh - per-user installation of Serpantinum Studio.
# Never writes to the Serpantinum source tree.
set -eu

ROOT="${STUDIO_SOURCE_DIR:-$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)}"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/serpantinum-studio"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/serpantinum"
PROVIDER="$CONFIG_DIR/guide-tabs.json"
SHELL_ROOT="${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}"

if [ "${1:-}" != "--user" ]; then
    echo "Usage: ./install.sh --user" >&2
    exit 2
fi

if [ ! -f "$SHELL_ROOT/version.txt" ]; then
    echo "install: Serpantinum source not found at $SHELL_ROOT" >&2
    echo "Set SERPANTINUM_DIR if it is installed elsewhere." >&2
    exit 3
fi
if ! command -v jq >/dev/null 2>&1; then
    echo "install: jq is required to register the Guide page safely" >&2
    exit 4
fi

mkdir -p "$DATA_DIR" "$CONFIG_DIR"
rm -rf "$DATA_DIR/qml" "$DATA_DIR/bin" "$DATA_DIR/share"
cp -R "$ROOT/qml" "$DATA_DIR/qml"
cp -R "$ROOT/bin" "$DATA_DIR/bin"
cp -R "$ROOT/share" "$DATA_DIR/share"
cp "$ROOT/LICENSE" "$DATA_DIR/LICENSE"
printf '%s\n' "0.1.0-dev" > "$DATA_DIR/VERSION"
chmod 755 "$DATA_DIR/bin/studio-fileio" "$DATA_DIR/bin/studio-doctor"

file_url="file://$DATA_DIR/qml/StudioFallback.qml"
[ -f "$PROVIDER" ] || printf '{"version":1,"tabs":[]}\n' > "$PROVIDER"
tmp="$PROVIDER.tmp.$$"
jq --arg file "$file_url" '
    .version = 1
    | .tabs = (((.tabs // []) | map(select(.key != "studio"))) + [{
        id: "Studio", key: "studio", name: "Studio", icon: "󰏘", file: $file
    }])
' "$PROVIDER" > "$tmp"
mv -f "$tmp" "$PROVIDER"

echo "Installed to $DATA_DIR"
echo "Registered provider entry in $PROVIDER"
SERPANTINUM_DIR="$SHELL_ROOT" "$DATA_DIR/bin/studio-doctor"
