#!/bin/bash

set -e

APT_UPDATED=false

# Визначаємо операційну систему
detect_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macos"
    else
        OS="linux"
    fi
}

# Оновлюємо список пакетів один раз
update_apt_once() {
    if [ "$APT_UPDATED" = false ]; then
        echo "Оновлення списку пакетів..."
        sudo apt update
        APT_UPDATED=true
    fi
}

# Перевіряємо наявність команди в системі
is_installed() {
    command -v "$1" >/dev/null 2>&1
}

# Перевіряємо, чи встановлено Python 3.9 або новіший
is_python_39_or_newer() {
    if ! is_installed python3; then
        return 1
    fi

    python3 - <<'PYTHON_CHECK'
import sys
exit(0 if sys.version_info >= (3, 9) else 1)
PYTHON_CHECK
}

# Встановлюємо Docker на macOS
install_docker_macos() {
    if is_installed docker; then
        echo "Docker вже встановлено: $(docker --version)"
        return
    fi

    echo "Встановлення Docker..."
    brew install --cask docker
}

# Перевіряємо Docker Compose на macOS
install_docker_compose_macos() {
    if docker compose version >/dev/null 2>&1; then
        echo "Docker Compose вже встановлено: $(docker compose version)"
        return
    fi

    echo "Docker Compose встановлюється разом із Docker Desktop."
}

# Встановлюємо Python на macOS
install_python_macos() {
    if is_python_39_or_newer; then
        echo "Python вже встановлено: $(python3 --version)"
        return
    fi

    echo "Встановлення Python..."
    brew install python
}

# Встановлюємо pip на macOS
install_pip_macos() {
    if python3 -m pip --version >/dev/null 2>&1; then
        echo "pip вже встановлено: $(python3 -m pip --version)"
        return
    fi

    echo "Встановлення pip..."
    python3 -m ensurepip --upgrade || brew install python
}

# Встановлюємо Docker на Ubuntu/Debian
install_docker_linux() {
    if is_installed docker; then
        echo "Docker вже встановлено: $(docker --version)"
        return
    fi

    echo "Встановлення Docker..."

    update_apt_once

    sudo apt install -y \
        ca-certificates \
        curl \
        gnupg \
        lsb-release

    sudo install -m 0755 -d /etc/apt/keyrings

    curl -fsSL "https://download.docker.com/linux/$(. /etc/os-release && echo "$ID")/gpg" | \
        sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

    sudo chmod a+r /etc/apt/keyrings/docker.gpg

    echo \
        "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$(. /etc/os-release && echo "$ID") \
        $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
        sudo tee /etc/apt/sources.list.d/docker.list >/dev/null

    sudo apt update

    sudo apt install -y \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin
}

# Встановлюємо Docker Compose на Ubuntu/Debian
install_docker_compose_linux() {
    if docker compose version >/dev/null 2>&1; then
        echo "Docker Compose вже встановлено: $(docker compose version)"
        return
    fi

    echo "Встановлення Docker Compose..."

    update_apt_once
    sudo apt install -y docker-compose-plugin
}

# Встановлюємо Python на Ubuntu/Debian
install_python_linux() {
    if is_python_39_or_newer; then
        echo "Python вже встановлено: $(python3 --version)"
        return
    fi

    echo "Встановлення Python..."

    update_apt_once

    sudo apt install -y \
        python3 \
        python3-pip \
        python3-venv
}

# Встановлюємо pip на Ubuntu/Debian
install_pip_linux() {
    if python3 -m pip --version >/dev/null 2>&1; then
        echo "pip вже встановлено: $(python3 -m pip --version)"
        return
    fi

    echo "Встановлення pip..."

    update_apt_once
    sudo apt install -y python3-pip
}

# Встановлюємо Django через pip
install_django() {
    if python3 -m django --version >/dev/null 2>&1; then
        echo "Django вже встановлено: $(python3 -m django --version)"
        return
    fi

    echo "Встановлення Django..."

    if [ "$OS" = "macos" ]; then
        python3 -m pip install --user --break-system-packages Django
    else
        python3 -m pip install --user --break-system-packages Django || \
        python3 -m pip install --user Django
    fi
}

echo "Початок встановлення інструментів розробки..."

detect_os

if [ "$OS" = "macos" ]; then
    install_docker_macos
    install_docker_compose_macos
    install_python_macos
    install_pip_macos
else
    install_docker_linux
    install_docker_compose_linux
    install_python_linux
    install_pip_linux
fi

install_django

echo "Перевірка встановлених інструментів:"
docker --version
docker compose version
python3 --version
python3 -m pip --version
python3 -m django --version

echo "Встановлення завершено."