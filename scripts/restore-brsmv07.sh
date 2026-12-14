#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Использование: $0 <файл-дампа> [имя-базы-восстановления]" >&2
    exit 1
fi

dump=$1
target=${2:-confectionery_brsmv07_restore}
DB_HOST=${DB_HOST:-localhost}
DB_PORT=${DB_PORT:-5432}
DB_USER=${DB_USER:-voix}

if [ ! -f "$dump" ]; then
    echo "Дамп $dump не найден" >&2
    exit 1
fi

if [ -f "$dump.sha256" ]; then
    expected=$(cut -d' ' -f1 "$dump.sha256")
    actual=$(sha256sum "$dump" | cut -d' ' -f1)
    if [ "$expected" != "$actual" ]; then
        echo "Контрольная сумма $dump не совпала, восстановление отменено" >&2
        exit 1
    fi
fi

pg_restore -l "$dump" > /dev/null

dropdb -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" --if-exists "$target"
createdb -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" "$target"
pg_restore -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$target" --no-owner --exit-on-error "$dump"

psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$target" -tAc "
SELECT 'items=' || (SELECT count(*) FROM brsmv07.items)
    || ' sales=' || (SELECT count(*) FROM brsmv07.sales)
    || ' staff=' || (SELECT count(*) FROM brsmv07.staff)
    || ' categories=' || (SELECT count(*) FROM brsmv07.categories);"
