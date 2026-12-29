# 1. OpenSearch и Dashboards

Целевая среда — отдельная чистая Debian 12 или Ubuntu 24.04 x86_64 с systemd, SSH, sudo и Python 3. В CI используется одноразовая Ubuntu 24.04, Ansible запускается на ней через local. Установка выполняется из DEB напрямую. Нужны доступ к artifacts.opensearch.org и свободная память под JVM и Dashboards.

Из каталога lab1:

```bash
python3 -m venv ../.venv
source ../.venv/bin/activate
pip install 'ansible-core==2.17.*' 'molecule==24.9.0'
cp inventory.example inventory
# Укажите адрес и пользователя SSH в inventory
read -rsp 'Пароль admin: ' OS_ADMIN; export OS_ADMIN; echo
ansible-playbook -i inventory site.yml
```

Для начального пароля используйте минимум 12 символов, буквы обоих регистров, цифры и спецсимволы. Сохраните его для следующих запусков. Пакет устанавливает пароль только при инициализации.

| Параметр | По умолчанию | Зачем менять |
|---|---|---|
| os_version | 3.8.0 | единая версия обоих пакетов |
| os_cluster | annin | различать стенды в API |
| os_heap | 1g | подобрать Xms и Xmx под память ВМ |
| os_port / dash_port | 9200 / 5601 | избежать конфликтов с другими службами |
| os_attempts | 45 | дать больше времени медленному диску |
| os_security | false | включить создание трёх ролей из ЛР2 |
| os_admin | OS_ADMIN | передать секрет с управляющей машины |

Роль сохраняет vm.max_map_count, настраивает single-node и heap, оставляет пакетную TLS-конфигурацию. Обработчики применяют изменения, systemd обеспечивает автозапуск. Проверка ожидает один узел и green или yellow. На одном узле реплики могут оставаться неназначенными. Затем проверяется /api/status Dashboards. Демонстрационные сертификаты и сервисная учётная запись предназначены только для закрытого стенда.

Для просмотра с компьютера откройте туннель `ssh -N -L 9200:127.0.0.1:9200 -L 5601:127.0.0.1:5601 debian@АДРЕС`. В другом терминале выполните `curl -ksS -u admin https://127.0.0.1:9200/_cluster/health?pretty`. Интерфейс доступен на http://127.0.0.1:5601.

## Результат

[Лог от 29 декабря 2026](https://github.com/VAPPROSS2/IaC/actions/runs/52543828520/job/162568229046). На этапе converge оба сервиса прошли проверку. Вывод GET /_cluster/health из Ansible:

```json
{
  "active_primary_shards": 2,
  "active_shards": 2,
  "active_shards_percent_as_number": 100,
  "cluster_name": "annin",
  "delayed_unassigned_shards": 0,
  "discovered_cluster_manager": true,
  "discovered_master": true,
  "initializing_shards": 0,
  "number_of_data_nodes": 1,
  "number_of_in_flight_fetch": 0,
  "number_of_nodes": 1,
  "number_of_pending_tasks": 0,
  "relocating_shards": 0,
  "status": "green",
  "task_max_waiting_in_queue_millis": 0,
  "timed_out": false,
  "unassigned_shards": 0
}
```

## Состояние кластера после установки

Скриншот терминала с фрагментами [журнала GitHub Actions №52545244439](https://github.com/VAPPROSS2/IaC/actions/runs/52545244439).

![Состояние кластера после установки](check.png)
