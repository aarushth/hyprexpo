#!/usr/bin/env bash
set -euo pipefail

# Build the plugin and start a nested Hyprland, in a window inside your current
# session, that loads it. Uses scripts/nested.lua as its config.
#
# Usage:
#   ./scripts/run-nested.sh              # build, then launch
#   ./scripts/run-nested.sh --no-build   # launch with the existing build
#
# The nested Hyprland must be the exact build the plugin was compiled against,
# so run this from `nix develop` (or wherever `Hyprland` matches the headers
# pkg-config finds).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
export HYPREXPO_DEV_SO="${HYPREXPO_DEV_SO:-${XDG_CACHE_HOME:-$HOME/.cache}/hyprexpo/hyprexpo.so}"

if [[ "${1:-}" != "--no-build" ]]; then
  mkdir -p "$(dirname "$HYPREXPO_DEV_SO")"
  echo "[run-nested] building $HYPREXPO_DEV_SO"
  make -C "$REPO_ROOT" all TARGET="$HYPREXPO_DEV_SO"
fi

[[ -f "$HYPREXPO_DEV_SO" ]] || { echo "[run-nested] no build at $HYPREXPO_DEV_SO" >&2; exit 1; }
[[ -n "${WAYLAND_DISPLAY:-}" ]] || { echo "[run-nested] run this from inside a Wayland session" >&2; exit 1; }

echo "[run-nested] launching nested Hyprland (F10 toggles the overview, ALT+SHIFT+E exits)"
exec Hyprland -c "$SCRIPT_DIR/nested.lua"
