# Домашнее задание 08-ansible-03-yandex «Использование Ansible»

Playbook и README: [08-ansible-03-yandex](./08-ansible-03-yandex/)

Тег: `08-ansible-03-yandex`

<details>
<summary>Задание 1–4. Play для LightHouse, inventory prod.yml</summary>

1. Добавлен play `Install LightHouse`: nginx + unzip, скачивание и распаковка LightHouse, конфиг nginx из шаблона `templates/nginx.conf.j2`, запуск nginx.
2. Использованы модули `get_url`, `template`, `yum`, `unarchive`, `service`.
3. Подготовлен inventory `inventory/prod.yml` с хостами clickhouse-01, vector-01, lighthouse-01 (ВМ в Yandex Cloud, созданы Terraform).
4. Проверка: LightHouse открывается в браузере и показывает записи из `logs.vector_logs`, которые пишет Vector.

</details>

<details>
<summary>Задание 5. ansible-lint</summary>

```
$ ansible-lint site.yml
Passed: 0 failure(s), 0 warning(s) on 1 files. Last profile that met the validation criteria was 'production'.
```

</details>

<details>
<summary>Задание 6. Запуск с --check</summary>

```
$ ansible-playbook site.yml --check
PLAY RECAP
clickhouse-01 : ok=4  changed=0  unreachable=0  failed=0  skipped=3  rescued=1  ignored=0
lighthouse-01 : ok=5  changed=0  unreachable=0  failed=0  skipped=1  rescued=0  ignored=0
vector-01     : ok=5  changed=0  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
```

</details>

<details>
<summary>Задание 7. Первый запуск с --diff</summary>

```
$ ansible-playbook site.yml --diff
PLAY RECAP
clickhouse-01 : ok=8  changed=1  unreachable=0  failed=0  skipped=0  rescued=1  ignored=0
lighthouse-01 : ok=7  changed=6  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
vector-01     : ok=6  changed=5  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
```

</details>

<details>
<summary>Задание 8. Повторный запуск с --diff (идемпотентность)</summary>

```
$ ansible-playbook site.yml --diff
PLAY RECAP
clickhouse-01 : ok=8  changed=0  unreachable=0  failed=0  skipped=0  rescued=1  ignored=0
lighthouse-01 : ok=5  changed=0  unreachable=0  failed=0  skipped=1  rescued=0  ignored=0
vector-01     : ok=5  changed=0  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
```

Повторный запуск не вносит изменений (`changed=0`), playbook идемпотентен.

</details>

<details>
<summary>Задание 9–10. README и тег</summary>

1. README с описанием playbook, параметров и тегов: [README.md](./08-ansible-03-yandex/README.md)
2. Тег `08-ansible-03-yandex` проставлен.

</details>
