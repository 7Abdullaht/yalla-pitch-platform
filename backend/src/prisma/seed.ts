import 'dotenv/config';
import { PrismaMariaDb } from '@prisma/adapter-mariadb';
import { PrismaClient } from '../generated/prisma/client.js';

// PROF-02: Development-only operational geography fixtures; not the full catalog.
const cities = [
  {
    nameAr: 'سيئون',
    nameEn: 'Seiyun',
    areas: [
      { nameAr: 'شبام', nameEn: 'Shibam' },
      { nameAr: 'الغرفة', nameEn: 'Al Ghurfah' },
    ],
  },
  {
    nameAr: 'المكلا',
    nameEn: 'Mukalla',
    areas: [
      { nameAr: 'فوة', nameEn: 'Fuwah' },
      { nameAr: 'الديس', nameEn: 'Al Dis' },
    ],
  },
];

async function main(): Promise<void> {
  if (
    process.env.NODE_ENV === 'production' ||
    !process.argv.includes('--development')
  ) {
    throw new Error('Seed is development-only. Pass --development explicitly.');
  }

  const databaseUrl = process.env.DATABASE_URL;
  if (!databaseUrl) {
    throw new Error('DATABASE_URL is required.');
  }

  const prisma = new PrismaClient({
    adapter: new PrismaMariaDb(databaseUrl),
  });

  try {
    await prisma.$transaction(async (tx) => {
      const country = await tx.country.upsert({
        where: { code: 'YE' },
        create: { code: 'YE', nameAr: 'اليمن', nameEn: 'Yemen' },
        update: {},
      });

      for (const { nameAr, nameEn, areas } of cities) {
        const city = await tx.city.upsert({
          where: { countryId_nameAr: { countryId: country.id, nameAr } },
          create: { countryId: country.id, nameAr, nameEn, isActive: true },
          update: {},
        });

        for (const area of areas) {
          await tx.area.upsert({
            where: {
              cityId_nameAr: { cityId: city.id, nameAr: area.nameAr },
            },
            create: { cityId: city.id, ...area, isActive: true },
            update: {},
          });
        }
      }
    });

    console.log('Development geography seed completed.');
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((error: unknown) => {
  console.error(error);
  process.exitCode = 1;
});
