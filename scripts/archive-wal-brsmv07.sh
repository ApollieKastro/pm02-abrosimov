#!/usr/bin/env bash
set -euo pipefail

src=$1
name=$2
STUDENT_KEY=${STUDENT_KEY:-Brsmv07}
KEEP_DAYS=${KEEP_DAYS:-14}
DEST=${WAL_DEST:-/mnt/gapou-backups/IT/backups/DB_${STUDENT_KEY}/wal}

if [ ! -f "$src" ]; then
    echo "WAL-файл $src не найден" >&2
    exit 1
fi

mkdir -p "$DEST"
cp "$src" "$DEST/$name.partial"
mv "$DEST/$name.partial" "$DEST/$name"
find "$DEST" -type f -name '[0-9A-F][0-9A-F]*' -mtime +"$KEEP_DAYS" -delete
exit 0
