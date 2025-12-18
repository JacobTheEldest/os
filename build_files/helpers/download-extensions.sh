#!/usr/bin/env bash
set -euo pipefail

# Simple extension zip downloader
# Reads a registry file at /ctx/extensions/extensions.list with lines of the form:
# <uuid>|<slug>|<source>
# where <source> can be:
#   - "github:owner/repo" to download the repository archive (master branch)
#   - "url:https://..." to download directly from a URL
# If a local zip already exists at /ctx/extensions/<slug>.zip, it will be skipped.

EXT_DIR="${EXT_DIR:-/ctx/extensions}"
REGISTRY="$EXT_DIR/extensions.list"

mkdir -p "$EXT_DIR"

if [ ! -f "$REGISTRY" ]; then
    echo "No extensions registry found at $REGISTRY; create it to enable automatic downloads"
    echo "Sample format (uuid|slug|source):"
    echo "tiling-assistant@github.com|tiling-assistant|github:Leleat/tiling-assistant"
    exit 0
fi

echo "Reading extension registry: $REGISTRY"
while IFS='|' read -r uuid slug source; do
    # Skip empty or comment lines
    [[ -z "$uuid" ]] && continue
    case "$uuid" in \#* ) continue ;; esac

    out="$EXT_DIR/${slug}.zip"
    if [ -f "$out" ]; then
        echo "Local zip exists for $slug -> $out (skipping)"
        continue
    fi

    echo "Processing extension: uuid=$uuid slug=$slug source=$source"
    if [[ "$source" == github:* ]]; then
        repo=${source#github:}
        url="https://github.com/${repo}/archive/refs/heads/master.zip"
        echo "Downloading GitHub archive for $repo -> $out"
        curl -fsSL "$url" -o "$out" || { echo "Download failed for $url"; rm -f "$out"; continue; }
        echo "Saved $out"
    elif [[ "$source" == url:* ]]; then
        url=${source#url:}
        echo "Downloading direct URL $url -> $out"
        curl -fsSL "$url" -o "$out" || { echo "Download failed for $url"; rm -f "$out"; continue; }
        echo "Saved $out"
    else
        echo "Unknown source type for $slug: $source (skipping)"
    fi
done < "$REGISTRY"

echo "Extension download step complete"
