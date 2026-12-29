#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source env.sh
size=$(qemu-img info --output=json output-astra/box.img | python3 -c 'import sys,json,math;print(math.ceil(json.load(sys.stdin)["virtual-size"]/2**30))')
printf '{"provider":"libvirt","format":"qcow2","virtual_size":%s}\n' "$size" > output-astra/metadata.json
tar -C output-astra -cf astra.box metadata.json box.img
vagrant box add annin-astra ./astra.box --provider libvirt
vagrant up --provider libvirt --no-color | tee vagrant.log
bash import.sh
