#!/usr/bin/env bash
set -euo pipefail

# Encrypted PostgreSQL backup script for [BRAND_NAME].
# Usage: BACKUP_PASSPHRASE=... DATABASE_URL=... ./infra/backups/backup.sh [output_dir]

OUT_DIR="${1:-./infra/backups}"
mkdir -p "$OUT_DIR"

: "${DATABASE_URL:?DATABASE_URL must be set}"
: "${BACKUP_PASSPHRASE:?BACKUP_PASSPHRASE must be set (never hardcode)}"

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="${OUT_DIR}/ev_platform_${STAMP}.dump.enc"

pg_dump --format=custom --no-owner --no-acl "$DATABASE_URL" \
  | openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt -pass env:BACKUP_PASSPHRASE -out "$OUT_FILE"

sha256sum "$OUT_FILE" > "${OUT_FILE}.sha256"
echo "Encrypted backup written: $OUT_FILE"
