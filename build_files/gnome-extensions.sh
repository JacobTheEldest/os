#!/usr/bin/env bash
set -euo pipefail

# Helper functions to install GNOME Shell extensions system-wide.
# Supports installing from a zip url or from a local directory (for pre-downloaded extension folders).

EXT_DIR="/usr/share/gnome-shell/extensions"

ensure_ext_dir() {
    mkdir -p "$EXT_DIR"
}

# install_extension_from_zip <zip_url> <extension-uuid>
install_extension_from_zip() {
    local zip_url="$1"
    local uuid="$2"

    ensure_ext_dir
    echo "Installing extension $uuid from $zip_url"
    tmpdir=$(mktemp -d)
    trap 'rm -rf "$tmpdir"' RETURN
    curl -fsSL "$zip_url" -o "$tmpdir/extension.zip"
    unzip -q "$tmpdir/extension.zip" -d "$tmpdir/unpack"
    # If archive contains a single directory, use it; otherwise use the unpack dir
    local srcdir
    entries=("$tmpdir/unpack"/*)
    if [ ${#entries[@]} -eq 1 ] && [ -d "${entries[0]}" ]; then
        srcdir="${entries[0]}"
    else
        srcdir="$tmpdir/unpack"
    fi
    rm -rf "$EXT_DIR/$uuid"
    mv "$srcdir" "$EXT_DIR/$uuid"
    chmod -R 755 "$EXT_DIR/$uuid"
    echo "Installed $uuid -> $EXT_DIR/$uuid"
}

# install_extension_local <source-dir> <extension-uuid>
install_extension_local() {
    local src="$1"
    local uuid="$2"
    ensure_ext_dir
    if [ ! -d "$src" ]; then
        echo "Local source $src not found; skipping $uuid"
        return 1
    fi
    rm -rf "$EXT_DIR/$uuid"
    cp -a "$src" "$EXT_DIR/$uuid"
    chmod -R 755 "$EXT_DIR/$uuid"
    echo "Installed local extension $uuid -> $EXT_DIR/$uuid"
}

# Remove an installed extension by UUID
remove_extension() {
    local uuid="$1"
    rm -rf "$EXT_DIR/$uuid"
    echo "Removed extension $uuid from $EXT_DIR"
}

# Per-extension convenience functions -- SUBSTITUTE download URLs when known.
install_gtile() {
    # Official extension page: https://extensions.gnome.org/extension/28/gtile/
    # Recommend installing from extensions.gnome.org or packaging the extension and providing a zip URL here.
    # Example (commented):
    # install_extension_from_zip "https://extensions.gnome.org/download-extension/gtile%40github.com.shell-extension.zip" "gtile@github.com"
    echo "install_gtile: placeholder (provide zip URL or local path)"
}

install_v_shell() {
    # Placeholder for v-shell
    echo "install_v_shell: placeholder (provide zip URL or local path)"
}

install_tiling_shell() {
    # Tiling assistant (tiling-assistant) page: https://extensions.gnome.org/extension/3733/tiling-assistant/
    # If you have a local copy, call: install_extension_local /ctx/extensions/tiling-assistant tiling-assistant@github.com
    # If you have a download zip URL, call: install_extension_from_zip "<zip-url>" "tiling-assistant@github.com"
    echo "install_tiling_shell: placeholder (provide zip URL or local path)"
}

echo "gnome-extensions helper loaded"
