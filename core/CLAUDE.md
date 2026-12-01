# core: Rise Core (Spring Boot)

- Java 21, Spring Boot, Gradle (Kotlin DSL). Base package `mz.rise.core`.
- One folder per module: `identity`, `partners`, `catalog`, `customers`, `ordering`, `payments`, `dispatch`, `money`, `support`, `notifications`, `platform`.
- Inside a module: `api` (public interfaces, DTOs, events), `internal` (entities, repositories, implementation), `web` (controllers).
- Database migrations: `src/main/resources/db/migration`, named `V<yyyy>_<mm>_<dd>_<nnn>__<module>_<what>.sql`. Never edit a merged migration.
- Tables live in the module's schema (`ordering.customer_order`), never in `public`.
- Configuration comes from environment variables (`RISE_DB_URL`, `RISE_REDIS_HOST`, ...); never hard-code values or secrets.
- Build: `docker build -t rise-core .` from this folder, or `gradle check` with JDK 21.
