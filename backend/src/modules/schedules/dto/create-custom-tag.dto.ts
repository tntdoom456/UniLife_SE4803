import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Matches } from 'class-validator';

export class CreateCustomTagDto {
  @ApiProperty({ example: 'Praktikum' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: '#FF00BCD4' })
  @Matches(/^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$/, {
    message: 'colorHex harus berformat #RRGGBB atau #AARRGGBB',
  })
  colorHex: string;
}