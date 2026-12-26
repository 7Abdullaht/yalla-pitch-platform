# Technical Design

**Status:** Foundation decisions approved; feature-level design is incremental.

## 1. Approved foundation

| Area | Decision |
| --- | --- |
| Repository | Simple monorepo |
| Backend | NestJS, TypeScript |
| Architecture | Modular Monolith |
| API | REST |
| Database | MySQL |
| Data access | Prisma |
| Local development | MySQL in Docker; applications run locally |
| Customer client | Flutter and Dart; Android first |
| Supervisor client | React, Vite, TypeScript; PWA |
| Authentication direction | JWT access and refresh tokens with database sessions |

## 2. Design boundaries

Each feature is designed against the applicable PRD rule IDs before implementation. Organize backend modules around business responsibilities and introduce dependencies as required by a slice. Database schema, API contracts, module boundaries, and migrations evolve with approved slices.

Authentication is an approved direction; token storage, rotation, account-status enforcement, and session invalidation remain feature-level design work under AUTH-07 and AUTH-08. The background-job strategy is deferred until needed.

Docker will support reproducible database development. Production deployment, environment configuration, and infrastructure decisions remain open until justified.

## 3. Customer Facility Discovery

Develop public visitor discovery incrementally. Use real MySQL data with development seed records while supervisor onboarding remains unimplemented.

### 3.1 Operational geography (PROF-02, DISC-03, FAC-01)

Approved on 2026-12-27 (PRD D-23), superseding the governorate design:

- Country → City → Area are separate relational tables with one-to-many relationships. A city is an operational discovery hub rather than an official administrative boundary.
- All three use integer auto-increment primary keys and required bilingual names.
- Country has a unique two-character country code (`YE` for Yemen, the only supported country in MVP).
- City has `countryId` and `isActive` (default false); Arabic names are unique within the country, using `[countryId, nameAr]`.
- Area has `cityId` and `isActive` (default false); Arabic names are unique within the city, using `[cityId, nameAr]`.
- Both relationships use restricted parent deletion and cascading key updates.
- Public `GET /countries` is implemented and supersedes the unimplemented `GET /governorates`: return Yemen with nested active cities and their active areas. Clients choose between `nameAr` and `nameEn`.
- Facility will reference a required `areaId`; city and country are derived through relationships. Discovery can filter by city alone or additionally by an area in that city; listings require both active city and active area. The customer profile retains a city reference. No facility or profile models are implemented in this micro-step.
- Seed data must reflect the approved launch scope; development fixtures do not constitute the complete production catalog. Do not enable international operation.

Implementation sequence: NestJS foundation, MySQL in Docker, Prisma, schema and migration, seed data, module/service/controller, API verification.

### 3.2 Backend toolchain

The scaffold uses NestJS 12, Node.js 24, npm, TypeScript strict mode, native ESM, Oxlint, and Prettier. Dependency resolution is recorded in the npm lockfile. No test runner, external observability, or deployment integration is added during bootstrap.

### 3.3 Local database environment

Use the official MySQL 8.4 image with Docker Compose at the repository root. The backend runs on the host and will connect to the loopback address through a configurable host port (default 3307), mapped to container port 3306. A named volume persists MySQL data. An application-specific account is initialized through the official image environment variables; root credentials are distinct and are not used by the application. Real local credentials belong in ignored `.env`; only `.env.example` is tracked. The database health check runs a simple authenticated query using the application account.

The 8.4 tag follows the 8.4 release line; the exact image digest and production configuration remain deployment decisions. Prisma connection configuration, migrations (including shadow database access), and schema are next steps.

### 3.4 Prisma connectivity

Use Prisma ORM 7.10.1 with the ESM Prisma Client generator and the MySQL-compatible MariaDB driver adapter. Prisma CLI configuration reads `DATABASE_URL` in `backend/prisma.config.ts`, and the NestJS runtime reads it via `ConfigModule` and `ConfigService`. The runtime uses the same URL as the CLI but creates one Prisma client through `PrismaModule` and `PrismaService`. Feature modules can import `PrismaModule` explicitly. Connect during module initialization and disconnect during Nest shutdown.

Local Compose credentials remain in the root `.env`; the application connection URL belongs in `backend/.env`. Neither file is committed. Generated client code lives under `backend/src/generated/prisma/`, is ignored by Git, and is regenerated during builds. The schema now includes the approved Country, City and Area models.

### 3.5 Geography schema and migrations (PROF-02)

