import 'dotenv/config';
import { defineConfig } from 'prisma/config';

const databaseUrl = process.env.DATABASE_URL;
const shadowDatabaseUrl = process.env.SHADOW_DATABASE_URL;

// A shadow database is disposable and must never point to the application database.
if (
  databaseUrl &&
  shadowDatabaseUrl &&
  decodeURIComponent(new URL(databaseUrl).pathname) ===
    decodeURIComponent(new URL(shadowDatabaseUrl).pathname)
) {
  throw new Error(
    'DATABASE_URL and SHADOW_DATABASE_URL must use different database names.',
  );
}

export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: {
    path: 'prisma/migrations',
    seed: 'node dist/prisma/seed.js',
  },
  datasource: { url: databaseUrl, shadowDatabaseUrl },
});
