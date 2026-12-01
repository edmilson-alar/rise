# Architecture decision records

Each decision from the R1 Technical Design gets its own record here during Sprint 1. Until then, this index lists them.

| ID | Decision |
| --- | --- |
| T1 | Build Rise Core fresh on Java 21 and Spring Boot, reusing the old Phakela code only as a reference |
| T2 | Modular monolith (Spring Modulith), one PostgreSQL database with a schema per module |
| T3 | PostgreSQL with PostGIS |
| T4 | Contract-first OpenAPI with generated server interfaces and clients |
| T5 | One GitHub monorepo, GitHub Actions, GitHub Container Registry |
| T6 | Docker Compose on a VPS, Caddy for TLS, Cloudflare R2 for files and backups |
| T7 | Google Maps Platform for geocoding, places and routes |
| T8 | Durable events for cross-module reactions |
| T9 | Every external provider behind a port with a fake adapter |
| T10 | Selawik typeface in apps and web; Segoe UI for print |
| T11 | No masked calling in R1; customer number shown to the assigned courier during delivery only, each reveal logged |
| T12 | Current VPS is staging; a new production VPS is set up during M4 |
| T13 | App IDs `mz.co.rise.*`; staging on `*.91-108-113-173.sslip.io`; production domain before M4 |
| T14 | Reference payments on InterBancos: Rise generates references; MEPS and BMEPS readers; BMEPS every 5 minutes |
| T15 | Shared edge proxy on the VPS: an SNI router owns port 443 and forwards each hostname, still encrypted, to its project's Caddy |
