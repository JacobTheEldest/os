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
    # Before sourcing the helper, copy any submodule-provided extension sources
    # from the build context into the system extensions directory so the helper
    # can prefer local sources over network fallbacks.
    for candidate in "/ctx/system_files/shared/usr/share/gnome-shell/extensions" "/ctx/usr/share/gnome-shell/extensions" "/ctx/system_files/shared/extensions"; do
        echo "Checking candidate path (pre-source): $candidate"
        if [ -d "$candidate" ]; then
            echo "Contents of $candidate:" 
            ls -la "$candidate" || true
            echo "Copying submodule extension sources from $candidate -> /usr/share/gnome-shell/extensions"
            mkdir -p /usr/share/gnome-shell/extensions
            cp -a "$candidate"/* /usr/share/gnome-shell/extensions/ || true
        else
            echo "Candidate $candidate does not exist (pre-source)"
        fi
    done
    # shellcheck source=/dev/null
    . "/ctx/gnome-extensions.sh"

    # Attempt to fetch extension zips into /ctx/extensions if a downloader helper exists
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

# If any gschema overrides are provided in /ctx/dconf-overrides, install them
# into the system schemas directory and compile schemas so defaults are available
# to new users.
if ls /ctx/dconf-overrides/*.gschema.xml >/dev/null 2>&1; then
    echo "Installing gschema overrides from /ctx/dconf-overrides"
    mkdir -p /usr/share/glib-2.0/schemas
    for f in /ctx/dconf-overrides/*.gschema.xml; do
        echo "Copying $f -> /usr/share/glib-2.0/schemas/"
        cp -f "$f" /usr/share/glib-2.0/schemas/ || true
    done
    if command -v glib-compile-schemas >/dev/null 2>&1; then
        echo "Compiling GLib schemas"
        glib-compile-schemas /usr/share/glib-2.0/schemas || true
    else
        echo "glib-compile-schemas not found; skipping compile"
    fi
    # Ensure dconf picks up any defaults written by schema
    dconf update || true
fi

# If a build script for gnome extensions exists, run it. This expects submodules
# to be present under `system_files/shared/usr/share/gnome-shell/extensions/` and
# will build sources now that they have been copied into `/usr/share/gnome-shell/extensions/`.
if [ -f "/ctx/build_files/build-gnome-extensions.sh" ]; then
    echo "Running GNOME extension build helper"
    chmod +x "/ctx/build_files/build-gnome-extensions.sh"
    # shellcheck source=/dev/null
    . "/ctx/build_files/build-gnome-extensions.sh"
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
