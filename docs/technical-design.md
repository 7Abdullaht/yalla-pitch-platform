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

## 3. Next slice

Customer Facility Discovery, beginning with the public visitor journey. The exact behavior, supporting data model, API contracts, verification approach, and micro-steps will be discussed and approved before implementation.
