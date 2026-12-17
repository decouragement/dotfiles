#!/usr/bin/env bash

set -uo pipefail

echo "=== Weekly cleanup: $(date) ==="

# Корзина
trash="${XDG_DATA_HOME:-$HOME/.local/share}/Trash"

for dir in "$trash/files" "$trash/info"; do
    if [[ -d "$dir" && ! -L "$dir" ]]; then
        find "$dir" -mindepth 1 -delete \
            || echo "[WARN] Trash cleanup failed"
    fi
done

echo "[OK] Trash cleanup finished"

# Старые миниатюры
if [[ -d "$HOME/.cache/thumbnails" ]]; then
    find "$HOME/.cache/thumbnails" \
        -type f -mtime +7 -delete \
        || echo "[WARN] Thumbnail cleanup failed"
fi

# Кеш Python
if python -m pip --version >/dev/null 2>&1; then
    python -m pip cache purge \
        || echo "[WARN] Pip cleanup failed"
fi

echo "=== Cleanup completed ==="
