import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  Matches,
  Max,
  Min,
} from 'class-validator';

export class UpsertWellnessLogDto {
  @ApiProperty({ example: '2026-12-12' })
  @Matches(/^\d{4}-\d{2}-\d{2}$/, {
    message: 'logDate harus berformat YYYY-MM-DD',
  })
  logDate: string;

  @ApiProperty({
    example: 'Senang',
    enum: ['Semangat', 'Senang', 'Biasa', 'Lelah', 'Stres'],
  })
  @IsIn(['Semangat', 'Senang', 'Biasa', 'Lelah', 'Stres'])
  mood: string;

  @ApiProperty({ example: 6, minimum: 0, maximum: 16 })
  @IsInt()
  @Min(0)
  @Max(16)
  waterGlasses: number;

  @ApiProperty({ example: 7.5, minimum: 0, maximum: 24 })
  @IsNumber()
  @Min(0)
  @Max(24)
  sleepHours: number;

  @ApiPropertyOptional({ example: true, default: true })
  @IsBoolean()
  @IsOptional()
  sleepReminderActive?: boolean;

  @ApiProperty({ example: true })
  @IsBoolean()
  hadBreakfast: boolean;

  @ApiProperty({ example: true })
  @IsBoolean()
  hadLunch: boolean;

  @ApiProperty({ example: false })
  @IsBoolean()
  hadDinner: boolean;

  @ApiPropertyOptional({ example: 'Cukup produktif hari ini' })
  @IsString()
  @IsOptional()
  note?: string;
}