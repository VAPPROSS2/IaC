#!/bin/bash
set -euo pipefail
suite=$1
mirror=$2
components=$3
root=$(mktemp -d)
trap 'rm -rf -- "$root"' EXIT
script=/usr/share/debootstrap/scripts/$suite
if [[ ! -f $script ]]; then script=/usr/share/debootstrap/scripts/sid; fi
debootstrap --arch=amd64 --variant=minbase --components="$components" \
  --include=bash,ncurses-term,nano,locales,astra-version \
  "$suite" "$root" "$mirror" "$script"
test -s "$root/etc/astra_version"
chroot "$root" /bin/bash -c 'cat /etc/astra_version; nano --version'
chroot "$root" apt-get clean
tar --numeric-owner --one-file-system -C "$root" -cf /tmp/astra-rootfs.tar .
chmod 644 /tmp/astra-rootfs.tar
