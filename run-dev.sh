#!/usr/bin/env bash
# Launch Serpantinum Studio as a standalone development application.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHELL_ROOT="${SERPANTINUM_DIR:-$HOME/.local/share/serpantinum/src}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/serpantinum"
STATE_BASE="${XDG_STATE_HOME:-$HOME/.local/state}/serpantinum-studio"
DEV_STATE="$STATE_BASE/dev"
LIVE=0
RESET=0
SHOT=""
AUTOCLOSE=""

usage() {
    cat <<'EOF'
Usage: ./run-dev.sh [--live] [--reset] [--shot FILE] [--auto-close SECONDS]

  default       launch against a safe copy of the installed settings
  --live        target the real settings.json (explicit, transaction-protected)
  --reset       remove the development state before launching
  --shot FILE   save a screenshot and exit (development testing)
  --auto-close  close after N seconds (development testing)

Environment:
  SERPANTINUM_DIR   Serpantinum source root (default: ~/.local/share/serpantinum/src)
  QUICKSHELL        quickshell binary (default: quickshell on PATH)
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --live) LIVE=1; shift ;;
        --reset) RESET=1; shift ;;
        --shot) SHOT="${2:-}"; shift 2 ;;
        --auto-close) AUTOCLOSE="${2:-}"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "run-dev: unknown argument: $1" >&2; usage >&2; exit 2 ;;
    esac
done

QUICKSHELL_BIN="${QUICKSHELL:-$(command -v quickshell || true)}"
[ -n "$QUICKSHELL_BIN" ] && [ -x "$QUICKSHELL_BIN" ] || {
    echo "run-dev: quickshell not found. Install Quickshell or set QUICKSHELL=/path/to/quickshell." >&2
    exit 3
}
[ -f "$ROOT/standalone/shell.qml" ] || { echo "run-dev: standalone/shell.qml missing" >&2; exit 4; }
[ -f "$SHELL_ROOT/version.txt" ] || {
    echo "run-dev: Serpantinum source not found at $SHELL_ROOT" >&2
    echo "Set SERPANTINUM_DIR to the installed source directory." >&2
    exit 5
}

if [ "$RESET" -eq 1 ]; then
    rm -rf "$DEV_STATE"
fi
mkdir -p "$DEV_STATE/config/serpantinum" "$DEV_STATE/data" "$DEV_STATE/state"

if [ "$LIVE" -eq 1 ]; then
    SETTINGS="$CONFIG_DIR/settings.json"
    DEV_COPY=0
    echo "run-dev: LIVE mode — changes target $SETTINGS" >&2
    [ -f "$SETTINGS" ] || { echo "run-dev: $SETTINGS does not exist" >&2; exit 6; }
else
    SETTINGS="$DEV_STATE/settings.json"
    DEV_COPY=1
    if [ -f "$CONFIG_DIR/settings.json" ]; then
        cp "$CONFIG_DIR/settings.json" "$SETTINGS"
    else
        cp "$ROOT/tests/fixtures/settings/base.json" "$SETTINGS"
    fi
    echo "run-dev: safe copy at $SETTINGS (installed settings untouched)" >&2
fi

export QS_SETTINGS="$SETTINGS"
export XDG_CONFIG_HOME="$DEV_STATE/config"
export XDG_DATA_HOME="$DEV_STATE/data"
export XDG_STATE_HOME="$DEV_STATE/state"
export SERPANTINUM_DIR="$SHELL_ROOT"
export STUDIO_ROOT="$ROOT"
export STUDIO_DEV_COPY="$DEV_COPY"
export STUDIO_STANDALONE=1
[ -n "$SHOT" ] && export STUDIO_SHOT="$SHOT"
[ -n "$AUTOCLOSE" ] && export STUDIO_AUTOCLOSE="$AUTOCLOSE"

exec "$QUICKSHELL_BIN" -p "$ROOT/standalone/shell.qml"
