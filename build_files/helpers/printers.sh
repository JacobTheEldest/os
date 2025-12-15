#!/usr/bin/env bash
set -euo pipefail

# CUPS / Printer helper
install_printers() {
    echo "Installing CUPS and printer helpers"
    dnf5 install -y cups || dnf install -y cups || true
    # Example: enable and start cups
    systemctl enable --now cups || true

    # Brother drivers or other vendor packages may need AUR/COPR or vendor RPMs
    echo "printers helper: installed cups (drivers may require vendor packages)"
}

echo "printers helper loaded"
