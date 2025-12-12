# Add an AppImage to launcher
From [https://askubuntu.com/questions/1311600/add-an-appimage-application-to-the-top-menu-bar](https://askubuntu.com/questions/1311600/add-an-appimage-application-to-the-top-menu-bar)

Commonly, the AppImage provides an icon and a `.desktop` launcher file that you can use for a start. Retrieve it from within the AppImage file as follows:

1.  Make sure the AppImage is running.
2.  Using the command `mount` in a terminal, find out where the AppImage is mounted in your file system.

For example, in my little test, I see an entry for an AppImage appearing as

```text-plain
LibreSprite-8ac9ab1-x86_64.AppImage on /tmp/.mount_LibreSyxGgsk type fuse.LibreSprite-8ac9ab1-x86_64.AppImage (ro,nosuid,nodev,relatime,user_id=1000,group_id=1000)
```

in the terminal output of `mount`. It reveals that the AppImage is mounted under `/tmp/.mount_LibreSyxGgs`.

1.  Navigate to the folder where the AppImage is mounted using your file manager. In most cases, you will find icons there and a `.desktop` launcher, in the main folder or in a subfolder.
    1.  The first files you find may be a symlink to actual files, so pay attention
2.  Copy the icon file to the folder `~/.local/share/icons`
3.  Copy the `.desktop` file to `~/.local/share/applications`
4.  Open the copy of the `.desktop` file you created, and edit the `Exec=` line (and also the `TryExec=`line if present) to include the full pathname of your AppImage. Check on the `Icon=` line if it corresponds with the basename of the icon file you copied (just the basename, no need for the extension). If needed, update. You can also provide a full path to the specific icon file.

This will cause the `.desktop` file to be picked up in your application menu, i.e., the Application Overview in standard Ubuntu with Gnome Shell.