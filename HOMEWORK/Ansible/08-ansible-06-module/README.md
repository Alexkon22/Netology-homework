# Домашнее задание к занятию 6 «Создание собственных модулей»

## Ссылки

1. Collection: https://github.com/Alexkon22/my_own_collection (тег `1.0.0`: https://github.com/Alexkon22/my_own_collection/tree/1.0.0)
2. Архив collection: [my_own_namespace-yandex_cloud_elk-1.0.0.tar.gz](./my_own_namespace-yandex_cloud_elk-1.0.0.tar.gz)
3. Модуль: https://github.com/Alexkon22/my_own_collection/blob/main/plugins/modules/my_own_module.py
4. Роль: https://github.com/Alexkon22/my_own_collection/tree/main/roles/create_file

<details>
<summary>Подготовка к выполнению</summary>

1. Создан публичный репозиторий `my_own_collection`.
2. Склонирован репозиторий Ansible. На хосте Python 3.9, а ветка `devel` требует Python 3.11+, поэтому использована ветка `stable-2.15`:

```
git clone --branch stable-2.15 --depth 1 https://github.com/ansible/ansible.git
cd ansible
python3 -m venv venv
. venv/bin/activate
pip install -r requirements.txt
. hacking/env-setup
```

3. Проверка окружения:

```
ansible [core 2.15.13.post0] (stable-2.15 c89e95163f)
  ansible python module location = /root/ansible-06/ansible/lib/ansible
  executable location = /root/ansible-06/ansible/bin/ansible
  python version = 3.9.25 (/root/ansible-06/ansible/venv/bin/python)
  jinja version = 3.1.6
```

</details>

<details>
<summary>Шаги 1–3. Модуль my_own_module</summary>

1. Создан файл `lib/ansible/modules/my_own_module.py`.
2. Модуль принимает параметры `path` (обязательный) и `content` (по умолчанию пустая строка).
3. Логика:
   - если файл существует и его содержимое совпадает с `content` — `changed: false`;
   - иначе файл записывается и возвращается `changed: true`;
   - поддерживается `check_mode`;
   - ошибки чтения/записи возвращаются через `fail_json`.

</details>

<details>
<summary>Шаг 4. Проверка модуля локально</summary>

```
echo '{"ANSIBLE_MODULE_ARGS": {"path": "/tmp/test.txt", "content": "Hello Netology"}}' > payload.json
python -m ansible.modules.my_own_module payload.json
```

Первый запуск:

```
{"changed": true, "path": "/tmp/test.txt", "content": "Hello Netology", "uid": 0, "gid": 0, "owner": "root", "group": "root", "mode": "0644", "state": "file", "secontext": "unconfined_u:object_r:user_tmp_t:s0", "size": 14, "invocation": {"module_args": {"path": "/tmp/test.txt", "content": "Hello Netology"}}}
```

Второй запуск:

```
{"changed": false, "path": "/tmp/test.txt", "content": "Hello Netology", "uid": 0, "gid": 0, "owner": "root", "group": "root", "mode": "0644", "state": "file", "secontext": "unconfined_u:object_r:user_tmp_t:s0", "size": 14, "invocation": {"module_args": {"path": "/tmp/test.txt", "content": "Hello Netology"}}}
```

```
cat /tmp/test.txt
Hello Netology
```

Скриншот:

![Шаг 4](../Zadaniye2/scrin/ans_1.png)

</details>

<details>
<summary>Шаги 5–6. Single task playbook и проверка на идемпотентность</summary>

1. Playbook `site.yml`:

```yaml
---
- name: Test my_own_module
  hosts: localhost
  gather_facts: false
  tasks:
    - name: Create text file
      my_own_module:
        path: /tmp/netology.txt
        content: "Hello from my_own_module"
```

2. Повторный запуск `ansible-playbook site.yml`:

```
PLAY [Test my_own_module] ******************************************************

TASK [Create text file] ********************************************************
ok: [localhost]

PLAY RECAP *********************************************************************
localhost                  : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

```
cat /tmp/netology.txt
Hello from my_own_module
```

Скриншот:

![Шаг 6](../Zadaniye2/scrin/ans_2.png)

</details>

<details>
<summary>Шаги 7–12. Collection</summary>

1. Выход из виртуального окружения: `deactivate`.
2. Инициализация collection:

```
ansible-galaxy collection init my_own_namespace.yandex_cloud_elk
- Collection my_own_namespace.yandex_cloud_elk was created successfully
```

3. Модуль перенесён в `plugins/modules/my_own_module.py`.
4. Создана роль `roles/create_file` с одной задачей и default всех параметров модуля:

```yaml
# defaults/main.yml
---
create_file_path: /tmp/collection_file.txt
create_file_content: "Hello from collection"
```

```yaml
# tasks/main.yml
---
- name: Create text file with my_own_module
  my_own_namespace.yandex_cloud_elk.my_own_module:
    path: "{{ create_file_path }}"
    content: "{{ create_file_content }}"
```

5. Playbook для использования роли `playbooks/site.yml`:

```yaml
---
- name: Use create_file role from collection
  hosts: localhost
  gather_facts: false
  roles:
    - my_own_namespace.yandex_cloud_elk.create_file
```

6. Заполнены `galaxy.yml` и `README.md`, collection выложена в репозиторий, поставлен тег `1.0.0`:

```
To https://github.com/Alexkon22/my_own_collection.git
 * [new branch]      main -> main
To https://github.com/Alexkon22/my_own_collection.git
 * [new tag]         1.0.0 -> 1.0.0
```

</details>

<details>
<summary>Шаги 13–14. Сборка архива</summary>

```
ansible-galaxy collection build
mkdir -p ~/ansible-06/test-collection
mv my_own_namespace-yandex_cloud_elk-1.0.0.tar.gz ~/ansible-06/test-collection/
cp playbooks/site.yml ~/ansible-06/test-collection/
cd ~/ansible-06/test-collection && ls
my_own_namespace-yandex_cloud_elk-1.0.0.tar.gz  site.yml
```

</details>

<details>
<summary>Шаг 15. Установка collection из локального архива</summary>

```
ansible-galaxy collection install my_own_namespace-yandex_cloud_elk-1.0.0.tar.gz
Starting galaxy collection install process
Process install dependency map
Starting collection install process
Installing 'my_own_namespace.yandex_cloud_elk:1.0.0' to '/root/.ansible/collections/ansible_collections/my_own_namespace/yandex_cloud_elk'
my_own_namespace.yandex_cloud_elk:1.0.0 was installed successfully
```

Скриншот:

![Шаг 15](../Zadaniye2/scrin/ans_3.png)

</details>

<details>
<summary>Шаг 16. Запуск playbook</summary>

Первый запуск:

```
PLAY [Use create_file role from collection] ************************************

TASK [my_own_namespace.yandex_cloud_elk.create_file : Create text file with my_own_module] ***
changed: [localhost]

PLAY RECAP *********************************************************************
localhost                  : ok=1    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Повторный запуск:

```
PLAY [Use create_file role from collection] ************************************

TASK [my_own_namespace.yandex_cloud_elk.create_file : Create text file with my_own_module] ***
ok: [localhost]

PLAY RECAP *********************************************************************
localhost                  : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

```
cat /tmp/collection_file.txt
Hello from collection
```

Скриншот:

![Шаг 16](../Zadaniye2/scrin/ans_4.png)

</details>
