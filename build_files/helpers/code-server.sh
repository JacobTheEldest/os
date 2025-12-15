#!/usr/bin/env bash
set -euo pipefail

# Install and configure code-server (example helper)
# This script installs code-server from the upstream releases and creates a simple systemd unit.

install_code_server() {
    echo "Installing code-server (placeholder)"
    # Example: use the official install script (commented for safety)
    # curl -fsSL https://code-server.dev/install.sh | sh

    # Or install via package if available in distro repos
    # dnf5 install -y code-server || dnf install -y code-server || true

    # Example systemd unit creation (user may want to customize auth)
    cat > /etc/systemd/system/code-server.service <<'EOF'
[Unit]
Description=code-server
After=network.target

[Service]
Type=simple
User=%u
ExecStart=/usr/bin/code-server --bind-addr 0.0.0.0:8080

[Install]
WantedBy=multi-user.target
EOF

    echo "code-server helper: installed placeholder unit at /etc/systemd/system/code-server.service"
}

echo "code-server helper loaded"
