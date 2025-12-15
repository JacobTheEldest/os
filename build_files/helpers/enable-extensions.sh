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
    # Format as a GVariant array of strings
    printf -v joined "'%s', " "${uuids[@]}"
    # remove trailing comma+space
    joined="[${joined%, } ]"
    # Build array in gsettings/dconf textual form
    arr=$(printf "[%s]" "$(printf \"\""${uuids[@]}"\"\" | sed -e "s/\"/\\\"/g")")
    # Simpler: write as ['uuid1','uuid2'] style
    printf -v garr "[%s]" "$(IFS=, ; echo "'${uuids[*]//'/'',''}'")"
    # Fallback: create a literal array using python to JSON-encode? Avoid dependencies.
    # We'll write a simple list representation for dconf load
    echo "[org/gnome/shell]" > "$OUT_FILE"
    printf "enabled-extensions=%s\n" "$(printf "['%s']" "${uuids[0]}")" >> "$OUT_FILE"
    if [ ${#uuids[@]} -gt 1 ]; then
        # append others (best-effort; dconf expects an 'as' array literal)
        rest=""
        for ((i=1;i<${#uuids[@]};i++)); do
            rest+=",'${uuids[i]}'"
        done
        # rewrite line
        sed -i "s/enabled-extensions=\(.*\)/enabled-extensions=\1${rest//\/}/" "$OUT_FILE" || true
    fi
fi

echo "Wrote $OUT_FILE"

echo "Running dconf update"
dconf update || true

echo "enable-extensions: done"
