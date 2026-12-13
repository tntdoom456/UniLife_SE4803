import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsNotEmpty, IsOptional, IsString } from 'class-validator';

export class CreateScheduleDto {
  @ApiProperty({ example: 'Pemrograman Perangkat Bergerak' })
  @IsString()
  @IsNotEmpty()
  subject: string;

  @ApiPropertyOptional({ example: 'Gedung TULT 06.01' })
  @IsString()
  @IsOptional()
  location?: string;

  @ApiPropertyOptional({ example: 'Kuliah', default: 'Kuliah' })
  @IsString()
  @IsOptional()
  category?: string;

  @ApiProperty({ example: '2026-12-14T08:00:00.000Z' })
  @IsDateString()
  startTime: string;

  @ApiProperty({ example: '2026-12-14T10:00:00.000Z' })
  @IsDateString()
  endTime: string;

  @ApiPropertyOptional({
    example: 'FREQ=WEEKLY;INTERVAL=1;BYDAY=MO;COUNT=16',
    nullable: true,
  })
  @IsString()
  @IsOptional()
  recurrenceRule?: string | null;
}