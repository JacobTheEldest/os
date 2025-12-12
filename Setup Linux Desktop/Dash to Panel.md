# Dash to Panel
*   Position
    *   Order and positions on monitor:
        *   Uncheck “Apply changes to all monitors”
        *   Set Panel to left on ultrawide monitor, and widen panel
        *   Set Panel to bottom on portrait monitor
*   Style
    *    App Icon Margin
        *   4

dconf
-----

1.  Create a  dconf dump file for settings \[or see below\]
    1.   `dconf dump /org/gnome/shell/extensions/dash-to-panel/ > /tmp/dash-to-panel`
2.  Load the dump file into dconf
    1.  `dconf load /org/gnome/shell/extensions/dash-to-panel/ < /tmp/dash-to-panel`

**/tmp/dash-to-panel**

```text-plain
[/]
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
```