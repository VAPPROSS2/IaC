# 5. Проверка ролей OpenSearch в OPA

Использую Docker Compose для фиксации версии OPA и изоляции процесса. Правила и эталон доступны в контейнере только для чтения. API опубликован на loopback. Из этой папки запустите `bash check.sh`. Остановка — `docker compose down`.

В reference.json зафиксированы допустимые роли. writer разрешает индексацию в logs, reader — чтение logs*, operator — мониторинг и изменение настроек кластера. Вход — имя и тело роли в формате Security API, без служебных полей ответа. Сравнение строгое, поэтому дополнительные разрешения и даже перестановка элементов списка приводят к отказу. Лишние полномочия не будут пропущены. Скрипт отдельно отправляет три определения из роли Ansible. Политика проверяет переданные определения, сама не перехватывает запросы к кластеру.

```bash
curl -H 'Content-Type: application/json' --data @valid.json http://127.0.0.1:8181/v1/data/lab/roles/allow
```

Результат запуска в Debian WSL с Docker:

```text
PASS: 13/13
{}
valid True
invalid False
writer OK
reader OK
operator OK
```

[Проверка на GitHub](https://github.com/VAPPROSS2/IaC/actions/runs/52542883259)

## Проверка политик и запросы к OPA

Скриншот терминала с фрагментами [журнала GitHub Actions №52544819780](https://github.com/VAPPROSS2/IaC/actions/runs/52544819780).

![Проверка политик и запросы к OPA](check.png)
