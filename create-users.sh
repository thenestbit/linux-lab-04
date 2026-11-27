#!/bin/bash
set -euo pipefail

if (( EUID != 0 )); then
    echo 'Запустите скрипт от root.' >&2
    exit 1
fi

if (( $# != 2 )) || [[ ! $1 =~ ^[0-9]{1,6}$ || ! $2 =~ ^[0-9]{1,6}$ ]]; then
    echo 'Использование: create-users.sh КОЛИЧЕСТВО НАЧАЛЬНЫЙ_НОМЕР' >&2
    exit 2
fi

count=$((10#$1))
start=$((10#$2))
if (( count < 1 )); then
    echo 'Количество должно быть больше нуля.' >&2
    exit 2
fi

for ((i = start; i < start + count; i++)); do
    if getent passwd "u$i" >/dev/null; then
        printf 'Пользователь u%d уже существует.\n' "$i" >&2
        exit 1
    fi
done

for ((i = start; i < start + count; i++)); do
    useradd -m -s /bin/bash "u$i"
    printf 'u%d:DerParol%d\n' "$i" "$i" | chpasswd
    printf 'Создан пользователь u%d\n' "$i"
done
