# MoSeguros change needed for the shared edge proxy

MoSeguros (QA stack in `/opt/moseguros/infra`) used to publish port 443 from its own Caddy. With the edge proxy in place, its Caddy must instead join the `edge` network. The same change must be committed to the MoSeguros repository, or the next MoSeguros deploy will bring back `443:443`, fail to start its Caddy (the edge holds the port) and take the QA sites offline.

## Change in `infra/compose.qa.yml` (service `caddy`)

```diff
   caddy:
     image: caddy:2-alpine
     environment:
       QA_DOMAIN: ${QA_DOMAIN:?QA_DOMAIN no .env}
       QA_USER: ${QA_USER:?QA_USER no .env}
       QA_PASSWORD_HASH: ${QA_PASSWORD_HASH:?QA_PASSWORD_HASH no .env}
-    ports:
-      - "443:443"
+    # Port 443 belongs to the shared edge proxy (/opt/edge), which forwards MoSeguros hostnames here.
+    networks:
+      default:
+      edge:
+        aliases: [moseguros-caddy]
     volumes:
```

And at the end of the file:

```diff
+networks:
+  edge:
+    external: true
```

Nothing else changes: the Caddyfile, certificates and CI workflows stay as they are.

## Rollback

Restore `compose.qa.yml.bak-edge` over `compose.qa.yml`, stop the edge (`cd /opt/edge && docker compose down`) and run:

```sh
cd /opt/moseguros/infra
docker compose -f docker-compose.yml -f compose.qa.yml up -d --no-deps caddy
```
