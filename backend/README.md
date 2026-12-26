# Yalla Pitch Backend

NestJS REST API for the Yalla Pitch platform.

## Local development

Use Node.js 24 LTS (at least 24.15) and npm.

Start MySQL using the root Compose configuration first (see [repository README](../README.md)). From `backend/`:

```sh
cp .env.example .env
npm ci
npm run prisma:generate
npm run start:dev
```

Replace `CHANGE_ME` in the backend `.env` with the application user's password from the root `.env` (URL-encode special characters). Keep the database name, username, and host port consistent with the Compose configuration. Never commit either real environment file.

The generated Prisma Client is excluded from Git. Run `npm run prisma:generate` after schema changes; `npm run build` generates it automatically. The backend opens its Prisma connection during NestJS initialization and closes it on shutdown.

The initial server listens on port 3000 by default; set `PORT` to override it. `GET /` returns the scaffold response.

## Commands

- `npm run build` — generate Prisma Client and compile TypeScript.
- `npm run start:prod` — run the compiled application.
- `npm run lint` — check source code with Oxlint.
- `npm run format` — format source code with Prettier.

Follow the project working agreement in `../AGENTS.md`.
