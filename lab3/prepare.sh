#!/bin/bash
set -euo pipefail
ova=$(realpath "${1:?Pass the path to Astra-Linux-1.8.6.39-SE-orel.ova}")
cd "$(dirname "$0")"
source env.sh
echo "24f6ecdd80a546210f2a63920e218e1959b82fcc629738be7a06804699caf6a1  $ova" | sha256sum -c -
test ! -e astra.qcow2
tar --no-same-owner -xf "$ova"
sha1sum -c Astra-Linux-1.8.6.39-SE-orel.mf
qemu-img convert -f vmdk -O qcow2 Astra-Linux-1.8.6.39-SE-orel-disk001.vmdk astra.qcow2
virt-inspector -a astra.qcow2 > inspect.xml
grep -F 'Astra Linux 1.8' inspect.xml
test -f guest-key || ssh-keygen -t ed25519 -N '' -f guest-key -q
virt-customize -a astra.qcow2 --network --mkdir /root/.ssh --chmod 0700:/root/.ssh \
  --upload guest-key.pub:/root/.ssh/authorized_keys --chmod 0600:/root/.ssh/authorized_keys --run guest.sh
