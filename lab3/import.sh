#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source env.sh
vagrant ssh-config > ssh.config
scp -F ssh.config default:/tmp/astra-rootfs.tar ./astra-rootfs.tar
docker import --change 'CMD ["/bin/bash"]' astra-rootfs.tar annin/astra:base
docker run --rm annin/astra:base /bin/bash -ec 'cat /etc/astra_version; nano --version; locale -a'
