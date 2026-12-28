import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';

@Injectable()
export class GeographyService {
  constructor(private readonly prisma: PrismaService) {}

  async getCountries() {
    // PROF-02: Expose Yemen only, with active cities and active areas.
    const countries = await this.prisma.country.findMany({
      where: { code: 'YE' },
      select: {
        id: true,
        code: true,
        nameAr: true,
        nameEn: true,
        cities: {
          where: { isActive: true },
          orderBy: { id: 'asc' },
          select: {
            id: true,
            nameAr: true,
            nameEn: true,
            areas: {
              where: { isActive: true },
              orderBy: { id: 'asc' },
              select: {
                id: true,
                nameAr: true,
                nameEn: true,
              },
            },
          },
        },
      },
    });

    return countries;
  }
}
