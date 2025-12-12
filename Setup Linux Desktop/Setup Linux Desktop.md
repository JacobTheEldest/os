[[Gnome]]

# Install Apps

> [!important]
> Speed up compilation of AUR packages by setting the number of processors to use and skipping compression since the files will be stored locally. Edit the configuration file for makepkg
>
> `nano /etc/makepkg.conf`
>
> ```shell
> MAKEFLAGS="-j$(nproc)
> PKGEXT='.pkg.tar'
> ```

- AUR
	- google-chrome
	- autofs
	- visual-studio-code-bin
	- brother-mfc-l2750dw
	- logiops
- Official Repo
	- VLC
	- qbittorent
	- baobab
		- cli-base: ncdu
	- dconf-editor
	- gnome-tweaks
	- gnome-remote-desktop
	- firefox

```shell
yay -Syu --noconfirm google-chrome visual-studio-code-bin brother-mfc-l2750dw logiops dconf-editor gnome-remote-desktop gnome-tweaks vlc qbittorrent baobab ncdu firefox # autofs 
```

## Chrome PWA
- Vikunja
	- [https://tasks.jacobsteward.me](https://tasks.jacobsteward.me) 
- Frigate
	- https://frigatenvr.jacobsteward.me
- Messages
	- [https://messages.android.com](https://messages.android.com)
- Chat
	- [https://chat.google.com](https://chat.google.com)
- Google Meet
	- [https://duo.google.com](https://duo.google.com)

## File Manager
Replace nautilus with thunar

```shell
yay -S --noconfirm thunar gvfs catfish tumbler thunar-volman thunar-archive-plugin file-roller thunar-media-tags-plugin
```

## Fusion 360
Use wine [(instructions)](https://github.com/cryinkfly/Autodesk-Fusion-360-for-Linux)

-or-

Use vmware [(instructions)](https://github.com/mwiercinski/fusion360-linux-vmware/)

```shell
yay -S vmware-workstation linux-headers
sudo modprode -a vmw_vmci vmmon
systemctl enable --now vmware-networks.path # optional - allow network access for VM
systemctl enable --now vmware-networks.path # optional - allow connecting USB devices to VM
```

# Settings and Gnome Setup

## Enable Passwordless Sudo
- Edit `/etc/sudoers.d/10-installer` to contain `%wheel ALL=(ALL:ALL) NOPASSWD: ALL`
- `echo "%wheel ALL=(ALL:ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/10-installer`

## Settings
- Network
	- VPN Setup
		- OpenVPN
		- WireGuard
	- Windscribe VPN
		- [\[protected\]](Setup%20Linux%20Desktop/Windscribe%20-%20Wireguard.md)
- Appearance
	- Style: Dark
		- `gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'`
	- Background
- Notifications
	- Disable 'Power' (stops popups for mouse battery)
		- `gsettings set /org/gnome/desktop/notifications/application/gnome-power-panel/ enable false`
- Multitasking
	- Hot Corner: Disable
		- `gsettings set org.gnome.desktop.interface enable-hot-corners false`
	- Workspaces on Primary Display only
		- `gsettings set org.gnome.shell.overrides workspaces-only-on-primary true`
	- Switch applications from current workspace only
		- `gsettings set org.gnome.shell.app-switcher current-workspace-only true`
- Privacy
	- Screen Lock
		- Automatic Screen Lock: Disable
		- `gsettings set org.gnome.desktop.screensaver lock-enabled false`
- Online Accounts
	- `pacman -S --noconfirm gvfs-google gvfs-gphoto2 gvfs-nfs gvfs-smb`
		- Google (for Google Drive)
			- `pacman -S --noconfirm gvfs-google`
		- Nextcloud
			- `pacman -S --noconfirm gvfs-google`
- Power
	- Screen Blank
		- `gsettings set org.gnome.desktop.session idle-delay uint32 300`
			- change `300` to `0` to disable screen blanking
	- Sleep Timeout
		- `gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type ‘suspend’`
			- replace `suspend` with `nothing` to disable sleep
		- `gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-timeout 1200`
		- `gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-battery-type ‘suspend’`
			- replace `suspend` with `nothing` to disable sleep
		- `gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-battery-timeout 1200`
	- Power Button: Do Nothing
		- `gsettings set org.gnome.settings-daemon.plugins.power power-button-action 'nothing'`
- Displays
	- Fix monitor layout
- Keyboard Shortcuts
	- Create two empty custom bindings
		- `gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/', '/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/']"`
		- kgx: Ctrl + Alt + T
			- `gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ name 'Terminal'`
			- `gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ command 'kgx'`
			- `gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ binding '<Control><Alt>t'`
		- nautilus: Win + E
			- `gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ name 'File Explorer'`
			- `gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ command ‘nautilus’`
			- `gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ binding ‘<Super>e’`

## Change Monitor Settings
[https://github.com/jadahl/gnome-monitor-config/](https://github.com/jadahl/gnome-monitor-config/) 

```shell
yay -S --noconfirm meson
cd /tmp
git clone git@github.com:jadahl/gnome-monitor-config.git
cd gnome-monitor-config
meson build
cd build
meson compile
sudo cp -a src/gnome-monitor-config /usr/local/bin/
gnome-monitor-config --help
```

Logical monitor \[ 3440x1440+0+0 \], PRIMARY, scale = 1, transform = normal
 DP-2
Logical monitor \[ 1920x1080+3440+360 \], scale = 1, transform = right
 DP-1

```shell
gnome-monitor-config set -LpM DP-2 -t normal -m 3440x1440@59.999 -LM DP-1 -t right -m 1920x1080@60.000 -x 3440 -y 360
```

## Application Settings
### Gnome-terminal
- Preferences > Global > General > Theme variant: Dark
	- `gsettings set org.gnome.Terminal.Legacy.Settings theme-variant ‘dark’`

# Gnome Extensions
Install the following extensions to the gnome shell by installing the appropriate components and choosing the extensions from [https://extensions.gnome.org](https://extensions.gnome.org)

```shell
yay -S --noconfirm gnome-browser-connector
```

## Extensions

[Weeks Start on Monday Again… Site](https://extensions.gnome.org/extension/1720/weeks-start-on-monday-again/)

[Removable Drive Menu Site](https://extensions.gnome.org/extension/7/removable-drive-menu/)

[Caffeine](https://extensions.gnome.org/extension/517/caffeine/)

[Hot Edge](https://extensions.gnome.org/extension/4222/hot-edge/)

[Switch Workspaces on Active Monitor](https://extensions.gnome.org/extension/4586/switch-workspaces-on-active-monitor/)

[Tiling Assistant](https://extensions.gnome.org/extension/3733/tiling-assistant/)

### Tiling Assistant

> [!tip]
> - Open after tiling a window
> 	- On
> - Include apps from all workspaces
> 	- Off
>
> - Disable Tile Groups
> 	- Off
> - Raise Together
> 	- On
>
> - Gaps
> 	- 0 everywhere
>
> - Dynamic Keybinding Behavior
> 	- Tiling State
>
> - Focus Hint
> 	- Outline Animation
>
> - Animations
> 	- Tiling: Off
> 		- [Workaround for a bug that causes windows to not be repainted when interacted with. They appear frozen.](https://github.com/Leleat/Tiling-Assistant/issues/304)
>
> - Default Window Movement Mode
> 	- Edge Tiling

# Restore the Jacob User Ssh Key and Ssh Config File from the Fileshare Backup

```shell

sudo mount //10.0.1.210/fileshare /mnt -o username=jacob,password=PASSWORD,dom=WORKGROUP
cp -a /mnt/backup/jacob\ workstation\ windows/.ssh/ ~/
cd ~/.ssh
./perms.sh
sudo umount /mnt
```

# Add Aliases

```shell
echo alias ll="ls -alh" >> ~/.profile
```

# Git Setup

Add user info to git config

```shell
 git config --global user.email "jacobtheeldest@gmail.com"
 git config --global user.name "Jacob S. Steward"
```

# Mounts

Add network shares. 

View available NFS shares. `showmount -e nas`

- NAS
		- /srv/fileshare

> Note: systemd will convert fstab entries to native systemd units https://www.freedesktop.org/software/systemd/man/systemd.mount.html#fstab

```shell
echo 'nas:/srv/fileshare	/mnt/fileshare	nfs	defaults	0	0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
mount /mnt/fileshare
```

# Audio Setup
## Enable Switch-On-Connect
`pactl load-module module-switch-on-connect`

### Make the Module Persistent
`~/.config/autostart/pipewire-switch-on-connect.desktop`

```desktop
[Desktop Entry]
Name=Pipewire-Switch-on-Connect
GenericName=Pipewire Switch on Connect
Comment=Load pipewire Switch on Connect module
Exec=/usr/bin/pactl load-module module-switch-on-connect
Terminal=false
Type=Application
X-GNOME-Autostart-enabled=true
NoDisplay=true
```

## Set PulseAudio Default Sink (Doesn't work)
`pactl set-default-sink alsa_output.pci-0000_05_00.1.hdmi-stereo-extra4`

### Make the Module Persistent
`~/.config/autostart/pipewire-default-sink.desktop`

```desktop
[Desktop Entry]
Name=Pipewire-Default-Sink
GenericName=Pipewire Default Sink
Comment=Set pipewire default sink
Exec=/usr/bin/pactl set-default-sink alsa_output.pci-0000_05_00.1.hdmi-stereo-extra4
Terminal=false
Type=Application
X-GNOME-Autostart-enabled=true
NoDisplay=true
```

-or-

`~/.config/autostart/pipewire-switch-on-connect.desktop`

```desktop
[Desktop Entry]
Name=Pipewire-Config
GenericName=Pipewire Config
Comment=Load pipewire Switch on Connect module and set default sink
Exec=sh -c "/usr/bin/pactl load-module module-switch-on-connect; pactl set-default-sink alsa_output.pci-0000_05_00.1.hdmi-stereo-extra4"
Terminal=false
Type=Application
X-GNOME-Autostart-enabled=true
NoDisplay=true
```

## Set Device Priorities
https://pipewire.pages.freedesktop.org/wireplumber/daemon/configuration/conf_file.html
https://pipewire.pages.freedesktop.org/wireplumber/daemon/configuration/alsa.html

View list of sinks and see the device-numbers
- `wpctl status | grep Sinks -A4 -m1`

View name and priority of each sink
- `wpctl inspect [device-number] | grep -e node.name -e priority`

Specify priorities
`~/.config/wireplumber/wireplumber.conf.d/100-adjust-sink-priority.conf`

```json
monitor.alsa.rules = [
  {
      matches = [
          { "node.name" = "~alsa_output.pci-0000_05_00.1.hdmi-stereo" },
      ],
      actions = {
        update-props = {
          node.nick = "Right Monitor"
          priority.driver = 1050
          priority.session = 1050
        }
      }
  }
]
```

Reload wireplumber
`systemctl --user restart wireplumber`

# Logitech Mouse Setup

> [!tip]
> Full script at the bottom of this section

1. Install logiops unofficial driver from AUR
	1. `yay -S logiops --noconfirm`
2. Copy logitech/m720\_logid.cfg or from the bash repo to /etc/logid.cfg
	1. Refer to bash git repo ([https://gitea.jacobsteward.me/jacob/bash](https://gitea.jacobsteward.me/jacob/bash))
3. confirm that mouse is detected
	1. `sudo logid -v`
4. Enable the logid service
	1. `sudo systemctl enable --now logid`
5. Refresh at each wake from sleep by copying the m720/mouse file from the bash git repo to /lib/systemd/system-sleep/
6. \[Optional\] Invert thumbwheel scroll direction
	1. `sudo pacman -S solaar --noconfirm`
	2. `sudo solaar`
	3. find the mouse and look for "Thumb Wheel Invert"
7. \[Optional\] If logid randomly seems to stop working, restarting the service generally fixes this. You can set the service to restart itself every minute in the unit file at logitech/logid.service
	1. Overwrite the existing service
		1. `sudo cp logitech/logid.service /usr/lib/systemd/system/logid.service`
	2. or just copy the relevant lines under the `[service]` heading
		1. `RuntimeMaxsec=1min`
		2. `Restart=always`
	3. Then `sudo systemctl daemon-reload`

```shell
# DEPENDENCY: SSH keys must be set up for git access

yay -S logiops --noconfirm
mkdir ~/code
cd ~/code
git clone ssh://git@gitea.jacobsteward.me/jacob/bash
sudo  cp -a ~/code/bash/m720/logid.cfg /etc/logid.cfg

sudo mkdir /usr/lib/systemd/system/logid.service.d
echo "[Service]" | sudo tee /usr/lib/systemd/system/logid.service.d/periodic-restart.conf
echo "Restart=always" | sudo tee --append /usr/lib/systemd/system/logid.service.d/periodic-restart.conf
echo "RuntimeMaxSec=1min" | sudo tee --append /usr/lib/systemd/system/logid.service.d/periodic-restart.conf

sudo systemctl daemon-reload
sudo systemctl enable --now logid
```

[Setup gestures with the gTile gnome extension](Setup%20Linux%20Desktop/gTile.md)

# Remote Access Setup

## Firewalld
Disable entirely with
`sudo systemctl disable --now firewalld`

## System Settings

```shell
sudo systemctl enable --now sshd
```

```shell
systemctl --user enable --now gnome-remote-desktop
grdctl rdp enable
grdctl rdp set-credentials jacob Drummer1
grdctl rdp disable-view-only
grdctl vnc enable
grdctl vnc set-auth-method password
grdctl vnc set-password Drummer1
grdctl vnc disable-view-only
```

# Other Tips and Tricks
## Disable Screenshot Sound Effect
The screenshot tool sound effect is hardcoded as a "privacy feature" to alert the user if a piece of software is capturing stills of your screen.

An unofficial way to prevent the sound is to remove/rename the audio file that the tool plays.
`sudo mv /usr/share/sounds/freedesktop/stereo/camera-shutter.oga /usr/share/sounds/freedesktop/stereo/camera-shutter.oga.bak`
