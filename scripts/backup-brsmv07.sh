#!/usr/bin/env bash
set -euo pipefail

STUDENT_KEY=${STUDENT_KEY:-Brsmv07}
DB_NAME=${DB_NAME:-confectionery_brsmv07}
DB_HOST=${DB_HOST:-localhost}
DB_PORT=${DB_PORT:-5432}
DB_USER=${DB_USER:-voix}
KEEP_DAYS=${KEEP_DAYS:-14}
DEST=${DEST:-/mnt/gapou-backups/IT/backups/DB_${STUDENT_KEY}}

stamp=$(date +%Y%m%d-%H%M%S)
full="$DEST/full_${STUDENT_KEY}_${stamp}.dump"

log() {
    printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

if ! mountpoint -q "$(dirname "$DEST")" 2>/dev/null; then
    log "ВНИМАНИЕ: $(dirname "$DEST") не смонтирован, проверь сетевой носитель"
fi

mkdir -p "$DEST"

log "Старт полного бэкапа $DB_NAME по ключу $STUDENT_KEY"
pg_dump -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -Fc -Z 6 -f "$full" "$DB_NAME"
sha256sum "$full" > "$full.sha256"
pg_restore -l "$full" > /dev/null
size=$(du -h "$full" | cut -f1)
log "Готово: $full ($size)"

find "$DEST" -maxdepth 1 -name "full_${STUDENT_KEY}_*.dump" -mtime +"$KEEP_DAYS" -print -delete
find "$DEST" -maxdepth 1 -name "full_${STUDENT_KEY}_*.dump.sha256" -mtime +"$KEEP_DAYS" -print -delete

find "$DEST" -maxdepth 1 -name "wal_${STUDENT_KEY}_*.tar.gz" -mtime +"$KEEP_DAYS" -print -delete

log "Ротация завершена, глубина хранения ${KEEP_DAYS} дней"
