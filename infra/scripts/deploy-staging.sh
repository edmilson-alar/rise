#!/usr/bin/env bash
# Deploys a commit of this repository to staging (S1-08, manual until the deploy key exists).
# Usage, from any machine with SSH access:  bash infra/scripts/deploy-staging.sh [git-ref]
#   git-ref defaults to origin/main. Needs the SSH alias in RISE_STAGING_HOST (default kazazana-vps).
set -euo pipefail

REF="${1:-origin/main}"
HOST="${RISE_STAGING_HOST:-kazazana-vps}"
API="https://rise-api.91-108-113-173.sslip.io"

echo "Deploying ${REF} to ${HOST}"
ssh -o BatchMode=yes "$HOST" bash -s -- "$REF" <<'REMOTE'
set -euo pipefail
REF="$1"
cd /opt/rise
git fetch --quiet origin
git checkout --quiet --detach "$REF"
echo "commit: $(git log -1 --format='%h %s')"

# Web apps: built in a throw-away Node container, then swapped into /opt/rise-web atomically
docker run --rm -v /opt/rise/apps/web:/w -w /w node:22-alpine \
  sh -c "corepack enable >/dev/null && pnpm install --frozen-lockfile --silent && pnpm -r --silent build"
mkdir -p /opt/rise-web
for app in merchant:merchant-portal admin:admin; do
  name="${app%%:*}"; src="${app#*:}"
  rm -rf "/opt/rise-web/${name:?}.new"
  cp -r "/opt/rise/apps/web/apps/${src:?}/dist" "/opt/rise-web/${name:?}.new"
  rm -rf "/opt/rise-web/${name:?}.old"
  [ -d "/opt/rise-web/${name:?}" ] && mv "/opt/rise-web/${name:?}" "/opt/rise-web/${name:?}.old"
  mv "/opt/rise-web/${name:?}.new" "/opt/rise-web/${name:?}"
done

mkdir -p /opt/rise-backups
cd infra/rise
docker compose up -d --build --remove-orphans
docker image prune -f >/dev/null
for i in $(seq 1 36); do
  [ "$(docker inspect -f '{{.State.Health.Status}}' rise-core-1)" = healthy ] && break
  sleep 5
done
docker compose ps --format 'table {{.Name}}\t{{.Status}}'
REMOTE

echo "Checking ${API}"
curl -fsS --max-time 20 "${API}/actuator/health"; echo
curl -fsS --max-time 20 "${API}/api/v1/public/ping"; echo
echo "Staging deploy finished."
