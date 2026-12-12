import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

export class CreateFolderDto {
  @ApiProperty({ example: 'Pemrograman Bergerak' })
  @IsString()
  @IsNotEmpty()
  name: string;
}