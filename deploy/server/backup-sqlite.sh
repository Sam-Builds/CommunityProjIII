#!/usr/bin/env bash
set -euo pipefail

DB_PATH="${1:-/var/lib/shoppos/shoppos.db}"
BACKUP_DIR="${2:-/var/backups/shoppos}"
RETENTION_DAYS="${3:-14}"

mkdir -p "$BACKUP_DIR"

if [[ ! -f "$DB_PATH" ]]; then
  echo "Database not found: $DB_PATH" >&2
  exit 1
fi

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="$BACKUP_DIR/shoppos-${STAMP}.db"

# Use Python's sqlite3 online backup API (safe with WAL/active connections, no extra CLI needed)
python3 - "$DB_PATH" "$OUT_FILE" <<'PY'
import sqlite3, sys
src_path, dst_path = sys.argv[1], sys.argv[2]
with sqlite3.connect(src_path) as src, sqlite3.connect(dst_path) as dst:
    src.backup(dst)
PY

chmod 600 "$OUT_FILE"
find "$BACKUP_DIR" -name 'shoppos-*.db' -type f -mtime +"$RETENTION_DAYS" -delete
echo "Backup created: $OUT_FILE"
