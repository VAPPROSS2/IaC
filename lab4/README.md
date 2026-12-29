# 4. GitHub Actions · Basic

[Исходники и тесты](https://github.com/inview-club/workshops/tree/main/2026/04-ci-cd/basic) взяты из воркшопа. Использую GitHub-hosted runner Ubuntu и Go 1.25. Регистрация GitLab Runner при таком выборе не нужна.

При push параллельно идут тесты и gofmt. Оставил исходную ошибку форматирования в main.go для демонстрации continue-on-error. Исправление — `gofmt -w *.go`. Сборка зависит от тестов. Бинарник сохраняется по BUILD_PATH, следующая job скачивает его и возвращает право исполнения. На IaC запуск автоматический. Для ручного запуска на main перенесите workflow вместе с lab4 в main и выберите Actions → Go statistics → Run workflow → main. Ручной запуск повторяет весь pipeline.

Локально из lab4 выполните `go test ./... && go build -o bin/stats . && ./bin/stats 1 2 3 4 5`. Ожидаются пять чисел, сумма 15, среднее 3.00.

[Прогон с успешными test, build и deploy](https://github.com/VAPPROSS2/IaC/actions/runs/52542883195). Для сборки внутри контейнера отключена запись VCS-метаданных через -buildvcs=false.

## Тесты, загрузка артефакта и результат запуска

Скриншот терминала с фрагментами [журнала GitHub Actions №52543326765](https://github.com/VAPPROSS2/IaC/actions/runs/52543326765).

![Тесты, загрузка артефакта и результат запуска](check.png)
