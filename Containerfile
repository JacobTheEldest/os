ARG BASE_IMAGE="ghcr.io/ublue-os/bluefin-dx"
ARG BASE_IMAGE_TAG="stable"

## Other possible base images include:
# ghcr.io/ublue-os/bazzite:latest
# ghcr.io/ublue-os/bluefin-nvidia:stable
# Universal Blue Images: https://github.com/orgs/ublue-os/packages
# Fedora base image: quay.io/fedora/fedora-bootc:41
# CentOS base images: quay.io/centos-bootc/centos-bootc:stream10

# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx

COPY /system_files /system_files
COPY /build_files /build_files

## bluefin image section
FROM ${BASE_IMAGE}:${BASE_IMAGE_TAG} AS base

### [IM]MUTABLE /opt
## Some bootable images, like Fedora, have /opt symlinked to /var/opt, in order to
## make it mutable/writable for users. However, some packages write files to this directory,
## thus its contents might be wiped out when bootc deploys an image, making it troublesome for
## some packages. Eg, google-chrome, docker-desktop.
##
## Uncomment the following line if one desires to make /opt immutable and be able to be used
## by the package manager.
# Makes `/opt` writeable by default
# Needs to be here to make the main image build strict (no /opt there)
# This is for downstream images/stuff like k0s
RUN rm -rf /opt && ln -s /var/opt /opt

### MODIFICATIONS
## make modifications desired in your image and install packages by modifying the build.sh script
## the following RUN directive does all the things required to run "build.sh" as recommended.
RUN \
  --mount=type=bind,from=ctx,source=/,target=/ctx \
  --mount=type=cache,dst=/var/cache/ \
  --mount=type=cache,dst=/var/log \
  --mount=type=tmpfs,dst=/tmp \
  /ctx/build_files/shared/build.sh

CMD ["/sbin/init"]
    
### LINTING
## Verify final image and contents are correct.
RUN bootc container lint
