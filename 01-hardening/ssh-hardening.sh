#!/bin/bash

# Цель: базовая защита SSH-доступа на Debian/Ubuntu сервере.
# Запускать с правами root): sudo bash ssh-hardening.sh

set -e

SSH_CONFIG="/etc/ssh/sshd_config"
BACKUP="/etc/ssh/sshd_config.backup-$(date +%Y%m%d-%H%M%S)"

echo "[*] Создание резервной копии конфига: $BACKUP"
cp "$SSH_CONFIG" "$BACKUP"

echo "[*] Отключение входа под root по SSH"
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' "$SSH_CONFIG"

echo "[*] Отключение входа по паролю (только по ключу)"
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' "$SSH_CONFIG"

echo "[*] Ограничение числа неудачных попыток авторизации"
sed -i 's/^#\?MaxAuthTries.*/MaxAuthTries 3/' "$SSH_CONFIG"

echo "[*] Отключение пустых паролей"
sed -i 's/^#\?PermitEmptyPasswords.*/PermitEmptyPasswords no/' "$SSH_CONFIG"

echo "[*] Проверка синтаксиса конфига перед перезапуском"
sshd -t

echo "[*] Перезапуск службы SSH"
systemctl restart sshd

echo "[+] Готово. Резервная копия сохранена в $BACKUP"
echo "[!] Важно: убедись, что у тебя настроен вход по SSH-ключу, прежде чем закрывать текущую сессию."
