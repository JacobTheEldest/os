# Printer Setup
Requires brother-mfc-l2750dw from AUR

```text-plain
yay -S brother-mfc-l2750dw --noconfirm
pacman -S cups
systemctl enable --now cups
```

1.  Install the AUR package
2.  Navigate to the cups management page
    1.  [http://localhost:631](http://localhost:631)
3.  Administration tab > Add a Printer
    1.  Sign in with linux user and pass
4.  Select the Network printer with the uri that looks like this:
    1.  lpd://BRW402343226148/BINARY\_P1
5.  Enter info and continue
6.  Select Model:
    1.  Brother MFCL2750DW for CUPS (en)
7.  Choose “Set Printer Options”
    1.  Duplex: DuplexNoTumble