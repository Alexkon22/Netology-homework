# 08-ansible-03-yandex

Playbook `site.yml` устанавливает стек сбора логов на 3 ВМ в Yandex Cloud (AlmaLinux 9):

`Vector` → `ClickHouse` ← `LightHouse` (веб-интерфейс)

ВМ создаются Terraform-ом из папки `terraform/`.

## Инвентарь

`inventory/prod.yml`, группы:

| Группа | Хост | Что ставится |
|---|---|---|
| clickhouse | clickhouse-01 | ClickHouse |
| vector | vector-01 | Vector (подключение через ClickHouse как jump host) |
| lighthouse | lighthouse-01 | Nginx + LightHouse |

## Что делает playbook

1. **Install Clickhouse**
   - скачивает rpm-пакеты ClickHouse (block/rescue для `common-static`);
   - устанавливает пакеты;
   - кладёт `listen.xml` из шаблона, чтобы ClickHouse слушал сеть;
   - запускает сервис и включает автозапуск;
   - создаёт базу `logs` и таблицу `logs.vector_logs`.
2. **Install Vector**
   - скачивает и устанавливает rpm Vector;
   - кладёт конфиг `/etc/vector/vector.yaml` из шаблона `templates/vector.yaml.j2` (источник `demo_logs` → sink `clickhouse`);
   - запускает сервис, при изменении конфига перезапускает его (handler).
3. **Install LightHouse**
   - устанавливает `nginx` и `unzip`;
   - скачивает и распаковывает LightHouse в `/usr/share/nginx/html`;
   - кладёт `/etc/nginx/nginx.conf` из шаблона `templates/nginx.conf.j2`;
   - запускает nginx, при изменении конфига делает reload (handler).

## Параметры (group_vars)

| Переменная | Файл | Назначение |
|---|---|---|
| `clickhouse_version` | `group_vars/clickhouse/vars.yml` | версия ClickHouse |
| `clickhouse_packages` | `group_vars/clickhouse/vars.yml` | список пакетов ClickHouse |
| `vector_version` | `group_vars/vector/vars.yml` | версия Vector |
| `lighthouse_url` | `group_vars/lighthouse/vars.yml` | откуда качать LightHouse |
| `lighthouse_dir` | `group_vars/lighthouse/vars.yml` | каталог LightHouse (root для nginx) |

## Теги

Теги в playbook не используются. Запуск отдельной части через `--limit`, например:
`ansible-playbook site.yml --limit lighthouse`

## Запуск

    ansible-lint site.yml
    ansible-playbook site.yml --check
    ansible-playbook site.yml --diff

LightHouse: `http://<lighthouse_ip>/#http://<clickhouse_ip>:8123/?user=default`
