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
    if [[ "$zip_url" == file://* ]]; then
        local path="${zip_url#file://}"
        cp "$path" "$tmpdir/extension.zip"
    else
        curl -fsSL "$zip_url" -o "$tmpdir/extension.zip"
    fi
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
    # Prefer a local zip placed in build_files/extensions/ (available at /ctx/extensions inside build).
    local local_zip="/ctx/extensions/tiling-assistant.zip"
    local local_dir="/ctx/extensions/tiling-assistant"
    local uuid="tiling-assistant@github.com"

    # If an installation already exists in the system extensions dir, skip.
    if [ -d "$EXT_DIR/$uuid" ]; then
        echo "$uuid already present in $EXT_DIR; skipping install"
        return 0
    fi

    if [ -f "$local_zip" ]; then
        install_extension_from_zip "file://$local_zip" "$uuid"
        return
    fi

    if [ -d "$local_dir" ]; then
        install_extension_local "$local_dir" "$uuid"
        return
    fi

    # Fallback: attempt to download the repository master zip from GitHub (best-effort)
    local gh_zip="https://github.com/Leleat/tiling-assistant/archive/refs/heads/master.zip"
    echo "No local tiling-assistant found; attempting GitHub fallback: $gh_zip"
    install_extension_from_zip "$gh_zip" "$uuid" || echo "tiling-assistant install failed (fallback)"
}

echo "gnome-extensions helper loaded"
