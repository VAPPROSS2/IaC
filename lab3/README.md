# 3. Astra Linux → Docker · Advanced

[Case 09](https://github.com/inview-club/devops-cases/tree/main/09-create-base-image). На Linux x86_64 нужны KVM, QEMU, libvirt, Packer, Vagrant с vagrant-libvirt, Docker, Python 3 и SSH. Нужен собственный образ Astra Linux 1.8 с DHCP, SSH, доступом по ключу, sudo без пароля и настроенным репозиторием Astra. Для подготовки диска распакуйте OVA и преобразуйте его VMDK командой `qemu-img convert -f vmdk -O qcow2 disk.vmdk astra.qcow2`. Подготовьте доступ в гостевой ОС до запуска Packer. Не публикуйте образ или ключ.

Из lab3, после проверки исходного образа:

```bash
export PKR_VAR_source_disk="$PWD/astra.qcow2"
export PKR_VAR_checksum="sha256:$(sha256sum astra.qcow2 | cut -d' ' -f1)"
export PKR_VAR_user=student PKR_VAR_key="$HOME/.ssh/astra"
read -rp 'Suite из sources.list Astra: ' ASTRA_SUITE
read -rp 'URL репозитория Astra: ' ASTRA_MIRROR
export ASTRA_SUITE ASTRA_MIRROR
bash build.sh
docker run --rm -it annin/astra:base
```

Packer готовит копию диска. В локальный box входят диск и метаданные libvirt. Vagrant запускает ВМ, внутри debootstrap создаёт отдельную корневую систему. Архив tar содержит только её файлы. На хосте scp забирает архив, docker import задаёт Bash по умолчанию. Скрипт останавливается при ошибке установки или отсутствии /etc/astra_version. Для другого зеркала проверьте название пакета astra-version, ключи подписей и ASTRA_COMPONENTS. После проверки остановите ВМ командой `vagrant halt`.

Полная сборка требует образа и зеркала Astra. Результат импорта пока не подтверждён.

[Синтаксическая проверка Bash, Ruby и HCL](https://github.com/VAPPROSS2/IaC/actions/runs/52543326863).
