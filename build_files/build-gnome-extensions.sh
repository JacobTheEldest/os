#!/usr/bin/env bash
set -euo pipefail

echo "::group:: Build GNOME Shell extensions"

# Install build deps (non-destructive; removed at end)
sudo dnf5 -y install glib2-devel meson sassc cmake dbus-devel nodejs npm unzip make gcc-c++ rpm-build || dnf install -y glib2-devel meson sassc cmake dbus-devel nodejs npm unzip make gcc-c++ rpm-build || true

EXT_BASE="/usr/share/gnome-shell/extensions"

if [ ! -d "$EXT_BASE" ]; then
    echo "No $EXT_BASE present; nothing to build"
    echo "::endgroup::"
    exit 0
fi

for ext in "$EXT_BASE"/*; do
    [ -d "$ext" ] || continue
    echo "Processing extension: $ext"

    # If meson build present
    if [ -f "$ext/meson.build" ]; then
        echo "Building meson extension: $ext"
        meson setup --prefix=/usr "$ext" "$ext/_build" || true
        meson install -C "$ext/_build" --skip-subprojects || true
    fi

    # If Makefile present (common pattern for simple extensions)
    if [ -f "$ext/Makefile" ]; then
        echo "Running make in $ext"
        make -C "$ext" || true
        # Some extensions package a zip into build/ ; try to unpack if present
        if ls "$ext/build"/*.{zip,tgz} >/dev/null 2>&1; then
            for pkg in "$ext/build"/*.{zip,tgz}; do
                [ -f "$pkg" ] || continue
                case "$pkg" in
                    *.zip) unzip -o "$pkg" -d "$ext" || true ;;
                    *.tgz|*.tar.gz) tar -xzf "$pkg" -C "$ext" || true ;;
                esac
            done
            rm -rf "$ext/build"
        fi
    fi

    # If Node-based extension with package.json
    if [ -f "$ext/package.json" ]; then
        echo "Detected Node-based extension at $ext; running npm build if available"
        (cd "$ext" && npm ci --no-audit --no-fund) || true
        (cd "$ext" && npm run build:dist --if-present) || true
        # Try to locate any built zip in dist/ or release artifacts
        if ls "$ext"/dist/*.{zip,tgz} >/dev/null 2>&1; then
            for pkg in "$ext"/dist/*.{zip,tgz}; do
                [ -f "$pkg" ] || continue
                case "$pkg" in
                    *.zip) unzip -o "$pkg" -d "$ext" || true ;;
                    *.tgz|*.tar.gz) tar -xzf "$pkg" -C "$ext" || true ;;
                esac
            done
        fi
    fi

    # Compile any schemas that the extension ships
    if [ -d "$ext/schemas" ]; then
        echo "Compiling schemas for $ext"
        glib-compile-schemas --strict "$ext/schemas" || true
    fi
done

# Rebuild global compiled schemas
if [ -d "/usr/share/glib-2.0/schemas" ]; then
    rm -f /usr/share/glib-2.0/schemas/gschemas.compiled || true
    glib-compile-schemas /usr/share/glib-2.0/schemas || true
fi

# Cleanup build deps to keep the image small
sudo dnf5 -y remove glib2-devel meson sassc cmake dbus-devel nodejs npm unzip make gcc-c++ || dnf remove -y glib2-devel meson sassc cmake dbus-devel nodejs npm unzip make gcc-c++ || true

echo "::endgroup::"
