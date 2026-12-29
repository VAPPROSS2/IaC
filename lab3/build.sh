#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source env.sh
export PKR_VAR_checksum="sha256:$(sha256sum astra.qcow2 | cut -d' ' -f1)"
packer validate astra.pkr.hcl
packer build -color=false astra.pkr.hcl | tee packer.log
bash deploy.sh
