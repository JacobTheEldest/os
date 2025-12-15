#!/usr/bin/env bash
set -euo pipefail

# Networking helpers: Windscribe/WireGuard, AutoFS setup skeletons

install_windscribe_wireguard() {
    echo "windscribe/wireguard helper: placeholder"
    # Example: install wireguard-tools
    dnf5 install -y wireguard-tools || dnf install -y wireguard-tools || true

    # Windscribe-specific: rely on user-provided credentials; do not embed secrets here.
}

install_autofs() {
    echo "Installing autofs"
    dnf5 install -y autofs || dnf install -y autofs || true
    systemctl enable --now autofs || true
}

echo "networking helper loaded"
