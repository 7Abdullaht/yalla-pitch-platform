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

### 3.1 Cities (PROF-02)

Approved design:
- Governorate and City are separate relational tables with a one-to-many relationship.
- Both use integer auto-increment primary keys.
- City has `nameAr`, `nameEn`, `governorateId`, and `isActive` (default false).
- City names are unique within a governorate using a composite constraint on `governorateId` and `nameAr`.
- Public `GET /governorates` returns governorates with nested active cities; clients choose between `nameAr` and `nameEn`.
- Seed data must reflect the approved launch scope; development fixtures do not constitute the complete production city catalog.

Implementation sequence: NestJS foundation, MySQL in Docker, Prisma, schema and migration, seed data, module/service/controller, API verification.

### 3.2 Backend toolchain

The scaffold uses NestJS 12, Node.js 24, npm, TypeScript strict mode, native ESM, Oxlint, and Prettier. Dependency resolution is recorded in the npm lockfile. No test runner, external observability, or deployment integration is added during bootstrap.

### 3.3 Local database environment

Use the official MySQL 8.4 image with Docker Compose at the repository root. The backend runs on the host and will connect to the loopback address through a configurable host port (default 3307), mapped to container port 3306. A named volume persists MySQL data. An application-specific account is initialized through the official image environment variables; root credentials are distinct and are not used by the application. Real local credentials belong in ignored `.env`; only `.env.example` is tracked. The database health check runs a simple authenticated query using the application account.

The 8.4 tag follows the 8.4 release line; the exact image digest and production configuration remain deployment decisions. Prisma connection configuration, migrations (including shadow database access), and schema are next steps.

### 3.4 Prisma connectivity

Use Prisma ORM 7.10.1 with the ESM Prisma Client generator and the MySQL-compatible MariaDB driver adapter. Prisma CLI configuration reads `DATABASE_URL` in `backend/prisma.config.ts`, and the NestJS runtime reads it via `ConfigModule` and `ConfigService`. The runtime uses the same URL as the CLI but creates one Prisma client through `PrismaModule` and `PrismaService`. Feature modules can import `PrismaModule` explicitly. Connect during module initialization and disconnect during Nest shutdown.

Local Compose credentials remain in the root `.env`; the application connection URL belongs in `backend/.env`. Neither file is committed. Generated client code lives under `backend/src/generated/prisma/`, is ignored by Git, and is regenerated during builds. The schema now includes the approved Governorate and City models.

### 3.5 City schema and migrations (PROF-02)

The first migration creates Governorate and City tables. Governorate Arabic names are unique; a city's Arabic name is unique per governorate using the approved composite constraint. The required foreign key restricts deletion of a referenced governorate and cascades primary-key updates. New cities default to inactive. Prisma generates MySQL VARCHAR(191) text columns with utf8mb4/utf8mb4_unicode_ci, supporting Arabic and English. No seed fixtures or endpoint are included yet.

Migrations are committed under `backend/prisma/migrations/`. A dedicated local shadow database (`<MYSQL_DATABASE>_shadow`) is provisioned using the idempotent root-side script `docker/mysql/prepare-shadow-db.sh`; the application account receives grants scoped to the shadow database, not global grants. `SHADOW_DATABASE_URL` is used only by Prisma's development tooling and must name a different database from `DATABASE_URL`. The script is run explicitly after MySQL becomes healthy, including for existing volumes. Use `migrate dev` during development and `migrate deploy` to apply committed migrations non-interactively; regenerate the client after schema changes.
