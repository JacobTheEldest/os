# sunshine
Install using official docs [https://docs.lizardbyte.dev/projects/sunshine/en/latest/about/usage.html#setup](https://docs.lizardbyte.dev/projects/sunshine/en/latest/about/usage.html#setup) 

Open ports with firewalld or gui application

Moonlight:

**TCP** 47984, 47989, 48010

**UDP** 5353, 47998, 47999, 48000, 48002, 48010

Sunshine:

**TCP** 47990

If sunshine causes black screen or crashin on logon to the desktop environment, try making it wait until the graphical-session is done

[https://www.reddit.com/r/archlinux/comments/y1qp97/kde\_wayland\_break/](https://www.reddit.com/r/archlinux/comments/y1qp97/kde_wayland_break/)

Add `After=graphical-session.target` to the `[Unit]` section of the systemd unit file.

Probably located at `~/.config/systemd/user/sunshine.service`

Then reload and enable/start the sunshine service

```text-plain
systemctl --user daemon-reload
systemctl --user enable --now sunshine
```