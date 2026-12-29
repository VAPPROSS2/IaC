# Лабораторная работа №3. Образ Docker на базе Astra Linux

**Аннин Макар Дмитриевич** · [Кейс 09, Advanced](https://github.com/inview-club/devops-cases/tree/main/09-create-base-image)

Цель работы — собрать базовый образ с Bash из пакетов Astra Linux. Для подготовки виртуальной машины я использовал Packer, а для её запуска и настройки — Vagrant с провайдером libvirt.

## 1. Подготовка виртуальной машины

Я работал в Debian 13 в WSL2. Проверил доступность /dev/kvm и скачал [Astra Linux 1.8.6.39 «Орёл»](https://disk.yandex.ru/d/TX-i-d0etevBbQ) со страницы [EasyAstra](https://www.easyastra.ru/). Проверил SHA-256 архива OVA и сверил файлы с манифестом. Затем преобразовал VMDK в QCOW2 с помощью qemu-img. Виртуальный диск рассчитан на 50 ГиБ. Система находится на разделе /dev/sda2.

![Проверка манифеста, формата диска и версии Astra Linux](disk.png)

Для повторения нужен отдельный рабочий каталог в файловой системе Linux, доступ к KVM, Docker Engine, QEMU, libvirt, guestfish, virt-customize, Vagrant с vagrant-libvirt, SSH и Python 3. На стенде использовался Packer 1.6.6 из Debian 12 со встроенным модулем QEMU. Путь к распакованному бинарному файлу — tools/usr/bin/packer, также можно использовать PATH. Для нескольких копий диска стоит предусмотреть около 200 ГиБ свободного места.

Команды запускаются из lab3 под root в тестовой среде. Скрипт prepare.sh рассчитан на указанную версию OVA. Он создаёт отдельную пару ключей и настраивает SSH в копии диска. Приватный ключ и файлы виртуальной машины остаются локально.

```bash
test -c /dev/kvm
virsh net-list --name | grep -qx default || virsh net-start default
bash prepare.sh /путь/к/Astra-Linux-1.8.6.39-SE-orel.ova
bash build.sh
```

## 2. Сборка через Packer

В astra.pkr.hcl я указал два виртуальных процессора, 3072 МиБ памяти и ускорение KVM. Packer проверил SHA-256 подготовленного диска, запустил копию в QEMU и подключился к ней по SSH. Внутри машины установил docker.io, debootstrap и rsync. После завершения работы Packer сохранил диск в output-astra/box.img. Сборка заняла 2 минуты 31 секунду.

![Подключение Packer по SSH, версии пакетов и выходной диск](packer-run.png)

## 3. Запуск через Vagrant

Скрипт deploy.sh упаковывает box.img и metadata.json в astra.box и регистрирует его под именем annin-astra. В Vagrantfile я выбрал libvirt и сеть default с NAT. После запуска проверил состояние машины через vagrant status и virsh list, а затем подключился по SSH. Внутри ВМ установлена Astra Linux 1.8.6, служба Docker активна. При входе система выводит уведомление об отсутствии активации.

![Виртуальная машина и проверка Docker через vagrant ssh](vm.png)

## 4. Создание корневой файловой системы

Vagrant передаёт в гостевую систему bootstrap.sh. Скрипт получает пакеты из ветки 1.8_x86-64 репозитория Astra. Я указал путь к ключам /usr/share/keyrings/astra-archive.gpg и включил обязательную проверку подписи. Для минимальной системы выбрал вариант minbase и добавил Bash, nano, ncurses-term, locales и astra-version.

При первом запуске в разделе main не нашлось libparsec-base3. Без этой библиотеки не запускались mount и dpkg. Я добавил в Vagrantfile разделы contrib, non-free и non-free-firmware. Нужная библиотека пришла из non-free. После изменения параметров я повторил настройку командой `vagrant provision`. Установка завершилась успешно.

Внутри chroot проверил версию системы и редактор nano. Затем очистил кэш apt и упаковал корневую файловую систему с числовыми идентификаторами владельцев в /tmp/astra-rootfs.tar. Через scp перенёс архив на хост. Размер архива по ls — 199 МиБ.

![Проверка подписи, завершение debootstrap и содержимое архива](rootfs.png)

## 5. Импорт и проверка контейнера

В import.sh команда docker import создаёт локальный образ annin/astra:base с командой запуска /bin/bash. Проверить результат на хосте можно без включения ВМ.

```bash
docker image ls annin/astra
docker run --rm annin/astra:base /bin/bash -c 'cat /etc/astra_version; nano --version; locale -a'
docker run --rm -it annin/astra:base
```

Последняя команда открывает Bash. Для выхода достаточно ввести `exit`.

![Запуск контейнера, версия Astra Linux, Bash, nano и список локалей](container.png)

Получился образ размером 200 МБ с ID 3e63fd95f9cc. В контейнере я проверил Astra Linux 1.8.7, Bash 5.2.15 и nano 7.2. Версия отличается от 1.8.6 внутри ВМ, потому что debootstrap скачал пакеты из обновляемого репозитория stable. Контейнер использует ядро хоста. Виртуальная машина нужна на этапе сборки. После проверки я остановил её командой `vagrant halt`.
