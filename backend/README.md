# Yalla Pitch Backend

NestJS REST API for the Yalla Pitch platform.

## Local development

Use Node.js 24 LTS (at least 24.15) and npm.

```sh
npm ci
npm run start:dev
```

The initial server listens on port 3000 by default; set `PORT` to override it. `GET /` returns the scaffold response.

## Commands

- `npm run build` — compile TypeScript.
- `npm run start:prod` — run the compiled application.
- `npm run lint` — check source code with Oxlint.
- `npm run format` — format source code with Prettier.

Follow the project working agreement in `../AGENTS.md`.
