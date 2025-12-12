# code-server
```text-plain
yay -S code-server

systemctl --user enable --now code-server
# located in /usr/lib/systemd/user/

# enable start of user services at boot rather than user login
loginctl enable-linger xXusernameXx
```