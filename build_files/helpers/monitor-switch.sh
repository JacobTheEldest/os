#!/usr/bin/env bash
set -euo pipefail

# Monitor switch helper using gnome-monitor-config or xrandr commands
install_monitor_tools() {
    echo "Installing monitor tools (meson, gnome-monitor-config build placeholder)"
    dnf5 install -y meson ninja gcc-c++ pkgconfig || true
    # If gnome-monitor-config source is available in /ctx or online, build and install here.
}

apply_example_layout() {
    echo "Applying example monitor layout (placeholder)"
    # Example command from docs (replace with actual outputs):
    # gnome-monitor-config set -LpM DP-2 -t normal -m 3440x1440@59.999 -LM DP-1 -t right -m 1920x1080@60.000 -x 3440 -y 360
}

echo "monitor-switch helper loaded"
