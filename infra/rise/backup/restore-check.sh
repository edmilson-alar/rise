#!/bin/sh
# Restores the newest local backup into a throw-away database and checks it (NFR-12 restore test).
# Usage: docker compose exec backup restore-check.sh
set -eu

latest=$(ls -1t /backups/rise-*.dump | head -1)
check_db="rise_restore_check"

psql -d postgres -qc "DROP DATABASE IF EXISTS ${check_db}"
psql -d postgres -qc "CREATE DATABASE ${check_db}"
pg_restore --dbname="$check_db" --no-owner "$latest"

schemas=$(psql -d "$check_db" -tAc "select count(*) from information_schema.schemata where schema_name in ('identity','partners','catalog','customers','ordering','payments','dispatch','money','support','notifications','platform')")
migrations=$(psql -d "$check_db" -tAc "select count(*) from flyway_schema_history where success")
psql -d postgres -qc "DROP DATABASE ${check_db}"

echo "restore-check: ${latest} restored; ${schemas}/11 module schemas, ${migrations} migrations"
[ "$schemas" = "11" ]
