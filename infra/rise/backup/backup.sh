#!/bin/sh
# Nightly backup of the Rise database (Technical Design, section 11).
# - Always: custom-format pg_dump in /backups, kept BACKUP_RETENTION_DAYS days.
# - Off-site: copied to Cloudflare R2 only when encrypted (BACKUP_AGE_RECIPIENT) and R2 keys are set.
set -eu

stamp=$(date -u +%Y%m%dT%H%M%SZ)
file="/backups/rise-${stamp}.dump"

pg_dump --format=custom --compress=6 --file="$file"
echo "backup: wrote $file ($(du -h "$file" | cut -f1))"

if [ -n "${BACKUP_AGE_RECIPIENT:-}" ] && [ -n "${R2_ACCOUNT_ID:-}" ] && [ -n "${R2_ACCESS_KEY_ID:-}" ] && [ -n "${R2_SECRET_ACCESS_KEY:-}" ]; then
  age --recipient "$BACKUP_AGE_RECIPIENT" --output "$file.age" "$file"
  RCLONE_CONFIG_R2_TYPE=s3 \
  RCLONE_CONFIG_R2_PROVIDER=Cloudflare \
  RCLONE_CONFIG_R2_ACCESS_KEY_ID="$R2_ACCESS_KEY_ID" \
  RCLONE_CONFIG_R2_SECRET_ACCESS_KEY="$R2_SECRET_ACCESS_KEY" \
  RCLONE_CONFIG_R2_ENDPOINT="https://${R2_ACCOUNT_ID}.r2.cloudflarestorage.com" \
  rclone copyto "$file.age" "r2:${R2_BUCKET}/database/$(basename "$file").age"
  rm -f "$file.age"
  echo "backup: copied encrypted backup to R2 bucket ${R2_BUCKET}"
else
  echo "backup: off-site copy skipped (R2 keys or encryption recipient not configured)"
fi

find /backups -name 'rise-*.dump' -mtime +"${BACKUP_RETENTION_DAYS:-14}" -delete
