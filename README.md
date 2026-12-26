# Yalla Pitch Platform

A football pitch booking platform for customers and facility supervisors.

## Project layout

- `backend/` — NestJS REST API.
- `customer-app/` — Flutter customer application (Android first).
- `supervisor-web/` — React and Vite supervisor PWA.
- `docs/` — Product requirements, technical design, and current progress.

## Project documents

- [Product requirements](docs/prd.md)
- [Technical design](docs/technical-design.md)
- [Project status](docs/status.md)

## Local development database

From the repository root, with Docker Engine and the Docker Compose plugin installed:

```sh
cp .env.example .env
```

Edit `.env` and set distinct non-empty values for `MYSQL_PASSWORD` and `MYSQL_ROOT_PASSWORD`. Use local-only credentials (for example, generate each separately with `openssl rand -hex 24`).

```sh
docker compose config --quiet
docker compose up -d --wait
docker compose ps
```

MySQL is exposed only at `127.0.0.1:3307` by default. Change `MYSQL_HOST_PORT` if that port is already occupied. The application database and non-root account use the names in `.env`. The named volume preserves data across container recreation; changing initialization variables after the volume is initialized does not change existing database accounts or passwords. Use database administration commands for such changes.

Stop and remove the container without removing database data:

```sh
docker compose down
```

Do not use `docker compose down -v` unless intentionally deleting local database data.

Backend setup: see [backend/README.md](backend/README.md).

Development proceeds through small, reviewable vertical slices. See [AGENTS.md](AGENTS.md) for the working agreement.
