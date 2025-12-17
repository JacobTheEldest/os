Extension downloader helper

This repository includes a small helper to automatically fetch GNOME Shell extension zips
into the build context so they can be installed deterministically during image builds.

How it works
- Create or edit `/ctx/extensions/extensions.list` (in-repo path: `build_files/extensions/extensions.list`).
- Each non-empty line should be a pipe-separated triple:
  `uuid|slug|source`

  - `uuid`: extension UUID (used by the installer, e.g. `tiling-assistant@github.com`)
  - `slug`: short name used for the downloaded zip filename (e.g. `tiling-assistant`)
  - `source`: either `github:owner/repo` (downloads the repo master archive) or `url:https://...` (direct download)

Example `extensions.list` line

```
tiling-assistant@github.com|tiling-assistant|github:Leleat/tiling-assistant
```

Usage
- The helper script is `build_files/helpers/download-extensions.sh`. It runs in the build
  environment and will populate `/ctx/extensions/<slug>.zip` for any entries not already provided.
- The build wrapper (`build_files/build-wrapper.sh`) is wired to run this downloader automatically
  (if present) before attempting to install extensions.

Notes
- GitHub-based downloads use the `master` branch archive URL. If a repository uses a different default branch
  or you need a specific release, prefer `url:` entries pointing to a release archive URL.
- For air-gapped or fully reproducible builds, commit the zip files directly into `build_files/extensions/`.
