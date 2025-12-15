#!/usr/bin/env bash
set -euo pipefail

# Wrapper around the canonical /ctx/build.sh that allows adding post-build steps
# without editing the upstream-provided build.sh directly.

echo "Running original build script: /ctx/build.sh"
/ctx/build.sh

echo "Running post-build customization tasks"
# Source gnome-extensions helper if present
if [ -f "/ctx/gnome-extensions.sh" ]; then
    # shellcheck source=/dev/null
    . "/ctx/gnome-extensions.sh"

    # Install extensions: only enable tiling-shell by default; keep others commented
    # install_gtile   # gTile (commented)
    # install_v_shell # v-shell (commented)
    install_tiling_shell || true
fi

echo "Post-build tasks complete"
