
Install and setup `display_switch` according to instructions https://github.com/haimgel/display-switch

- install to `/usr/bin/display_switch`
- in the unit file be sure to set the correct binary location
- configure at `~/.config/display-switch/display-switch.ini`
- Must restart service to reload config `systemctl --user restart display-switch.service`

Tips
- Get monitor identifying string by just starting the tool and viewing the log upon switch of the USB device. You can use a unique substring of the identifying monitor id from the tool's log.
- Get the Input Source using the `ddcui` tool. Set the monitors to the desired inputs, then `View > Features` and `Actions > Rescan Feature Values`

Config File

```ini
usb_device = "05e3:0626"

[monitor1]
monitor_id = "CC2H273900967"
on_usb_connect = "DisplayPort1"

[monitor2]
monitor_id = "CC2H273400628"
on_usb_connect = "DisplayPort1"
on_usb_disconnect = 0x13

[monitor3]
monitor_id = "CC2H273900523"
on_usb_connect = "Hdmi1"
on_usb_disconnect = "DisplayPort1"
```
