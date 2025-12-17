#!/usr/bin/env bash
set -euo pipefail

# Helper to install AppImage-based apps into /opt and create a desktop entry.
# Usage: install_appimage <app-name> <download-url> [icon-url]

INSTALL_DIR="/opt"
DESKTOP_DIR="/usr/share/applications"

install_appimage() {
    local name="$1"
    local url="$2"
    local icon_url="${3-}"

    mkdir -p "$INSTALL_DIR/$name"
    tmpfile=$(mktemp)
    trap 'rm -f "$tmpfile"' RETURN
    echo "Downloading AppImage for $name from $url"
    curl -fsSL "$url" -o "$INSTALL_DIR/$name/$name.AppImage"
    chmod +x "$INSTALL_DIR/$name/$name.AppImage"

    # Fetch icon if provided
    if [ -n "$icon_url" ]; then
        curl -fsSL "$icon_url" -o "$INSTALL_DIR/$name/$name.png" || true
    fi

    # Create desktop file
    cat > "$DESKTOP_DIR/$name.desktop" <<EOF
[Desktop Entry]
Name=$name
Exec=$INSTALL_DIR/$name/$name.AppImage
Icon=$INSTALL_DIR/$name/$name.png
Type=Application
Categories=Utility;
EOF
    echo "Installed AppImage $name and desktop file $DESKTOP_DIR/$name.desktop"
}

echo "install-apps helper loaded"

# Example usage (commented):
# install_appimage "Obsidian" "https://obsidian.md/download?platform=linux" "https://obsidian.md/icons/obsidian.png"
# install_appimage "Helium" "https://example.org/helium.AppImage"
