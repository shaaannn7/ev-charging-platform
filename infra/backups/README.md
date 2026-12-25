# Encrypted Backups & Restore Verification (`SPEC.md` §4, §11 Phase 11)

- `backup.sh`: Streams `pg_dump --format=custom` through OpenSSL `aes-256-cbc` (`-pbkdf2 -iter 200000 -salt`) and writes a `.sha256` checksum.
- `restore.sh`: Verifies checksum (if present), decrypts via env passphrase, and runs `pg_restore --exit-on-error` into a target database.
- Local `.dump`, `.sql`, and `.enc` files are gitignored. Never commit backups or passphrases.
- Full backup/restore drill executes in Phase 11 against a fresh temporary database.
