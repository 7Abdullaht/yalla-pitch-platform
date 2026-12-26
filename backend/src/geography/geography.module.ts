import { Module } from '@nestjs/common';
import { PrismaModule } from '../prisma/prisma.module.js';
import { GeographyService } from './geography.service.js';

@Module({
  imports: [PrismaModule],
  providers: [GeographyService],
})
export class GeographyModule {}
