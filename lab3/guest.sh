#!/bin/bash
set -eux
export DEBIAN_FRONTEND=noninteractive
echo 'deb https://dl.astralinux.ru/astra/stable/1.8_x86-64/repository-main 1.8_x86-64 main contrib non-free non-free-firmware' >/etc/apt/sources.list
if ! test -x /usr/sbin/sshd; then
  apt-get update
  apt-get install -y --no-install-recommends openssh-server
fi
ssh-keygen -A
printf '%s\n' 'PermitRootLogin prohibit-password' 'PasswordAuthentication no' 'KbdInteractiveAuthentication no' 'AllowUsers root' > /etc/ssh/sshd_config.d/00-lab.conf
systemctl enable ssh
systemctl set-default multi-user.target
