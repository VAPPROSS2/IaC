#!/bin/bash
set -euo pipefail
suite=$1
mirror=$2
components=$3
root=$(mktemp -d)
cleanup() {
  if [[ -f "$root/debootstrap/debootstrap.log" ]]; then
    tail -n 20 "$root/debootstrap/debootstrap.log"
  fi
  if ! findmnt -rn -o TARGET | grep -q "^$root/"; then rm -rf -- "$root"; fi
}
trap cleanup EXIT
mkdir -p /var/cache/astra-lab
script=/usr/share/debootstrap/scripts/$suite
test -f "$script"
debootstrap --merged-usr --cache-dir=/var/cache/astra-lab --keyring=/usr/share/keyrings/astra-archive.gpg --force-check-gpg --arch=amd64 --variant=minbase --components="$components" \
  --include=bash,ncurses-term,nano,locales,astra-version \
  "$suite" "$root" "$mirror" "$script"
test -s "$root/etc/astra_version"
chroot "$root" /bin/bash -c 'cat /etc/astra_version; nano --version'
chroot "$root" apt-get clean
rm -f "$root"/etc/machine-id
touch "$root"/etc/machine-id
tar --numeric-owner --one-file-system -C "$root" -cf /tmp/astra-rootfs.tar .
chmod 644 /tmp/astra-rootfs.tar
