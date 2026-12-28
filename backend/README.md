# Yalla Pitch Backend

NestJS REST API for the Yalla Pitch platform.

## Local development

Use Node.js 24 LTS (at least 24.15) and npm.

Start MySQL and provision the development shadow database using the root Compose configuration first (see [repository README](../README.md)). Copy `.env.example` to `.env` inside `backend/` if it does not yet exist, and set the application password in both URLs before running Prisma.

```sh
npm ci
npx prisma migrate dev
npm run build
npx prisma db seed -- --development
npm run start:dev
```

Replace `CHANGE_ME` in both URLs in the backend `.env` with the application user's password from the root `.env` (URL-encode special characters). Keep the database name, username, and host port consistent with Compose; use `<MYSQL_DATABASE>_shadow` for `SHADOW_DATABASE_URL`. Existing local environment files need the new shadow URL added, not overwritten. The two database names must differ. Never commit either real environment file.

`prisma migrate dev` applies checked-in migrations and creates new ones from schema changes in development. To apply committed migrations non-interactively, use `npx prisma migrate deploy` (no shadow database required). Run `prisma generate` explicitly after migrations.

The optional development seed creates a small Yemen geography catalog for the discovery slice. Run it only on a confirmed development database, after migrations and a fresh build; it requires the explicit `--development` flag and refuses `NODE_ENV=production`. It preserves existing records and activation states on reruns, and never deletes data. It is not the full launch catalog or a production provisioning command. Skip it when development fixtures are not needed.

The generated Prisma Client is excluded from Git. Run `npm run prisma:generate` after schema changes; `npm run build` generates it automatically. The backend opens its Prisma connection during NestJS initialization and closes it on shutdown.

The initial server listens on port 3000 by default; set `PORT` to override it. `GET /` returns the scaffold response.

## Commands

- `npm run build` — generate Prisma Client and compile TypeScript.
- `npm run start:prod` — run the compiled application.
- `npm run lint` — check source code with Oxlint.
- `npm run format` — format source code with Prettier.

Follow the project working agreement in `../AGENTS.md`.
