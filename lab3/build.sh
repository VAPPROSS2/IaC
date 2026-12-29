#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
: "${PKR_VAR_source_disk:?}" "${PKR_VAR_checksum:?}" "${PKR_VAR_user:?}" "${PKR_VAR_key:?}" "${ASTRA_SUITE:?}" "${ASTRA_MIRROR:?}"
packer init .
packer validate .
packer build .
size=$(qemu-img info --output=json output-astra/box.img | python3 -c 'import sys,json,math;print(math.ceil(json.load(sys.stdin)["virtual-size"]/2**30))')
printf '{"provider":"libvirt","format":"qcow2","virtual_size":%s}\n' "$size" > output-astra/metadata.json
tar -C output-astra -czf astra.box metadata.json box.img
vagrant box add annin-astra ./astra.box --provider libvirt
vagrant up --provider libvirt
vagrant ssh-config > ssh.config
scp -F ssh.config default:/tmp/astra-rootfs.tar ./astra-rootfs.tar
docker import --change 'CMD ["/bin/bash"]' astra-rootfs.tar annin/astra:base
docker run --rm annin/astra:base /bin/bash -ec 'cat /etc/astra_version; nano --version; locale -a'
