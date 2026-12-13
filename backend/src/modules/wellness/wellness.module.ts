import { Module } from '@nestjs/common';
import { WellnessRepository } from './repositories/wellness.repository';
import { WellnessController } from './wellness.controller';
import { WellnessService } from './wellness.service';

@Module({
  controllers: [WellnessController],
  providers: [WellnessService, WellnessRepository],
})
export class WellnessModule {}