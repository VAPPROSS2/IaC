variable "source_disk" { type = string }
variable "checksum" { type = string }
variable "key" { type = string }
variable "user" { type = string }

source "qemu" "astra" {
  iso_url          = var.source_disk
  iso_checksum     = var.checksum
  disk_image       = true
  disk_size        = 51200
  skip_compaction  = true
  ssh_handshake_attempts = 80
  qemuargs = [["-cpu", "host"], ["-serial", "file:serial.log"]]
  format           = "qcow2"
  accelerator      = "kvm"
  disk_interface   = "virtio"
  net_device       = "virtio-net"
  headless         = true
  memory           = 3072
  cpus             = 2
  ssh_username     = var.user
  ssh_private_key_file = var.key
  ssh_timeout      = "5m"
  shutdown_command = "shutdown -h now"
  output_directory = "output-astra"
  vm_name          = "box.img"
}

build {
  sources = ["source.qemu.astra"]
  provisioner "shell" {
    inline = [
      "test -s /etc/astra_version",
      "apt-get -o Acquire::Retries=3 update",
      "env DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends -y docker.io debootstrap rsync",
      "systemctl enable docker && debootstrap --version && docker --version"
    ]
  }
}
