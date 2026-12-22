#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

# Make sure 32-bit Mesa comes from the same repo as the 64-bit Mesa
MULTIMEDIA_WAS_ENABLED=N
if grep -q fedora-multimedia <(dnf5 repolist --enabled); then
    MULTIMEDIA_WAS_ENABLED=Y
elif ! grep -q fedora-multimedia <(dnf5 repolist --all); then
    dnf5 config-manager addrepo --from-repofile="https://negativo17.org/repos/fedora-multimedia.repo"
fi
dnf5 config-manager setopt fedora-multimedia.enabled=1 fedora-multimedia.priority=90

# Install Universal Blue pre-signed nvidia-open drivers
IMAGE_NAME=silverblue /tmp/akmods-rpms/ublue-os/nvidia-install.sh

# Put the repo back the way it was
if [[ "$MULTIMEDIA_WAS_ENABLED" == "N" ]]; then
    dnf5 config-manager setopt fedora-multimedia.enabled=0
fi

# Rebuild initramfs with the NVIDIA driver included
KERNEL_VERSION="$(rpm -q --queryformat='%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core)"
export DRACUT_NO_XATTR=1
dracut --no-hostonly --kver "$KERNEL_VERSION" --reproducible --add ostree \
  -f "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"
chmod 0600 "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"
