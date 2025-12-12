# gTile
1.  Install gTile gnome extension
    1.  [https://extensions.gnome.org/extension/28/gtile/](https://extensions.gnome.org/extension/28/gtile/)
2.  Open Gnome Extensions
3.  Open gtile settings (or load with dconf)
    1.  Basic
        1.  Uncheck "show icon"
    2.  Resize Presets (each bullet corresponds with preset resize 1-9)
        1.  3x2 1:2 1:2
        2.  3x2 1:2 3:2, 3x2 2:2 2:2
        3.  3x2 3:2 3:2
        4.  3x1 1:1 1:1, 3x1 1:1 2:1
        5.  3x1 2:1 2:1, 3x1 1:1 3:1
        6.  3x1 3:1 3:1, 3x1 2:1 3:1
        7.  3x2 1:1 1:1
        8.  3x2 1:1 3:1, 3x2 2:1 2:1
        9.  3x2 3:1 3:1
4.  Test with Alt + Super + numpad 1 through 9

dconf
-----

1.  Create a  dconf dump file for gtile settings \[or see below\]
    1.   `dconf dump /org/gnome/shell/extensions/gtile/ > /tmp/gtile`
2.  Load the dump file into dconf
    1.  `dconf load /org/gnome/shell/extensions/gtile/ < /tmp/gtile`

**/tmp/gtile**

```text-plain
[/]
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
```