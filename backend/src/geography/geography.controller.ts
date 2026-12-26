import { Controller, Get } from '@nestjs/common';
import { GeographyService } from './geography.service.js';

@Controller('countries')
export class GeographyController {
  constructor(private readonly geographyService: GeographyService) {}

  @Get()
  getCountries() {
    return this.geographyService.getCountries();
  }
}
