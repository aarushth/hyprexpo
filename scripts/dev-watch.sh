#!/usr/bin/env bash
set -euo pipefail

# Rebuild the plugin whenever a source file changes, and restart a nested
# Hyprland (see scripts/run-nested.sh) with the new build. Needs inotifywait
# from inotify-tools.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
export HYPREXPO_DEV_SO="${HYPREXPO_DEV_SO:-${XDG_CACHE_HOME:-$HOME/.cache}/hyprexpo/hyprexpo.so}"

command -v inotifywait >/dev/null 2>&1 || { echo "[dev-watch] please install inotify-tools" >&2; exit 1; }

build() {
  mkdir -p "$(dirname "$HYPREXPO_DEV_SO")"
  echo "[dev-watch] building $HYPREXPO_DEV_SO"
  make -C "$REPO_ROOT" all TARGET="$HYPREXPO_DEV_SO" || { echo "[dev-watch] build failed"; return 1; }
}

launch_nested() {
  "$SCRIPT_DIR/run-nested.sh" --no-build &
  NESTED_PID=$!
}

stop_nested() {
  if [[ -n "${NESTED_PID:-}" ]] && kill -0 "$NESTED_PID" 2>/dev/null; then
    echo "[dev-watch] stopping nested ($NESTED_PID)"
    kill "$NESTED_PID" 2>/dev/null || true
    wait "$NESTED_PID" 2>/dev/null || true
  fi
}

trap stop_nested EXIT INT TERM
build
launch_nested

echo "[dev-watch] watching sources... (press Ctrl-C to stop)"
mapfile -t watch_paths < <(find "$REPO_ROOT" -maxdepth 1 -type f \( -name '*.cpp' -o -name '*.hpp' -o -name 'Makefile' \) | sort)

inotifywait -qm -e close_write,move,create,delete --format '%w%f' \
  "${watch_paths[@]}" "$SCRIPT_DIR/nested.lua" \
  | while read -r changed; do
      echo "[dev-watch] change detected: $changed"
      if build; then
        stop_nested
        launch_nested
      fi
    done
