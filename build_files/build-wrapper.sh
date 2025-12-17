#!/usr/bin/env bash
set -euo pipefail

# Wrapper around the canonical /ctx/build.sh that allows adding post-build steps
# without editing the upstream-provided build.sh directly.

echo "Running original build script: /ctx/build.sh"
/ctx/build.sh

echo "Running post-build customization tasks"
# Set up Flatpak and Flathub remote so optional Flatpak installs can be performed
if command -v flatpak >/dev/null 2>&1; then
    echo "Flatpak already installed"
else
    echo "Installing flatpak"
    dnf5 install -y flatpak || dnf install -y flatpak || true
fi

if flatpak remote-list | grep -q flathub; then
    echo "Flathub remote already present"
else
    echo "Adding Flathub remote"
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo || true
fi

# Install core packages (syncthing, chezmoi)
echo "Installing core packages: syncthing, chezmoi"
dnf5 install -y syncthing chezmoi unzip || dnf install -y syncthing chezmoi unzip || true

# Apply tiling and panel defaults (dconf) from local helpers
if [ -f "/ctx/helpers/tiling-panel.sh" ]; then
    echo "Running tiling & panel helper"
    # shellcheck source=/dev/null
    . "/ctx/helpers/tiling-panel.sh"
fi

# Source gnome-extensions helper if present
if [ -f "/ctx/gnome-extensions.sh" ]; then
    # shellcheck source=/dev/null
    . "/ctx/gnome-extensions.sh"

    # Install extensions: only enable tiling-shell by default; keep others commented
    # install_gtile   # gTile (commented)
    # install_v_shell # v-shell (commented)
    install_tiling_shell || true

    # Generate dconf enabled-extensions if helper present
    if [ -f "/ctx/helpers/enable-extensions.sh" ]; then
        # shellcheck source=/dev/null
        . "/ctx/helpers/enable-extensions.sh"
    fi
fi

# Non-destructive helpers to run by default
if [ -f "/ctx/helpers/printers.sh" ]; then
    # shellcheck source=/dev/null
    . "/ctx/helpers/printers.sh"
    install_printers || true
fi

if [ -f "/ctx/helpers/networking.sh" ]; then
    # shellcheck source=/dev/null
    . "/ctx/helpers/networking.sh"
    install_autofs || true
fi

# Optional helpers (commented by default)
# . "/ctx/helpers/code-server.sh" && install_code_server || true
# . "/ctx/install-apps.sh" && install_appimage "Obsidian" "https://obsidian.md/download?platform=linux" || true
# . "/ctx/helpers/sunshine.sh" && install_sunshine || true
# . "/ctx/helpers/monitor-switch.sh" && install_monitor_tools || true
# . "/ctx/helpers/ansible.sh" && install_ansible || true

echo "Post-build tasks complete"
