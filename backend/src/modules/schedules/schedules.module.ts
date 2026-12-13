import { Module } from '@nestjs/common';
import { CustomTagsRepository } from './repositories/custom-tags.repository';
import { SchedulesRepository } from './repositories/schedules.repository';
import { SchedulesController } from './schedules.controller';
import { SchedulesService } from './schedules.service';

@Module({
  controllers: [SchedulesController],
  providers: [SchedulesService, SchedulesRepository, CustomTagsRepository],
})
export class SchedulesModule {}