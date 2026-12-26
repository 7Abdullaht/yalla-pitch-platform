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

