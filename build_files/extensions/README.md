# Extensions directory

Place GNOME Shell extension zips or folders here when you want the build to install them automatically.

- Files placed under `build_files/extensions/` are available inside the build at `/ctx/extensions/`.
- For `tiling-assistant`, drop a zip named `tiling-assistant.zip` or a folder named `tiling-assistant/`.

Example: download the latest source archive from GitHub and copy it into the repo before running the build:

```bash
curl -L -o build_files/extensions/tiling-assistant.zip \
  https://github.com/Leleat/tiling-assistant/archive/refs/heads/master.zip
```

Notes:
- Installing from the extensions.gnome.org download API is possible but sometimes requires matching Shell versions; installing from a known repo zip is more reproducible.
- After adding extension zips, run `podman build -f Containerfile -t local/os:dev .` to include them in the image.
