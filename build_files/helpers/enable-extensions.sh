#!/usr/bin/env bash
set -euo pipefail

# Generate /etc/dconf/db/local.d/00-extensions with enabled-extensions based on
# installed extensions under /usr/share/gnome-shell/extensions.

EXT_DIR="/usr/share/gnome-shell/extensions"
OUT_FILE="/etc/dconf/db/local.d/00-extensions"

echo "Detecting installed GNOME Shell extensions in $EXT_DIR"
uuids=()
if [ -d "$EXT_DIR" ]; then
    for d in "$EXT_DIR"/*; do
        [ -d "$d" ] || continue
        name=$(basename "$d")
        # Heuristic: consider directories with tiling/gtile/tiling-assistant/v-shell
        if echo "$name" | grep -Ei 'tiling|gtile|v-shell|tiling-assistant|dash-to-panel|dash-to-dock' >/dev/null; then
            uuids+=("$name")
        fi
    done
fi

echo "Found extension UUIDs: ${uuids[*]:-<none>}"

# Write dconf file
mkdir -p "$(dirname "$OUT_FILE")"
cat > "$OUT_FILE" <<EOF
[org/gnome/shell]
enabled-extensions=@as []
EOF

if [ ${#uuids[@]} -gt 0 ]; then
    # Build a simple GVariant array literal like: ['uuid1','uuid2']
    arr="["
    for u in "${uuids[@]}"; do
        arr+="'${u}',"
    done
    # remove trailing comma and close array
    arr="${arr%,}]"

    # Write the dconf file with the discovered enabled-extensions
    cat > "$OUT_FILE" <<EOF
[org/gnome/shell]
enabled-extensions=$arr
EOF
fi

echo "Wrote $OUT_FILE"

echo "Running dconf update"
dconf update || true

echo "enable-extensions: done"
