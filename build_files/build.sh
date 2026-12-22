#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

# Install Universal Blue pre-signed nvidia-open drivers
# MULTILIB=0 skips the 32-bit packages
MULTILIB=0 IMAGE_NAME=silverblue /tmp/akmods-rpms/ublue-os/nvidia-install.sh

# Rebuild initramfs with the NVIDIA driver included
KERNEL_VERSION="$(rpm -q --queryformat='%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core)"
export DRACUT_NO_XATTR=1
dracut --no-hostonly --kver "$KERNEL_VERSION" --reproducible --add ostree \
  -f "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"
chmod 0600 "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"
