# Rise staging stack

Runs on the shared VPS in `/opt/rise`, behind the edge proxy (`../edge`).

| Container | Purpose |
| --- | --- |
| `caddy` | HTTPS for `rise-api.`, `rise-merchant.`, `rise-admin.` and `rise.` on `RISE_DOMAIN`; no published ports |
| `core` | Rise Core (Spring Boot), built from `core/` |
| `postgres` | PostgreSQL 16 with PostGIS |
| `redis` | Locks, rate limits, cache |
| `sftp` | Bank drop folder (not published until the bank connects) |

## First setup

```sh
docker network create edge            # once per server, shared with the edge proxy
cd /opt/rise/infra/rise
cp .env.example .env                  # then replace the secrets:
sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 24)/" .env
sed -i "s/^REDIS_PASSWORD=.*/REDIS_PASSWORD=$(openssl rand -hex 24)/" .env
chmod 600 .env
docker compose up -d --build
```

## Checks

```sh
docker compose ps                                              # all services healthy
curl -s https://rise-api.91-108-113-173.sslip.io/actuator/health   # {"status":"UP"}
curl -s https://rise-api.91-108-113-173.sslip.io/api/v1/public/ping
```

Until CI deploys images (Sprint 1, task S1-08), the core image is built on the server from the copied source.
