#!/usr/bin/env bash
set -euo pipefail

# Encrypted PostgreSQL restore verification script for [BRAND_NAME].
# Usage: BACKUP_PASSPHRASE=... TARGET_DATABASE_URL=... ./infra/backups/restore.sh <backup.dump.enc>

BACKUP_FILE="${1:?Path to .dump.enc required}"
: "${TARGET_DATABASE_URL:?TARGET_DATABASE_URL must be set}"
: "${BACKUP_PASSPHRASE:?BACKUP_PASSPHRASE must be set}"

if [ -f "${BACKUP_FILE}.sha256" ]; then
  sha256sum -c "${BACKUP_FILE}.sha256"
fi

openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass env:BACKUP_PASSPHRASE -in "$BACKUP_FILE" \
  | pg_restore --no-owner --no-acl --exit-on-error --dbname="$TARGET_DATABASE_URL"

echo "Restore completed into target database."
