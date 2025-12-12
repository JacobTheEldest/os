# Copilot / AI Agent Instructions for this repository

Purpose: Give AI coding agents the concentrated, actionable knowledge needed to be productive in this image-template repository and to customize a Bluefin DX-based image.

## Big picture
- This repo is a template to build a customized OCI container image (Universal Blue / bootc) and to produce disk images (ISO, qcow2, raw) from that OCI image.
- `Containerfile` is the primary entrypoint for image builds; it delegates in-container customization to `build_files/build.sh`.
- CI builds and publishes images via `.github/workflows/build.yml`. Disk images are produced by `.github/workflows/build-disk.yml` (see README).

## Bluefin (dx) context — what matters to an agent
- Base upstream: Bluefin (https://github.com/ublue-os/bluefin) — you are using the developer-tuned "dx" image (bluefin-dx / bluefin:dx variants). Bluefin stable/dx streams and tags are documented at https://docs.projectbluefin.io.
- Key DX behaviors: developer tooling (`ujust`, curated brewfiles), devgroup helpers (`ujust dx-group`, `ujust devmode`), and a different package/update cadence (stable / stable-daily / latest / gts). The docs' Administration section covers #fetch, streams, gating, and verification (cosign).
- Overriding defaults: Bluefin ships many defaults in `/usr/etc` on the image — copy or place overrides under `/etc` to change runtime behavior (docs mention this pattern explicitly).

## Key files / where to make changes
- `Containerfile` — change the `FROM` base image, add layers, and copy files into the build context. For Bluefin-based images, set `ARG BASE_IMAGE=bluefin` or an appropriate variant (e.g., `bluefin-dx`, `bluefin-dx-nvidia`).
- `build_files/build.sh` — canonical customization script that runs inside the build container; add installs, configuration scripts, and calls to other `build_files/*.sh` here.
- `build_files/*.sh` — helpers called by `build.sh` (branding, signing, packaging, cleanup, desktop/server specific changes).
- `Justfile` — developer-facing recipes to build images, ISOs, run VMs, and lint/format. Update tags/IMAGE_REGISTRY here if renaming.
- `disk_config/*.toml` and `iso_*.toml` — control disk (ISO/VM) builds; must match image registry/name/tag when producing ISOs.
- `.github/workflows/*` — CI build/publish/sign; preserve signer steps and conditional publishing gates.

## How Bluefin dx differs (practical tips)
- DX images enable a richer developer experience: extra tools, group memberships, and default flatpak/flatpak overrides. Expect additional `ujust` commands and Brewfiles to be preconfigured.
- When building DX-based images, watch for extra dependencies (flatpaks, brewfiles, extra COPR repos) and adjust `build_files/*` scripts accordingly.
- The `bootc switch` and `rpm-ostree` tooling are used in disk/session flows — ISO build hooks call `bootc switch` to stage the ostree image.

## CI and signing details agents must preserve
- The build action generates tags/labels via `docker/metadata-action`; do not remove its labels unless intentionally changing ArtifactHub metadata.
- Signing: CI expects a repository secret `SIGNING_SECRET` (cosign private key). In CI `COSIGN_PRIVATE_KEY` is set to `secrets.SIGNING_SECRET` and `cosign sign -y --key env://COSIGN_PRIVATE_KEY` is used. Keep `cosign.pub` committed but never commit the private key.
- Verification helpers: many `Justfile` recipes call `cosign verify --key <url or file>` — keep or update the public key URL when changing verification sources.

## Disk images and ISO build notes
- ISO build uses a lorax/titanoboa-like flow (see `Justfile` ISO recipes). The ISO builder runs a containerized installer and then embeds `ostree` images via `bootc switch`.
- `iso_files/configure_iso.sh` is the main area where the live installer environment is tweaked (anaconda profiles, post-scripts, secureboot enroll scripts). Update these when changing branding, secureboot keys, or installer defaults.
- Ensure `SECURE_BOOT_KEY_URL` and signing/secureboot steps in `Justfile` or `iso` recipes align with the public keys you provide.

## Examples & patterns (inspect these repos)
- m2Giles/m2os — a comprehensive example showing how to extend Bluefin/aurora/bazzite images. Look at `Justfile`, `iso_files/configure_iso.sh`, and `build_files/*` for patterns (branding, flatpak overrides, signing, secureboot).
- bsherman/bos — another practical example with `Containerfile`, `Justfile`, `build.sh`, and many `build_files/*` scripts. `bos` demonstrates how to map Bluefin variants to local image names and how to structure ISO templates and signing.

## Developer workflow (recommended)
- Local build (preferred): `just build <image>` (uses `Justfile` and Podman). Example: `just build bluefin` or `just build bluefin-dx`.
- Manual Podman build (debugging): `podman build -f Containerfile -t ghcr.io/<user>/<image>:<tag> .` then run `podman run --rm -it <tag> /bin/bash`.
- Build ISO: `just build-iso bluefin` (or `just build-iso <image>`), then `just run-iso <image>` to test in a VM.
- Lint & format before PRs: `just lint`, `just format`, and the repo often includes `shellcheck`, `yamllint`, and `shfmt` commands — keep those working.

## Useful commands & checks for agents
- Preview `Justfile` recipes: `just -n <recipe>` (dry-run) or `ujust --choose` if working interactively with a Bluefin host.
- Verify container signatures (used in many repos): `cosign verify --key https://raw.githubusercontent.com/ublue-os/main/main/cosign.pub ghcr.io/ublue-os/bluefin:stable`.
- Check ostree/kernel labels: `podman inspect <image> | jq -r '.[0].Config.Labels["ostree.linux"]'`.

## Agent checklist (what a fresh agent needs to do to help effectively)
1. Pull Bluefin docs and the `ublue-os/bluefin` repo to understand current tags/streams and `cosign.pub` location. (Docs: https://docs.projectbluefin.io — see Administration and Streams sections.)
2. Inspect `Containerfile` and `build_files/build.sh` for `ARG BASE_IMAGE` and `FROM` lines to determine the exact Bluefin variant used (dx, dx-nvidia, stable-daily, etc.).
3. Review `Justfile` for recipes that build images, ISO flows, signing steps, and `verify-container` helpers.
4. Look at `iso_files/configure_iso.sh` and `disk_config/*.toml` for installer customization and secureboot/enrollment steps.
5. Check for `cosign.pub` references and where `COSIGN_PRIVATE_KEY` is expected in CI; do not add private keys to the repo.
6. Use example repos (see above) for patterns: copy safe conventions (branding.sh, signing.sh, secureboot workflows), but preserve repo-specific names and labels.

## PR guidance (what to include when you edit image configs)
- Explain base image changes (exact `FROM` value). Example: "Updated `Containerfile` FROM to `ghcr.io/ublue-os/bluefin:stable-daily` and adjusted `build_files/desktop-packages.sh` to add X and remove Y." 
- Run `just lint` locally and include the output in PR description.
- If new secrets are required (cosign or S3 credentials), document the secret names and update workflows that consume them.

## Troubleshooting hints
- Cosign failures: ensure `SIGNING_SECRET` exists in repo secrets and is not encrypted with a passphrase; CI expects `COSIGN_PRIVATE_KEY` env var.
- Kernel or secureboot checks: `just secureboot` / `just secureboot image=...` recipes will copy the kernel and run `sbverify` checks in a container — mimic that in local debugging.
- Large builds: runner storage may be an issue; builders often mount BTRFS for podman storage. Re-run with more disk or use local podman storage adjustments.

## If anything here is unclear or you'd like me to expand a section (for example: step-by-step local image build and sign, a checklist for PRs touching `Containerfile`, or generate a sample `Containerfile` for `bluefin-dx`), tell me which part to extend.

### Links referenced
- Bluefin docs: https://docs.projectbluefin.io/ (Administration, Streams, DX sections)
- Bluefin repo: https://github.com/ublue-os/bluefin
- Examples: https://github.com/m2Giles/m2os and https://github.com/bsherman/bos

