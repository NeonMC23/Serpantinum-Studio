#!/usr/bin/env bash
# Build a deterministic release tarball containing only runtime and user-facing files.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo "0.1.0-dev")"
OUT="$ROOT/dist"
NAME="serpantinum-studio-$VERSION"
mkdir -p "$OUT"
rm -f "$OUT/$NAME.tar.gz" "$OUT/$NAME.tar.gz.sha256"

cd "$ROOT"
tar --sort=name --mtime='UTC 2026-01-01' --owner=0 --group=0 --numeric-owner \
    --transform "s,^,$NAME/," \
    --exclude='*.tmp' --exclude='.git' \
    -czf "$OUT/$NAME.tar.gz" \
    qml bin share install.sh uninstall.sh README.md LICENSE AGENTS.md docs/user upstream

( cd "$OUT" && sha256sum "$NAME.tar.gz" > "$NAME.tar.gz.sha256" )
echo "Built $OUT/$NAME.tar.gz"
cat "$OUT/$NAME.tar.gz.sha256"
