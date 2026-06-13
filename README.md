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