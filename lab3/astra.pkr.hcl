packer {
  required_plugins {
    qemu = {
      version = "~> 1.1"
      source  = "github.com/hashicorp/qemu"
    }
  }
}
variable "source_disk" { type = string }
variable "checksum" { type = string }
variable "key" { type = string }
variable "user" { type = string }

source "qemu" "astra" {
  iso_url          = var.source_disk
  iso_checksum     = var.checksum
  disk_image       = true
  format           = "qcow2"
  accelerator      = "kvm"
  disk_interface   = "virtio"
  net_device       = "virtio-net"
  headless         = true
  memory           = 3072
  cpus             = 2
  ssh_username     = var.user
  ssh_private_key_file = var.key
  ssh_timeout      = "12m"
  shutdown_command = "sudo -n shutdown -h now"
  output_directory = "output-astra"
  vm_name          = "box.img"
}

build {
  sources = ["source.qemu.astra"]
  provisioner "shell" {
    inline = [
      "test -s /etc/astra_version",
      "sudo -n apt-get update",
      "sudo -n env DEBIAN_FRONTEND=noninteractive apt-get install -y docker.io debootstrap rsync",
      "sudo -n systemctl enable docker"
    ]
  }
}
