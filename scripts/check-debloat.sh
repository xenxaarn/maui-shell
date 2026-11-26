#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PREFIX="${PREFIX:-/usr}"
BIN="${1:-$PREFIX/bin/cask}"

fail=0

check_ldd() {
    local file="$1"
    if [ ! -e "$file" ]; then
        echo "MISSING: $file"
        fail=1
        return
    fi
    local hits
    hits="$(ldd "$file" | grep -iE 'MauiKit(Calendar|FileBrowsing)|KPim6Akonadi|KF6CalendarCore' || true)"
    if [ -n "$hits" ]; then
        echo "FAIL: $file links an app-suite library:"
        echo "$hits"
        fail=1
    fi
}

check_ldd "$BIN"
while IFS= read -r plugin; do
    check_ldd "$plugin"
done < <(find "$PREFIX" -name 'libCaskCorePlugin.so' 2>/dev/null)

if [ -e "$BIN" ] && strings "$BIN" | grep -q 'CalendarItem'; then
    echo "FAIL: CalendarItem is still embedded in $BIN"
    fail=1
fi

if grep -rqE 'import org\.mauikit\.(calendar|filebrowsing)' "$REPO_ROOT/src/qml" 2>/dev/null; then
    echo "FAIL: QML still imports an app-suite module"
    fail=1
fi

if [ "$fail" -eq 0 ]; then
    echo "OK: no app-suite dependencies found"
fi

exit "$fail"
