# Edge proxy (shared by all projects on the VPS)

`nginx` in stream mode owns port 443. It reads the hostname from the TLS handshake (SNI) and forwards the connection, still encrypted, to the matching project's Caddy on the Docker network `edge`. Each project keeps its own Caddy and its own certificates; renewals work through the edge because Caddy uses the TLS-ALPN challenge on port 443.

| Hostname | Goes to |
| --- | --- |
| `rise*.…` | `rise-caddy:443` (Rise stack, `/opt/rise/infra/rise`) |
| anything else | `moseguros-caddy:443` (MoSeguros QA stack, `/opt/moseguros/infra`) |

## Adding a project

1. Attach the project's Caddy to the external network `edge` with an alias, and remove its own `443` port mapping.
2. Add a line to the `map` in `nginx.conf` and run `docker compose exec sni nginx -s reload`.

## Limitation

The project Caddys see the edge's address as the client IP. If a project needs real client IPs (rate limiting, logs), enable the PROXY protocol here (`proxy_protocol on;`) and in that project's Caddy at the same time.

## Rollback

`docker compose down` here, then restore the project's own `443:443` mapping and recreate its Caddy (see `../moseguros/README.md`).
