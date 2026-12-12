import { Module } from '@nestjs/common';
import { FoldersRepository } from './repositories/folders.repository';
import { MaterialsRepository } from './repositories/materials.repository';
import { MaterialsController } from './materials.controller';
import { MaterialsService } from './materials.service';

@Module({
  controllers: [MaterialsController],
  providers: [MaterialsService, FoldersRepository, MaterialsRepository],
})
export class MaterialsModule {}