Keep the original Governorate/City migration unchanged because it has already been applied in verification. The follow-up migration replaces governorate grouping with Country/City/Area using expand/backfill/contract: create Country, add nullable countryId, backfill Yemen only when legacy cities exist, enforce the country relationship, drop the old governorate relation/table, then create Area. Existing city identifiers, names and activation states are preserved. No area mapping is inferred; the obsolete governorate data is intentionally removed. A preflight unique-name check rejects legacy cross-governorate city-name collisions before changing persistent tables; resolve any collision deliberately before retrying. MySQL DDL is not transactional as a whole; inspect failures before retrying. Fresh databases remain empty until explicit seeding.

Migrations are committed under `backend/prisma/migrations/`. A dedicated local shadow database (`<MYSQL_DATABASE>_shadow`) is provisioned using the idempotent root-side script `docker/mysql/prepare-shadow-db.sh`; the application account receives grants scoped to the shadow database, not global grants. `SHADOW_DATABASE_URL` is used only by Prisma's development tooling and must name a different database from `DATABASE_URL`. The script is run explicitly after MySQL becomes healthy, including for existing volumes. Use `migrate dev` during development and `migrate deploy` to apply committed migrations non-interactively; regenerate the client after schema changes.

### 3.6 Development geography seeding (PROF-02)

The development-only seed is `backend/src/prisma/seed.ts`, compiled by the existing NestJS build; Prisma's `migrations.seed` executes `node dist/prisma/seed.js`. Apply migrations and run `npm run build` before `npx prisma db seed -- --development`. No additional runtime or dependency is required. The script refuses to run without the explicit flag or when NODE_ENV is production; this is an accidental-use safeguard, not an access-control boundary. Use only a confirmed disposable development database.

Fixtures: Yemen (`YE`), Seiyun (Shibam, Al Ghurfah), Mukalla (Fuwah, Al Dis). New cities and areas are explicitly active for discovery development. This is a small illustrative catalog, not the full approved launch coverage or a production provisioning mechanism. All writes use one transaction and upsert by existing unique keys (country code, countryId + nameAr, cityId + nameAr). Empty updates keep existing names, IDs and activation state unchanged; no deletes or resets. Run serially. Renaming a unique key is a separate curated change, not handled by the seed. The script uses the same Prisma MySQL adapter and disconnects; the NestJS HTTP application does not execute it automatically.

### 3.7 Geography module boundary (PROF-02)

Register `GeographyModule` under `backend/src/geography/` and import it from the root `AppModule`. Geography explicitly imports `PrismaModule` to consume its exported `PrismaService`. The root retains global ConfigModule and the scaffold controller/service, but no longer directly imports PrismaModule because its own providers do not require Prisma. Prisma remains reachable through Geography; no global Prisma module, duplicate client, repository abstraction, service, controller, or public route is introduced in this micro-step. The service and controller implement the approved public geography contract in the subsequent micro-steps.

### 3.8 Geography read service (PROF-02)

Register `GeographyService` as a local provider in `GeographyModule`; it receives the exported PrismaService via constructor injection. No new client, repository layer or service export is needed. `getCountries()` returns an array containing only the `YE` country if present (otherwise empty), with its active cities and only active areas within those cities. An active city with no active areas remains present with an empty areas array; no inactive ancestor is exposed. Use Prisma nested `select` to return only country `id, code, nameAr, nameEn`; city/area `id, nameAr, nameEn` and nested relations. City and area results are ordered by id ascending for deterministic, language-neutral order; clients may localize sorting later. Return type is inferred from the Prisma selection. No caching/index change in this micro-step. The HTTP route is implemented in the subsequent micro-step. The single Prisma Client operation does not imply a single SQL statement.

### 3.9 Public geography HTTP contract (PROF-02, DISC-03)

Register GeographyController locally in GeographyModule. `@Controller('countries')` and `@Get()` expose `GET /countries` without authentication or request parameters. The controller delegates to GeographyService and returns its promise; Nest's standard response handling serializes the resolved array as JSON with HTTP 200. The response is a bare array of country objects (id, code, nameAr, nameEn, cities); each city has id, nameAr, nameEn, areas; each area has id, nameAr, nameEn. The empty cases and filtering/order follow section 3.8. No additional API wrapper, DTO, caching, middleware, authentication dependency or schema changes are added. Preserve public access when authentication is introduced. No facility listing endpoint is implemented yet.
