#!/usr/bin/env bash
set -euo pipefail

# Install dconf defaults for gTile and Dash-to-Panel so new users get the preferred settings.
# Writes into /etc/dconf/db/local.d/ and runs `dconf update`.

install_gtile_dconf() {
    cat > /etc/dconf/db/local.d/10-gtile <<'EOF'
[org/gnome/shell/extensions/gtile]
resize1='3x2 1:2 1:2'
resize2='3x2 1:2 3:2, 3x2 2:2 2:2'
resize3='3x2 3:2 3:2'
resize4='3x1 1:1 1:1, 3x1 1:1 2:1'
resize5='3x1 2:1 2:1, 3x1 1:1 3:1'
resize6='3x1 3:1 3:1, 3x1 2:1 3:1'
resize7='3x2 1:1 1:1'
resize8='3x2 1:1 3:1, 3x2 2:1 2:1'
resize9='3x2 3:1 3:1'
show-icon=false
theme='Default'
EOF
}

install_dash_to_panel_dconf() {
    cat > /etc/dconf/db/local.d/11-dash-to-panel <<'EOF'
[org/gnome/shell/extensions/dash-to-panel]
animate-appicon-hover-animation-extent={'RIPPLE': 4, 'PLANK': 4, 'SIMPLE': 1}
appicon-margin=4
appicon-padding=4
available-monitors=[0, 1]
hotkeys-overlay-combo='TEMPORARILY'
leftbox-padding=-1
panel-anchors='{"0":"MIDDLE","1":"MIDDLE"}'
panel-element-positions-monitors-sync=false
panel-lengths='{"0":100,"1":100}'
panel-positions='{"0":"LEFT","1":"BOTTOM"}'
panel-sizes='{"0":48,"1":48}'
primary-monitor=0
status-icon-padding=-1
tray-padding=-1
window-preview-title-position='TOP'
EOF
}

echo "Installing tiling & panel dconf defaults"
mkdir -p /etc/dconf/db
install_gtile_dconf
install_dash_to_panel_dconf

echo "Running dconf update"
dconf update || true

echo "Tiling and panel defaults installed"
