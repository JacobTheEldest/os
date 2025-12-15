#!/usr/bin/env bash
set -euo pipefail

# Ansible helper: install ansible and provide vault usage notes (no secrets committed)
install_ansible() {
    echo "Installing ansible and dependencies"
    dnf5 install -y ansible || dnf install -y ansible || true
}

echo "ansible helper loaded"
