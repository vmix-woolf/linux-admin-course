# linux-admin-course

## Опис

Репозиторій містить Bash-скрипт `install_dev_tools.sh` для автоматичного встановлення інструментів розробки:

- Docker
- Docker Compose
- Python 3.9+
- Django

Скрипт перевіряє, чи інструмент уже встановлений у системі, і не повторює встановлення без потреби.

## Підтримувані системи

Скрипт перевірено на:

- macOS Tahoe
- Ubuntu / Debian

На Windows скрипт можна запускати через WSL з Ubuntu або Debian.

## Запуск

```bash
chmod u+x install_dev_tools.sh
./install_dev_tools.sh
```

## Перевірка на macOS

```bash
docker --version
docker compose version
python3 --version
python3 -m pip --version
python3 -m django --version
```

Результат:

```text
Docker version 29.5.3, build d1c06ef
Docker Compose version v5.1.4
Python 3.14.5
pip 26.1.1 from /opt/homebrew/lib/python3.14/site-packages/pip (python 3.14)
6.0.6
```