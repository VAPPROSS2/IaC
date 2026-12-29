# IaC · Аннин Макар Дмитриевич

| № | Работа | Проверка |
|---|---|---|
| 1 | [Ansible, OpenSearch 3.8 и Dashboards](lab1) | GET /_cluster/health |
| 2 | [Security REST API и Molecule](lab2) | установка, повторный запуск, права |
| 3 | [Astra Linux, Advanced](lab3) | синтаксис в CI, сборка на KVM |
| 4 | [GitHub Actions, Basic](lab4) | Go CLI и артефакты |
| 5 | [Rego и OPA](lab5) | 13 тестов и REST |

[Журнал запусков](https://github.com/VAPPROSS2/IaC/actions?query=branch%3AIaC). Для лабораторных 1 и 2 используется одна роль. Образы виртуальных машин, пароли и локальный inventory в Git не входят.

## Проверки 29 декабря 2026

[ЛР1 и ЛР2 — успешный запуск Molecule](https://github.com/VAPPROSS2/IaC/actions/runs/52545244439/job/162573141611). OpenSearch и Dashboards установлены на Ubuntu 24.04. Повторный прогон роли завершился с changed=0, failed=0. Вывод тестов Security API:

```text
admin GET /_cluster/health 200
admin GET /_data_stream/logs 200
admin PUT /outside-94b64888945447e081636b2eb8509589 200
writer POST /logs/_doc?op_type=create&refresh=wait_for 201
writer GET /logs/_search 403
writer GET /_cluster/health 403
writer POST /outside-94b64888945447e081636b2eb8509589/_doc 403
reader POST /logs*/_search 200
reader POST /logs/_doc?op_type=create 403
reader DELETE /_data_stream/logs 403
reader GET /outside-94b64888945447e081636b2eb8509589/_search 403
operator GET /_cluster/settings 200
operator GET /_cluster/state 200
operator GET / 200
operator GET /logs/_search 403
operator POST /logs/_doc?op_type=create 403
admin DELETE /outside-94b64888945447e081636b2eb8509589 200
```

[ЛР3 — проверка синтаксиса](https://github.com/VAPPROSS2/IaC/actions/runs/52543828452). Для полной сборки нужен диск Astra и репозиторий пакетов. PR в учебный проект не отправлен.

[ЛР4 — успешный pipeline](https://github.com/VAPPROSS2/IaC/actions/runs/52543326765). Проверка gofmt оставлена неблокирующей по заданию.

[ЛР5 — тесты и HTTP API](https://github.com/VAPPROSS2/IaC/actions/runs/52544819780). Все 13 тестов прошли также в WSL.
