#  Кононенко Александр Домашнее задание к занятию 4 «Работа с roles»

## Ссылки на репозитории

1. Роль `vector-role` (тег `1.0.0`): https://github.com/Alexkon22/vector-role
2. Роль `lighthouse-role` (тег `1.0.0`): https://github.com/Alexkon22/lighthouse-role
3. Репозиторий с playbook: https://github.com/Alexkon22/Netology-homework/tree/main/HOMEWORK/Ansible/Zadaniye2

## Основная часть

<details>
<summary>1. Установка роли ClickHouse через requirements.yml</summary>

1. Создан файл `requirements.yml` с ролью `AlexeySetevoi/ansible-clickhouse` версии `1.13`, а после публикации собственных ролей туда добавлены `vector-role` (`1.0.0`) и `lighthouse-role` (`1.0.0`).
2. Проверка установки ролей командой `ansible-galaxy role install -r requirements.yml -p roles`:

```text
Starting galaxy role install process
- extracting clickhouse to /tmp/test-roles/clickhouse
- clickhouse (1.13) was installed successfully
- extracting vector-role to /tmp/test-roles/vector-role
- vector-role (1.0.0) was installed successfully
- extracting lighthouse-role to /tmp/test-roles/lighthouse-role
- lighthouse-role (1.0.0) was installed successfully
```

</details>

<details>
<summary>2. Создание и публикация ролей vector-role и lighthouse-role</summary>

1. С помощью `ansible-galaxy role init` создана структура ролей `vector-role` и `lighthouse-role`.
2. Переменные разделены между `defaults/main.yml` (переопределяемые параметры: версии, URL, порты, пакеты, имя базы и таблицы) и `vars/main.yml` (пути к конфигам и имена сервисов).
3. В обеих ролях описаны `README.md`, `meta/main.yml`, `tasks/main.yml`, `handlers/main.yml` и шаблоны в `templates/`.
4. Обе роли проверены `ansible-lint` (профиль `production`, без ошибок; для имени `vector-role` с дефисом добавлено исключение `role-name` в `.ansible-lint`).
5. Роли выложены в отдельные публичные репозитории с семантическим тегом `1.0.0`:
   - https://github.com/Alexkon22/vector-role
   - https://github.com/Alexkon22/lighthouse-role

</details>

<details>
<summary>3. Переработка site.yml, настройка ClickHouse и проверка идемпотентности</summary>

1. `site.yml` переписан на использование трёх ролей: `clickhouse`, `vector-role` и `lighthouse-role`.
2. В `group_vars/clickhouse/vars.yml` заданы параметры для роли `clickhouse` v1.13:
   - `clickhouse_version: "22.3.3.44"`
   - `clickhouse_repo_key` (в версии 1.13 этой переменной не хватает для RHEL-систем)
   - `clickhouse_listen_host_default: []` и `clickhouse_listen_host_custom: ["0.0.0.0"]`
   - `clickhouse_networks_default` с `0.0.0.0/0` для доступа Vector и LightHouse
   - `clickhouse_dbs_custom: [{ name: logs }]`
3. В `site.yml` добавлены:
   - `pre_tasks` для установки неподписанных RPM-пакетов ClickHouse `22.3.3.44` без изменения сторонней роли;
   - задача `Create table for vector logs` после роли `clickhouse`, так как роль создаёт базу `logs`, но не создаёт таблицы.
4. Первый запуск `ansible-playbook site.yml`:

```text
PLAY RECAP *********************************************************************
clickhouse-01              : ok=27   changed=1    unreachable=0    failed=0    skipped=10   rescued=0    ignored=0
lighthouse-01              : ok=7    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
vector-01                  : ok=6    changed=5    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

5. Повторный запуск `ansible-playbook site.yml --diff` (проверка идемпотентности) и проверка записи логов в ClickHouse:

```text
PLAY RECAP *********************************************************************
clickhouse-01              : ok=27   changed=0    unreachable=0    failed=0    skipped=10   rescued=0    ignored=0
lighthouse-01              : ok=5    changed=0    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
vector-01                  : ok=5    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0

clickhouse-01 | CHANGED | rc=0 >>
105
```

</details>
